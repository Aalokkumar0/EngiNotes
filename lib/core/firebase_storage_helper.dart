import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class FirebaseStorageHelper {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a file to Firebase Storage.
  /// Returns the download URL.
  static Future<String> uploadFile({
    required String path, // FULL PATH including folders (e.g., 'notes/CSE/1/file.pdf')
    required PlatformFile file,
  }) async {
    try {
      final Reference ref = _storage.ref().child(path);

      UploadTask uploadTask;

      if (file.path != null) {
        // Mobile / Desktop
        uploadTask = ref.putFile(File(file.path!));
      } else if (file.bytes != null) {
        // Web
        uploadTask = ref.putData(file.bytes!);
      } else {
        throw Exception('File data is missing');
      }

      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Firebase Storage Upload Error: $e');
    }
  }

  /// Deletes a file from Firebase Storage.
  static Future<void> deleteFile({
    required String path,
  }) async {
    try {
      final Reference ref = _storage.ref().child(path);
      await ref.delete();
    } catch (e) {
      throw Exception('Firebase Storage Delete Error: $e');
    }
  }
}
