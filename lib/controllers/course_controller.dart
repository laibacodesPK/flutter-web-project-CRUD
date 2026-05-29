import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';

enum LoadState { idle, loading, success, error }

/// Controller that manages course state and delegates API calls
/// to [CourseService], keeping business logic out of the UI.
class CourseController extends ChangeNotifier {
  final CourseService _service = CourseService();

  final List<CourseModel> _courses = [];
  LoadState _state = LoadState.idle;
  String _errorMessage = '';
  bool _isDisposed = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  List<CourseModel> get courses => List.unmodifiable(_courses);
  LoadState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == LoadState.loading;

  // ── Private helpers ────────────────────────────────────────────────────────
  void _updateState(LoadState s) {
    if (_isDisposed) return;
    _state = s;
    notifyListeners();
  }

  void _setError(Object e) {
    if (_isDisposed) return;
    _errorMessage = e.toString().replaceFirst('Exception: ', '');
    _updateState(LoadState.error);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  // ── READ ──────────────────────────────────────────────────────────────────
  Future<void> loadCourses() async {
    if (_isDisposed) return;
    _updateState(LoadState.loading);
    try {
      final List<CourseModel> fetched = await _service.fetchCourses();
      if (_isDisposed) return;
      _courses.clear();
      _courses.addAll(fetched);
      _updateState(LoadState.success);
    } catch (e) {
      _setError(e);
    }
  }

  // ── CREATE ────────────────────────────────────────────────────────────────
  Future<bool> addCourse(String title, String description) async {
    if (_isDisposed) return false;
    _updateState(LoadState.loading);
    try {
      final CourseModel created = await _service.createCourse(
        CourseModel(userId: 1, title: title, body: description),
      );
      if (_isDisposed) return false;
      final int localId = (_courses.isEmpty ? 0 : _courses.first.id ?? 0) + 1;
      _courses.insert(0, created.copyWith(id: localId));
      _updateState(LoadState.success);
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<bool> updateCourse(int index, String title, String description) async {
    if (_isDisposed) return false;
    if (index < 0 || index >= _courses.length) return false;
    _updateState(LoadState.loading);
    try {
      final CourseModel existing = _courses[index];
      final CourseModel updated = await _service.updateCourse(
        existing.copyWith(title: title, body: description),
      );
      if (_isDisposed) return false;
      if (index < _courses.length) {
        _courses[index] = updated.copyWith(id: existing.id);
      }
      _updateState(LoadState.success);
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<bool> deleteCourse(int index) async {
    if (_isDisposed) return false;
    if (index < 0 || index >= _courses.length) return false;
    final CourseModel course = _courses[index];
    if (course.id == null) return false;
    _updateState(LoadState.loading);
    try {
      await _service.deleteCourse(course.id!);
      if (_isDisposed) return false;
      if (index < _courses.length) {
        _courses.removeAt(index);
      }
      _updateState(LoadState.success);
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }
}
