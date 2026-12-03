import 'dart:async';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'chat_room.dart';
import 'klaim_service.dart';
import 'laporan_service.dart';
import 'user_nav.dart';
import 'widgets.dart';

class _Gaya {
  const _Gaya(this.ikon, this.warna, this.latar);

  final String ikon;
  final Color warna;
  final Color latar;
}

_Gaya _gaya(String jenis) {
  switch (jenis) {
    case 'setuju':
    case 'selesai':
      return const _Gaya('ok', AppColors.green, AppColors.greenLight);
    case 'tolak':
    case 'pelanggaran':
      return const _Gaya('warn', AppColors.red, AppColors.redLight);
    case 'tutup':
      return const _Gaya('warn', AppColors.muted, AppColors.gray);
    case 'pesan':
      return const _Gaya('chat', AppColors.primary, AppColors.primaryLight);
    default: // klaim
      return const _Gaya('list', AppColors.primary, AppColors.primaryLight);
  }
}

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<Notif>? _data;
  AppUser? _me;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _muat();
    // Segarkan daftar setiap 5 detik.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _muat());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _muat() async {
    final me = await AuthService.currentUser();
    if (me == null) return;
    final d = await KlaimService.notifUntuk(me.identifier);
    if (mounted) {
      setState(() {
        _me = me;
        _data = d;
      });
    }
  }

  Future<void> _buka(Notif n) async {
    await KlaimService.tandaiNotifDibaca(n.id);
    if (!mounted) return;
    if (n.klaimId.isEmpty) {
      // Notifikasi tanpa chat (mis. laporan dihapus admin): tampilkan isinya.
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(n.judul),
          content: Text(n.isi),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
      _muat();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatRoomPage(klaimId: n.klaimId)),
    );
    _muat();
  }

  Future<void> _tandaiSemua() async {
    if (_me == null) return;
    await KlaimService.tandaiSemuaNotifDibaca(_me!.identifier);
    _muat();
  }

  Widget _kartu(Notif n) {
    final g = _gaya(n.jenis);
    final belum = !n.dibaca;
    return GestureDetector(
      onTap: () => _buka(n),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: belum ? AppColors.primaryLight : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (belum && g.latar == AppColors.primaryLight)
                    ? AppColors.white
                    : g.latar,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AppIcon(g.ikon, size: 22, color: g.warna),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.judul,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    n.isi,
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    waktuRelatif(n.waktu),
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.hint),
                  ),
                ],
              ),
            ),
            if (belum)
              Container(
                margin: const EdgeInsets.only(top: 4, left: 8),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _daftar() {
    if (_data == null) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_data!.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              'Belum ada notifikasi',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final out = <Widget>[];
    for (var i = 0; i < _data!.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 10));
      out.add(_kartu(_data![i]));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final adaBelum = (_data ?? []).any((n) => !n.dibaca);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            AppHeader(
                title: 'Notifikasi', onProfile: () => dialogProfil(context)),
            const SizedBox(height: 8),
            if (adaBelum)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _tandaiSemua,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Tandai semua dibaca',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            ..._daftar(),
          ],
        ),
      ),
      bottomNavigationBar: const UserBottomNav(aktif: 4),
    );
  }
}