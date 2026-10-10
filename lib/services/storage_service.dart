import 'dart:io';
import 'dart:isolate';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  /// Ana yükleme fonksiyonu (Main Thread üzerinde çalışır)
  Future<String> uploadUserPhoto({
    required String uid,
    required String photoId,
    required File file,
  }) async {
    // 1. Ağır görsel işleme/sıkıştırma adımını Isolate'e devret
    final String tempDirectoryPath = (await getTemporaryDirectory()).path;
    final File processedFile = await _processImageInIsolate(
      inputFile: file,
      tempDirPath: tempDirectoryPath,
    );

    // 2. İşlenen dosyanın geçerliliğini kontrol et
    if (!await processedFile.exists() || await processedFile.length() == 0) {
      throw Exception('İşlenen dosya geçersiz veya okunamadı.');
    }

    // 3. Firebase Storage yüklemesini yap
    final ref = _storage.ref('users/$uid/photos/$photoId.jpg');

    await ref.putFile(
      processedFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // 4. İşlem bittikten sonra Isolate'in ürettiği geçici dosyayı temizle
    if (processedFile.path != file.path && await processedFile.exists()) {
      try {
        await processedFile.delete();
      } catch (_) {}
    }

    return ref.getDownloadURL();
  }

  /// Görsel işleme mantığını Isolate (Arka Plan Thread) üzerinde çalıştıran wrapper
  Future<File> _processImageInIsolate({
    required File inputFile,
    required String tempDirPath,
  }) async {
    try {
      // Main Thread'in token'ını alıp Isolate içine aktarıyoruz
      final rootToken = RootIsolateToken.instance;

      final String? outputPath = await Isolate.run(() async {
        // Isolate içinde MethodChannel kullanabilmek için binary messenger'ı başlatıyoruz
        if (rootToken != null) {
          BackgroundIsolateBinaryMessenger.ensureInitialized(rootToken);
        }

        final targetPath =
            '$tempDirPath/isolated_${DateTime.now().microsecondsSinceEpoch}.jpg';

        final XFile? result = await FlutterImageCompress.compressAndGetFile(
          inputFile.absolute.path,
          targetPath,
          quality: 80,
          minWidth: 1080,
          minHeight: 1080,
          format: CompressFormat.jpeg,
          keepExif: false,
        );

        return result?.path;
      });

      return outputPath != null ? File(outputPath) : inputFile;
    } catch (e) {
      debugPrint('Isolate görsel işleme hatası: $e');
      return inputFile;
    }
  }
}
