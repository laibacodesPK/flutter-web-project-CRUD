import 'package:flutter/foundation.dart';
import '../models/course_model.dart';
import '../repositories/course_repository.dart';

enum LoadState { idle, loading, success, error }

/// Provider-based state manager for the course feature.
/// Manages: loading, success, error, empty, and offline states.
/// Implements optimistic UI updates with rollback on failure.
///
/// Architecture: UI → CourseProvider → CourseRepository → API / LocalDb
class CourseProvider extends ChangeNotifier {
  final CourseRepository _repo;

  CourseProvider({CourseRepository? repo})
      : _repo = repo ?? CourseRepository();

  // ── State fields ───────────────────────────────────────────────────────────
  List<CourseModel> _courses = [];
  List<CourseModel> _filteredCourses = [];
  LoadState _state = LoadState.idle;
  String _errorMessage = '';
  bool _isOffline = false;
  String _searchQuery = '';

  // ── Getters ────────────────────────────────────────────────────────────────
  List<CourseModel> get courses =>
      _searchQuery.isEmpty ? List.unmodifiable(_courses) : List.unmodifiable(_filteredCourses);
  LoadState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == LoadState.loading;
  bool get isOffline => _isOffline;
  String get searchQuery => _searchQuery;
  int get totalCount => _courses.length;

  // ── Private helpers ────────────────────────────────────────────────────────
  void _setState(LoadState s) {
    _state = s;
    notifyListeners();
  }

  void _setError(Object e) {
    _errorMessage = e.toString().replaceFirst('Exception: ', '');
    _setState(LoadState.error);
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredCourses = [];
    } else {
      final q = _searchQuery.toLowerCase();
      _filteredCourses = _courses
          .where((c) =>
              c.title.toLowerCase().contains(q) ||
              c.body.toLowerCase().contains(q))
          .toList();
    }
  }

  // ── SEARCH ─────────────────────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query.trim();
    _applyFilter();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredCourses = [];
    notifyListeners();
  }

  // ── LOAD (with offline fallback) ───────────────────────────────────────────
  Future<void> loadCourses({bool forceRefresh = false}) async {
    _setState(LoadState.loading);
    try {
      final result = await _repo.getCourses();
      _courses = result.courses;
      _isOffline = result.fromCache;
      _applyFilter();
      _setState(LoadState.success);
    } catch (e) {
      _setError(e);
    }
  }

  // ── CREATE (with optimistic UI) ────────────────────────────────────────────
  Future<bool> addCourse(String title, String description) async {
    // Optimistic: add a temporary placeholder immediately.
    final tempId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final optimistic = CourseModel(
      id: tempId,
      userId: 1,
      title: title,
      body: description,
    );
    _courses.insert(0, optimistic);
    _applyFilter();
    notifyListeners();

    try {
      final created = await _repo.createCourse(
        CourseModel(userId: 1, title: title, body: description),
      );
      // Replace optimistic entry with the real one.
      final idx = _courses.indexWhere((c) => c.id == tempId);
      if (idx != -1) _courses[idx] = created;
      _applyFilter();
      _setState(LoadState.success);
      return true;
    } catch (e) {
      // Rollback: remove the optimistic entry.
      _courses.removeWhere((c) => c.id == tempId);
      _applyFilter();
      _setError(e);
      return false;
    }
  }

  // ── UPDATE (with optimistic UI) ────────────────────────────────────────────
  Future<bool> updateCourse(int index, String title, String description) async {
    // Snapshot for rollback.
    final original = _courses[index];
    // Optimistic update.
    _courses[index] = original.copyWith(title: title, body: description);
    _applyFilter();
    notifyListeners();

    try {
      final updated = await _repo.updateCourse(
        original.copyWith(title: title, body: description),
      );
      _courses[index] = updated;
      _applyFilter();
      _setState(LoadState.success);
      return true;
    } catch (e) {
      // Rollback.
      _courses[index] = original;
      _applyFilter();
      _setError(e);
      return false;
    }
  }

  // ── DELETE (with optimistic UI) ────────────────────────────────────────────
  Future<bool> deleteCourse(int index) async {
    final course = _courses[index];
    if (course.id == null) return false;

    // Optimistic removal.
    _courses.removeAt(index);
    _applyFilter();
    notifyListeners();

    try {
      await _repo.deleteCourse(course.id!);
      _setState(LoadState.success);
      return true;
    } catch (e) {
      // Rollback: re-insert at same position.
      _courses.insert(index, course);
      _applyFilter();
      _setError(e);
      return false;
    }
  }

  // ── CACHE CLEAR ────────────────────────────────────────────────────────────
  Future<void> clearCache() => _repo.clearCache();
}
