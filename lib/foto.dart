import 'dart:convert';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Membuka galeri, lalu mengembalikan foto dalam bentuk teks base64
/// (untuk pratinjau). Mengembalikan null kalau dibatalkan/gagal.
Future<String?> pilihFotoBase64() async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 70,
    );
    if (file == null) return null;
    return base64Encode(await file.readAsBytes());
  } catch (_) {
    return null;
  }
}

/// Mengunggah foto (base64) ke Supabase Storage dan mengembalikan URL-nya.
Future<String> unggahFoto(String base64Data, {String folder = 'laporan'}) async {
  final bytes = base64Decode(base64Data);
  final acak = Random.secure();
  final nama =
      '${DateTime.now().millisecondsSinceEpoch}_${acak.nextInt(1 << 31)}${acak.nextInt(1 << 31)}.jpg';
  final path = '$folder/$nama';

  final storage = Supabase.instance.client.storage.from('foto');
  await storage.uploadBinary(
    path,
    bytes,
    fileOptions: const FileOptions(contentType: 'image/jpeg'),
  );
  return storage.getPublicUrl(path);
}