import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

class FirebasePdfHelper {
  static Future<String> loadPdf(String path) async {
    final ref = FirebaseStorage.instance.ref(path);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${path.split('/').last}');
    await ref.writeToFile(file);
    return file.path;
  }
}
