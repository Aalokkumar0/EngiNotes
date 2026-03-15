import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/subject.dart';

class JsonHelper {
  static Future<List<Subject>> loadSubjects({
    required String department,
    required int semester,
    required String scheme,
  }) async {
    try {
      final data = await rootBundle.loadString('assets/data/subjects.json');
      final List<dynamic> decoded = json.decode(data);

      // Strict filtering: Subject MUST match the selected scheme
      final List<dynamic> filteredList = decoded.where((item) {
        return item['department'] == department &&
            item['semester'] == semester &&
            item['scheme'] == scheme;
      }).toList();

      return filteredList.map((e) => Subject.fromJson(e)).toList();
    } catch (e) {
      // print('Error loading subjects: $e');
      return [];
    }
  }

  static Future<List<Subject>> getAllSubjects() async {
    try {
      final data = await rootBundle.loadString('assets/data/subjects.json');
      final List<dynamic> decoded = json.decode(data);
      return decoded.map((e) => Subject.fromJson(e)).toList();
    } catch (e) {
      // print('Error loading all subjects: $e');
      return [];
    }
  }
}
