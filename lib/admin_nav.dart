import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'beranda_admin.dart';
import 'daftar_laporan_admin.dart';
import 'profil_admin.dart';
import 'widgets.dart';

const _items = [
  ['home', 'Beranda'],
  ['list', 'Laporan'],
  ['user', 'Profil'],
];

/// Pindah tab admin (0 Beranda, 1 Laporan, 2 Profil).
void bukaTabAdmin(BuildContext context, int index) {
  Widget? halaman;
  if (index == 0) halaman = const BerandaAdminPage();
  if (index == 1) halaman = const DaftarLaporanAdminPage();
  if (index == 2) halaman = const ProfilAdminPage();
  if (halaman == null) return;
  final tujuan = halaman;
  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => tujuan,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

/// Dipanggil saat ikon profil di pojok kanan atas ditekan: membuka halaman Profil.
/// (Nama lama dipertahankan supaya halaman lain tidak perlu diubah.)
Future<void> dialogProfilAdmin(BuildContext context) async =>
    bukaTabAdmin(context, 2);

/// Label "Belum ditinjau" untuk laporan yang belum diperiksa admin.
Widget badgeBelumDitinjau() => const InfoBadge(
      text: 'Belum ditinjau',
      background: Color(0xFFFEF3C7),
      foreground: Color(0xFFB45309),
    );

class AdminBottomNav extends StatelessWidget {
  const AdminBottomNav({super.key, required this.aktif});

  final int aktif;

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
            children: List.generate(_items.length, (i) {
              final isAktif = i == aktif;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (i == aktif) return;
                    bukaTabAdmin(context, i);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        _items[i][0],
                        size: 24,
                        color: isAktif ? AppColors.primary : AppColors.hint,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _items[i][1],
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