import 'dart:convert';
import 'dart:io';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Menyimpan dan membuka file cadangan lewat pemilih file bawaan HP, jadi
/// tidak perlu izin penyimpanan. Diganti tiruan di tes.
class BackupFiles {
  /// false bila pengguna membatalkan.
  Future<bool> save(String fileName, String content) async => false;

  /// Isi file yang dipilih; null bila dibatalkan.
  Future<String?> open() async => null;
}

class DeviceBackupFiles extends BackupFiles {
  static const _maxBytes = 2 * 1024 * 1024;

  @override
  Future<bool> save(String fileName, String content) async =>
      await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: utf8.encode(content),
          fileName: fileName,
        ),
      ) !=
      null;

  @override
  Future<String?> open() async {
    final path = await FlutterFileDialog.pickFile();
    if (path == null) return null;
    final file = File(path);
    try {
      if (await file.length() > _maxBytes) {
        throw const FormatException('File terlalu besar untuk cadangan Gemas.');
      }
      return await file.readAsString();
    } finally {
      // Salinan sementara berisi data anak; jangan ditinggal di cache.
      await file.delete().catchError((_) => file);
    }
  }
}

final backupFilesProvider = Provider<BackupFiles>((ref) => BackupFiles());
