import 'package:supabase_flutter/supabase_flutter.dart';

class AppUser {
  const AppUser({
    required this.identifier,
    required this.email,
    required this.username,
    required this.isAdmin,
  });

  /// ID unik pengguna di server. Dipakai untuk mencocokkan pelapor, pengklaim, dll.
  final String identifier;
  final String email;
  final String username;
  final bool isAdmin;
}

enum LoginStatus { berhasil, emailTidakTerdaftar, passwordSalah }

class LoginResult {
  const LoginResult(this.status, {this.user});

  final LoginStatus status;
  final AppUser? user;
}

enum AdminLoginStatus { berhasil, emailTidakTerdaftar, passwordSalah, bukanAdmin }

/// Kesalahan yang pesannya boleh langsung ditampilkan ke pengguna.
class AuthGagal implements Exception {
  const AuthGagal(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

/// Login, registrasi, dan OTP email lewat Supabase.
class AuthService {
  static SupabaseClient get _db => Supabase.instance.client;
  static AppUser? _cache;

  // ---------- Util ----------

  static String normalize(String input) => input.trim().toLowerCase();

  static bool isValidEmail(String input) =>
      RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(normalize(input));

  static String _pesanAuth(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('rate limit') || m.contains('too many')) {
      return 'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.';
    }
    if (m.contains('password')) {
      return 'Password tidak memenuhi syarat (minimal 6 karakter).';
    }
    return e.message;
  }

  // ---------- Registrasi + OTP email ----------

  static Future<bool> isRegistered(String email) async {
    final hasil = await _db.rpc('email_terdaftar', params: {
      'p_email': normalize(email),
    });
    return hasil == true;
  }

  /// Membuat akun dan mengirim kode OTP ke email.
  static Future<void> mulaiRegistrasi({
    required String email,
    required String password,
    required String username,
  }) async {
    final e = normalize(email);
    if (await isRegistered(e)) {
      throw const AuthGagal('Email sudah terdaftar. Silakan masuk.');
    }
    try {
      await _db.auth.signUp(
        email: e,
        password: password,
        data: {'username': username},
      );
    } on AuthException catch (err) {
      throw AuthGagal(_pesanAuth(err));
    }
  }

  static Future<void> kirimUlangOtp(String email) async {
    try {
      await _db.auth.resend(type: OtpType.signup, email: normalize(email));
    } on AuthException catch (err) {
      throw AuthGagal(_pesanAuth(err));
    }
  }

  /// Memeriksa kode OTP. Kalau benar, akun aktif; pengguna lalu diminta masuk.
  static Future<void> verifikasiOtp(String email, String kode) async {
    try {
      await _db.auth.verifyOTP(
        email: normalize(email),
        token: kode,
        type: OtpType.signup,
      );
    } on AuthException catch (_) {
      throw const AuthGagal('Kode OTP salah atau sudah kedaluwarsa');
    }
    await _db.auth.signOut();
    _cache = null;
  }

  // ---------- Login / logout ----------

  static Future<LoginResult> login(String email, String password) async {
    final e = normalize(email);
    if (!await isRegistered(e)) {
      return const LoginResult(LoginStatus.emailTidakTerdaftar);
    }
    try {
      await _db.auth.signInWithPassword(email: e, password: password);
    } on AuthException catch (err) {
      if (err.message.toLowerCase().contains('invalid')) {
        return const LoginResult(LoginStatus.passwordSalah);
      }
      throw AuthGagal(_pesanAuth(err));
    }
    final user = await currentUser(refresh: true);
    if (user == null) {
      await logout();
      throw const AuthGagal('Profil akun tidak ditemukan');
    }
    return LoginResult(LoginStatus.berhasil, user: user);
  }

  /// Login admin memakai username + password.
  /// Username dicocokkan ke akun admin di server, lalu login memakai email akun itu.
  static Future<AdminLoginStatus> loginAdmin(String username, String password) async {
    final hasil = await _db.rpc('email_admin', params: {
      'p_username': username.trim(),
    });
    final email = hasil is String ? hasil : null;
    if (email == null || email.isEmpty) {
      return AdminLoginStatus.emailTidakTerdaftar; // username tidak ditemukan
    }
    try {
      await _db.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (err) {
      if (err.message.toLowerCase().contains('invalid')) {
        return AdminLoginStatus.passwordSalah;
      }
      throw AuthGagal(_pesanAuth(err));
    }
    final user = await currentUser(refresh: true);
    if (user == null || !user.isAdmin) {
      await logout();
      return AdminLoginStatus.bukanAdmin;
    }
    return AdminLoginStatus.berhasil;
  }

  /// Pengguna yang sedang login (null kalau belum login).
  static Future<AppUser?> currentUser({bool refresh = false}) async {
    final authUser = _db.auth.currentUser;
    if (authUser == null) {
      _cache = null;
      return null;
    }
    if (!refresh && _cache != null && _cache!.identifier == authUser.id) {
      return _cache;
    }
    final row =
        await _db.from('profiles').select().eq('id', authUser.id).maybeSingle();
    if (row == null) return null;
    _cache = AppUser(
      identifier: authUser.id,
      email: row['email'] as String,
      username: row['username'] as String,
      isAdmin: row['is_admin'] as bool,
    );
    return _cache;
  }

  static Future<void> logout() async {
    await _db.auth.signOut();
    _cache = null;
  }

  static Future<void> logoutAdmin() => logout();
}