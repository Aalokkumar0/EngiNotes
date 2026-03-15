import 'package:shared_preferences/shared_preferences.dart';

class BookmarkHelper {
  static const String key = 'bookmarked_subjects';

  static Future<List<String>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  static Future<void> toggleBookmark(String subjectName) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = prefs.getStringList(key) ?? [];

    if (bookmarks.contains(subjectName)) {
      bookmarks.remove(subjectName);
    } else {
      bookmarks.add(subjectName);
    }

    await prefs.setStringList(key, bookmarks);
  }

  static Future<bool> isBookmarked(String subjectName) async {
    final bookmarks = await getBookmarks();
    return bookmarks.contains(subjectName);
  }
}
