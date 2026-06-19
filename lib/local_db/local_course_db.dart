import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/course_model.dart';

/// Handles all local persistence using SharedPreferences.
/// Stores courses as a JSON-encoded list under a fixed key.
class LocalCourseDb {
  static const String _coursesKey = 'cached_courses';

  // ── WRITE ─────────────────────────────────────────────────────────────────

  /// Persists the full list of courses to local storage.
  Future<void> saveCourses(List<CourseModel> courses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(courses.map((c) => c.toJsonWithId()).toList());
    await prefs.setString(_coursesKey, encoded);
  }

  // ── READ ──────────────────────────────────────────────────────────────────

  /// Returns cached courses, or an empty list if nothing is stored.
  Future<List<CourseModel>> loadCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_coursesKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded.map((json) => CourseModel.fromJson(json)).toList();
  }

  // ── CLEAR ─────────────────────────────────────────────────────────────────

  /// Wipes all cached course data (e.g. on logout).
  Future<void> clearCourses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coursesKey);
  }
}
