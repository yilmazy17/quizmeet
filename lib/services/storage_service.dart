import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Thin wrapper around Firebase Storage. Repositories depend on this
/// instead of touching `FirebaseStorage` directly.
class StorageService {
  StorageService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadUserPhoto({
    required String uid,
    required int slotIndex,
    required File file,
  }) async {
    final ref = _storage.ref('users/$uid/photos/$slotIndex.jpg');
    await ref.putFile(file,SettableMetadata(contentType: 'image/jpeg'),);
    return ref. getDownloadURL();
  }
}
