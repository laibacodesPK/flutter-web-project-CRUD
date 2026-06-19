import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _endpoint = '/posts';

  static const List<String> _englishTitles = [
    'Introduction to Flutter Development',
    'Dart Programming Fundamentals',
    'State Management with Provider',
    'Building REST API Integrations',
    'Firebase and Cloud Services',
    'UI/UX Design Principles',
    'Advanced Widget Techniques',
    'Offline Storage and Caching',
    'Authentication and Security',
    'Animations in Flutter',
    'Testing and Debugging',
    'Publishing to App Stores',
    'Performance Optimization',
    'Clean Architecture Patterns',
    'Working with Third-Party Packages',
  ];

  static const List<String> _englishBodies = [
    'Learn the basics of Flutter and build your first cross-platform mobile application from scratch.',
    'Master Dart language features including null safety, async programming, and object-oriented concepts.',
    'Understand Provider, Riverpod, and Bloc to manage application state effectively and cleanly.',
    'Connect your Flutter app to REST APIs, handle HTTP requests, and parse JSON responses.',
    'Integrate Firebase for real-time database, authentication, and cloud storage in your apps.',
    'Apply material design guidelines and create beautiful, intuitive user interfaces for mobile apps.',
    'Explore custom widgets, layouts, and advanced rendering techniques for complex UI requirements.',
    'Implement SharedPreferences, Hive, and SQLite for persistent local data storage and offline support.',
    'Secure your app with JWT tokens, OAuth2, biometric authentication, and encrypted storage.',
    'Create smooth, engaging animations using implicit, explicit, and physics-based animation APIs.',
    'Write unit tests, widget tests, and integration tests to ensure your app works reliably.',
    'Prepare, sign, and deploy your Flutter application to Google Play Store and Apple App Store.',
    'Profile and optimize your app for faster startup times, smooth scrolling, and lower memory usage.',
    'Apply repository pattern, dependency injection, and SOLID principles to scale your codebase.',
    'Discover, evaluate, and integrate popular Flutter packages to speed up your development workflow.',
  ];

  Future<List<CourseModel>> fetchCourses() async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint?_limit=15'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.asMap().entries.map((entry) {
        final index = entry.key;
        final json = entry.value as Map<String, dynamic>;
        return CourseModel.fromJson({
          ...json,
          'title': _englishTitles[index],
          'body': _englishBodies[index],
        });
      }).toList();
    } else {
      throw Exception('Failed to load courses (${response.statusCode})');
    }
  }

  Future<CourseModel> fetchCourseById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final index = (json['id'] as int) - 1;
      return CourseModel.fromJson({
        ...json,
        'title': index >= 0 && index < _englishTitles.length
            ? _englishTitles[index]
            : json['title'],
        'body': index >= 0 && index < _englishBodies.length
            ? _englishBodies[index]
            : json['body'],
      });
    } else {
      throw Exception('Failed to load course (${response.statusCode})');
    }
  }

  Future<CourseModel> createCourse(CourseModel course) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$_endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 201) {
      return CourseModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create course (${response.statusCode})');
    }
  }

  Future<CourseModel> updateCourse(CourseModel course) async {
    final response = await http.put(
      Uri.parse('$_baseUrl$_endpoint/${course.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 200) {
      return CourseModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update course (${response.statusCode})');
    }
  }

  Future<void> deleteCourse(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl$_endpoint/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (${response.statusCode})');
    }
  }
}
