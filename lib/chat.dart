import 'dart:async';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'chat_room.dart';
import 'klaim_service.dart';
import 'laporan_service.dart';
import 'user_nav.dart';
import 'widgets.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  List<ChatItem>? _data;
  String _query = '';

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
    final user = await AuthService.currentUser();
    if (user == null) return;
    final d = await KlaimService.daftarChat(user.identifier);
    if (mounted) setState(() => _data = d);
  }

  Future<void> _buka(ChatItem c) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatRoomPage(klaimId: c.klaim.id)),
    );
    _muat();
  }

  Widget _baris(ChatItem c) {
    final tebal = c.belumDibaca;
    return GestureDetector(
      onTap: () => _buka(c),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const AppIcon('user', size: 28, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.namaLawan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    c.preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: tebal ? AppColors.text : AppColors.muted,
                      fontWeight: tebal ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    c.klaim.laporanNama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.hint),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  waktuChat(c.waktu),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                if (tebal)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(height: 10),
              ],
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
    final q = _query.trim().toLowerCase();
    final hasil =
        _data!.where((c) => c.namaLawan.toLowerCase().contains(q)).toList();
    if (hasil.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
          child: Center(
            child: Text(
              _data!.isEmpty
                  ? 'Belum ada percakapan. Percakapan muncul saat ada klaim barang.'
                  : 'Pengguna tidak ditemukan',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final out = <Widget>[];
    for (var i = 0; i < hasil.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 10));
      out.add(_baris(hasil[i]));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            AppHeader(title: 'Chat', onProfile: () => dialogProfil(context)),
            const SizedBox(height: 12),
            SearchBox(
              hint: 'Cari nama pengguna...',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            ..._daftar(),
          ],
        ),
      ),
      bottomNavigationBar: const UserBottomNav(aktif: 3),
    );
  }
}