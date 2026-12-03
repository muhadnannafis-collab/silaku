import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_colors.dart';

/// Ikon yang sama persis dengan yang dipakai di desain Figma (stroke 2px, 24x24).
const Map<String, String> _iconPaths = {
  'home':
      '<path d="M3 10.5L12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
  'list':
      '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 8h6M9 12h6M9 16h4"/>',
  'plus': '<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>',
  'chat':
      '<path d="M21 12a8 8 0 0 1-11.5 7.2L4 20l1-4.5A8 8 0 1 1 21 12z"/>',
  'bell': '<path d="M6 16V11a6 6 0 1 1 12 0v5l2 2H4z"/><path d="M10 21h4"/>',
  'user': '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  'search': '<circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/>',
  'shield':
      '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
  'image':
      '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="M21 15l-5-5L5 21"/>',
  'back': '<path d="M19 12H5M12 19l-7-7 7-7"/>',
  'upload': '<path d="M12 16V4M7 9l5-5 5 5"/><path d="M4 20h16"/>',
  'check': '<path d="M5 12l5 5L20 7"/>',
  'ok': '<circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/>',
  'warn': '<path d="M12 3L2 20h20z"/><path d="M12 10v4M12 17v.5"/>',
  'send': '<path d="M22 2L11 13"/><path d="M22 2l-7 20-4-9-9-4z"/>',
};

class AppIcon extends StatelessWidget {
  const AppIcon(this.name,
      {super.key, this.size = 24, this.color = AppColors.muted});

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="currentColor" stroke-width="2" stroke-linecap="round" '
      'stroke-linejoin="round">${_iconPaths[name]}</svg>',
      width: size,
      height: size,
      theme: SvgTheme(currentColor: color),
    );
  }
}

/// Logo kotak (72x72, radius 20) di halaman login/registrasi.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.color = AppColors.primary,
    this.icon = 'search',
  });

  final Color color;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: AppIcon(icon, size: 36, color: Colors.white),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.height,
    this.readOnly = false,
    this.onTap,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Kalau diisi, kolom jadi kotak besar (untuk deskripsi) dengan tinggi segini.
  final double? height;

  /// Dipakai untuk kolom yang diisi lewat pilihan (kategori, tanggal).
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );

    final besar = height != null;

    final field = TextField(
      controller: controller,
      obscureText: obscure,
      readOnly: readOnly,
      showCursor: !readOnly,
      onTap: onTap,
      keyboardType: besar ? TextInputType.multiline : keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      maxLines: besar ? null : 1,
      expands: besar,
      textAlignVertical: besar ? TextAlignVertical.top : null,
      cursorColor: AppColors.primary,
      style: const TextStyle(fontSize: 14, height: 1.2, color: AppColors.text),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        hintText: hintText,
        hintStyle:
            const TextStyle(fontSize: 14, height: 1.2, color: AppColors.hint),
        contentPadding: besar
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 15.6),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        besar ? SizedBox(height: height, child: field) : field,
      ],
    );
  }
}

enum AppButtonType { primary, outline, gray, danger, success, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.height = 50,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final double height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.primary;
    Color fg = Colors.white;
    BorderSide side = BorderSide.none;

    switch (type) {
      case AppButtonType.primary:
        break;
      case AppButtonType.outline:
        bg = AppColors.white;
        fg = AppColors.primary;
        side = const BorderSide(color: AppColors.primary);
        break;
      case AppButtonType.gray:
        bg = AppColors.gray;
        fg = AppColors.text;
        break;
      case AppButtonType.danger:
        bg = AppColors.white;
        fg = AppColors.red;
        side = const BorderSide(color: AppColors.red);
        break;
      case AppButtonType.success:
        bg = AppColors.green;
        break;
      case AppButtonType.destructive:
        bg = AppColors.red;
        break;
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: side,
          ),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Text(label),
      ),
    );
  }
}

void showSnack(BuildContext context, String message,
    {Duration duration = const Duration(seconds: 3)}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      duration: duration,
    ),
  );
}

/// Header halaman utama: judul di kiri, ikon profil di kanan.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.title, this.onProfile});

  final String title;
  final VoidCallback? onProfile;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          if (onProfile != null)
            GestureDetector(
              onTap: onProfile,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child:
                    const AppIcon('user', size: 22, color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Header halaman dalam: tombol kembali (<-) lalu judul.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: const AppIcon('back', size: 20, color: AppColors.text),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Kotak foto abu-abu. Foto (URL atau base64) ditampilkan kalau ada, kalau tidak ikon gambar.
class FotoBox extends StatelessWidget {
  const FotoBox({
    super.key,
    this.width,
    required this.height,
    required this.radius,
    required this.iconSize,
    this.base64,
  });

  final double? width;
  final double height;
  final double radius;
  final double iconSize;
  final String? base64;

  @override
  Widget build(BuildContext context) {
    final ikon = AppIcon('image', size: iconSize, color: AppColors.hint);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: AppColors.gray,
        alignment: Alignment.center,
        child: base64 == null
            ? ikon
            : (base64!.startsWith('http')
                ? Image.network(
                    base64!,
                    width: width,
                    height: height,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => ikon,
                    loadingBuilder: (context, child, progress) =>
                        progress == null ? child : ikon,
                  )
                : Image.memory(
                    base64Decode(base64!),
                    width: width,
                    height: height,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => ikon,
                  )),
      ),
    );
  }
}

/// Kotak unggah foto dengan garis putus-putus.
class UploadBox extends StatelessWidget {
  const UploadBox({
    super.key,
    required this.height,
    required this.label,
    required this.onTap,
    this.base64,
  });

  final double height;
  final String label;
  final VoidCallback onTap;
  final String? base64;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter:
            const _DashedBorderPainter(color: AppColors.hint, radius: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: height,
            color: AppColors.white,
            alignment: Alignment.center,
            child: base64 != null
                ? Image.memory(
                    base64Decode(base64!),
                    width: double.infinity,
                    height: height,
                    fit: BoxFit.cover,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon('upload',
                          size: 32, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Label status berwarna: merah untuk Hilang, hijau untuk Ditemukan.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final hilang = status == 'Hilang';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: hilang ? AppColors.redLight : AppColors.greenLight,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: hilang ? AppColors.red : AppColors.green,
        ),
      ),
    );
  }
}

/// Kotak cari (ikon kaca pembesar + isian).
class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const AppIcon('search', size: 20, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              cursorColor: AppColors.primary,
              style: const TextStyle(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle:
                    const TextStyle(fontSize: 14, color: AppColors.hint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label kecil berwarna (mis. "Belum ditinjau").
class InfoBadge extends StatelessWidget {
  const InfoBadge({
    super.key,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}