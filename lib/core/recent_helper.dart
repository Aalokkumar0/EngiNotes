import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RecentItem {
  final String title;
  final String subtitle;
  final String type; 
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  RecentItem({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
  };

  factory RecentItem.fromJson(Map<String, dynamic> json) => RecentItem(
    title: json['title'],
    subtitle: json['subtitle'],
    type: json['type'],
    timestamp: DateTime.parse(json['timestamp']),
    metadata: json['metadata'],
  );
}

class RecentHelper {
  static const String key = 'recent_activity_v3'; 
  static const int maxRecentItems = 50;

  static Future<List<RecentItem>> getRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = prefs.getStringList(key) ?? [];
    return list.map((item) => RecentItem.fromJson(json.decode(item))).toList();
  }

  static Future<void> addRecent({
    required String title,
    required String subtitle,
    required String type,
    Map<String, dynamic>? metadata,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = prefs.getStringList(key) ?? [];
    List<RecentItem> items = list.map((item) => RecentItem.fromJson(json.decode(item))).toList();

    items.removeWhere((item) => item.title == title && item.type == type);
    items.insert(0, RecentItem(
      title: title, subtitle: subtitle, type: type, timestamp: DateTime.now(), metadata: metadata
    ));

    if (items.length > maxRecentItems) items = items.sublist(0, maxRecentItems);
    await prefs.setStringList(key, items.map((item) => json.encode(item.toJson())).toList());
  }

  static Future<void> removeRecent(RecentItem target) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = prefs.getStringList(key) ?? [];
    List<RecentItem> items = list.map((item) => RecentItem.fromJson(json.decode(item))).toList();

    items.removeWhere((item) => 
      item.title == target.title && 
      item.type == target.type && 
      item.timestamp.isAtSameMomentAs(target.timestamp)
    );

    await prefs.setStringList(key, items.map((item) => json.encode(item.toJson())).toList());
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
