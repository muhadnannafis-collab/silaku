import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'beranda.dart';
import 'chat.dart';
import 'daftar_laporan.dart';
import 'klaim_service.dart';
import 'lapor_barang.dart';
import 'notifikasi.dart';
import 'profil.dart';
import 'widgets.dart';

const _navItems = [
  ['home', 'Beranda'],
  ['list', 'Laporan'],
  ['plus', 'Lapor'],
  ['chat', 'Chat'],
  ['bell', 'Notifikasi'],
  ['user', 'Profil'],
];

Widget? _halamanTab(int index, {String? info}) {
  switch (index) {
    case 0:
      return const BerandaPage();
    case 1:
      return DaftarLaporanPage(infoMessage: info);
    case 2:
      return const LaporBarangPage();
    case 3:
      return const ChatPage();
    case 4:
      return const NotifikasiPage();
    case 5:
      return const ProfilPage();
    default:
      return null;
  }
}

/// Pindah ke salah satu tab utama (0 Beranda ... 5 Profil).
void bukaTab(BuildContext context, int index, {String? info}) {
  final halaman = _halamanTab(index, info: info);
  if (halaman == null) return;
  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => halaman,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

/// Dipanggil saat ikon profil di pojok kanan atas ditekan: membuka halaman Profil.
/// (Nama lama dipertahankan supaya halaman lain tidak perlu diubah.)
Future<void> dialogProfil(BuildContext context) async => bukaTab(context, 5);

class UserBottomNav extends StatefulWidget {
  const UserBottomNav({super.key, required this.aktif});

  final int aktif;

  @override
  State<UserBottomNav> createState() => _UserBottomNavState();
}

class _UserBottomNavState extends State<UserBottomNav> {
  bool _titikChat = false;
  bool _titikNotif = false;

  @override
  void initState() {
    super.initState();
    _muatTitik();
  }

  Future<void> _muatTitik() async {
    final user = await AuthService.currentUser();
    if (user == null) return;
    final chat = await KlaimService.adaChatBelumDibaca(user.identifier);
    final notif = await KlaimService.adaNotifBelumDibaca(user.identifier);
    if (mounted) {
      setState(() {
        _titikChat = chat;
        _titikNotif = notif;
      });
    }
  }

  bool _titik(int i) => (i == 3 && _titikChat) || (i == 4 && _titikNotif);

  Widget _ikon(int i, Color warna) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AppIcon(_navItems[i][0], size: 24, color: warna),
          if (_titik(i))
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(_navItems.length, (i) {
              final isAktif = i == widget.aktif;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (i == widget.aktif) return;
                    bukaTab(context, i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ikon(i, isAktif ? AppColors.primary : AppColors.hint),
                      const SizedBox(height: 4),
                      Text(
                        _navItems[i][1],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              isAktif ? FontWeight.w600 : FontWeight.w400,
                          color: isAktif ? AppColors.primary : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}