import 'dart:io';
import '../models/course_model.dart';
import '../services/course_service.dart';
import '../local_db/local_course_db.dart';

/// The Repository sits between the Provider layer and data sources.
/// It decides whether to fetch from the network or fall back to local cache,
/// following the offline-first strategy.
///
/// Flow: Provider → Repository → CourseService (API) | LocalCourseDb (cache)
class CourseRepository {
  final CourseService _api;
  final LocalCourseDb _db;

  CourseRepository({
    CourseService? api,
    LocalCourseDb? db,
  })  : _api = api ?? CourseService(),
        _db = db ?? LocalCourseDb();

  // ── READ ──────────────────────────────────────────────────────────────────

  /// Tries to fetch fresh data from the network.
  /// On any network failure it falls back to the local cache.
  /// Returns a record: (courses, fromCache).
  Future<({List<CourseModel> courses, bool fromCache})> getCourses() async {
    try {
      final courses = await _api.fetchCourses();
      // Sync local cache with fresh data.
      await _db.saveCourses(courses);
      return (courses: courses, fromCache: false);
    } on SocketException {
      // No internet — return cached data.
      final cached = await _db.loadCourses();
      return (courses: cached, fromCache: true);
    } catch (_) {
      // Any other error (timeout, bad response, etc.) — try cache.
      final cached = await _db.loadCourses();
      return (courses: cached, fromCache: true);
    }
  }

  /// Returns only the locally cached courses without a network call.
  Future<List<CourseModel>> getCachedCourses() => _db.loadCourses();

  // ── CREATE ────────────────────────────────────────────────────────────────

  /// Creates via API, then updates the local cache.
  Future<CourseModel> createCourse(CourseModel course) async {
    final created = await _api.createCourse(course);
    final cached = await _db.loadCourses();
    // Insert at top; assign locally unique id since JSONPlaceholder always
    // echoes id=101.
    final localId =
        (cached.isEmpty ? 200 : (cached.first.id ?? 200)) + 1;
    final withLocalId = created.copyWith(id: localId);
    await _db.saveCourses([withLocalId, ...cached]);
    return withLocalId;
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────

  /// Updates via API, then patches the local cache entry.
  Future<CourseModel> updateCourse(CourseModel course) async {
    final updated = await _api.updateCourse(course);
    // Preserve the original id because JSONPlaceholder echoes back a fake one.
    final withOriginalId = updated.copyWith(id: course.id);
    final cached = await _db.loadCourses();
    final newList = cached
        .map((c) => c.id == course.id ? withOriginalId : c)
        .toList();
    await _db.saveCourses(newList);
    return withOriginalId;
  }

  // ── DELETE ────────────────────────────────────────────────────────────────

  /// Deletes via API, then removes from local cache.
  Future<void> deleteCourse(int id) async {
    await _api.deleteCourse(id);
    final cached = await _db.loadCourses();
    await _db.saveCourses(cached.where((c) => c.id != id).toList());
  }

  // ── CACHE MANAGEMENT ──────────────────────────────────────────────────────

  Future<void> clearCache() => _db.clearCourses();
}
