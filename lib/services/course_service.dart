import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _endpoint = '/posts';

  static const List<Map<String, String>> _englishCourses = [
    {
      'title': 'Introduction to Mobile App Development',
      'body': 'Learn the fundamentals of building mobile applications. Covers UI design, navigation, state management, and deploying apps to Android and iOS platforms.',
    },
    {
      'title': 'Flutter & Dart Programming',
      'body': 'A comprehensive guide to Flutter framework and Dart language. Topics include widgets, layouts, animations, and integrating REST APIs into Flutter apps.',
    },
    {
      'title': 'Web Development with HTML, CSS & JavaScript',
      'body': 'Master the core technologies of the web. Build responsive websites using modern HTML5, CSS3 Flexbox/Grid, and interactive JavaScript features.',
    },
    {
      'title': 'Object-Oriented Programming in Java',
      'body': 'Understand OOP concepts including classes, inheritance, polymorphism, and encapsulation using Java. Includes hands-on coding exercises and projects.',
    },
    {
      'title': 'Database Management Systems',
      'body': 'Study relational database design, SQL queries, normalization, indexing, and transactions. Practical work with MySQL and PostgreSQL databases.',
    },
    {
      'title': 'Data Structures & Algorithms',
      'body': 'Explore fundamental data structures such as arrays, linked lists, stacks, queues, trees, and graphs along with essential sorting and searching algorithms.',
    },
    {
      'title': 'Software Engineering Principles',
      'body': 'An overview of the software development lifecycle, agile methodologies, requirements engineering, system design, testing strategies, and project management.',
    },
    {
      'title': 'Computer Networks & Security',
      'body': 'Understand how networks operate, including TCP/IP, HTTP, DNS, and routing. Covers cybersecurity fundamentals such as encryption, firewalls, and threat prevention.',
    },
    {
      'title': 'Operating Systems Concepts',
      'body': 'Study how operating systems manage hardware and software resources. Topics include process scheduling, memory management, file systems, and concurrency.',
    },
    {
      'title': 'Artificial Intelligence & Machine Learning',
      'body': 'Introduction to AI concepts, supervised and unsupervised learning, neural networks, and practical applications using Python libraries such as scikit-learn and TensorFlow.',
    },
    {
      'title': 'Cloud Computing with AWS & Azure',
      'body': 'Learn to deploy and manage applications in the cloud. Covers virtual machines, containers, serverless computing, storage solutions, and cloud security best practices.',
    },
    {
      'title': 'Cyber Security & Ethical Hacking',
      'body': 'Explore offensive and defensive security techniques. Topics include penetration testing, vulnerability assessment, social engineering, and secure coding practices.',
    },
    {
      'title': 'Project Management for IT Professionals',
      'body': 'Develop skills to plan, execute, and close IT projects successfully. Covers Scrum, Kanban, risk management, stakeholder communication, and project documentation.',
    },
    {
      'title': 'UI/UX Design Fundamentals',
      'body': 'Learn the principles of user interface and user experience design. Topics include wireframing, prototyping, usability testing, and design tools like Figma.',
    },
    {
      'title': 'DevOps & Continuous Integration',
      'body': 'Understand DevOps culture and practices. Covers CI/CD pipelines, Docker, Kubernetes, version control with Git, and automated testing and deployment strategies.',
    },
  ];

  CourseModel _applyEnglishContent(CourseModel course) {
    final idx = ((course.id ?? 1) - 1) % _englishCourses.length;
    return course.copyWith(
      title: _englishCourses[idx]['title'],
      body: _englishCourses[idx]['body'],
    );
  }

  // ── READ (GET all) ─────────────────────────────────────────────────────────
  Future<List<CourseModel>> fetchCourses() async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint?_limit=15'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map((json) => _applyEnglishContent(CourseModel.fromJson(json)))
          .toList();
    } else {
      throw Exception('Failed to load courses (${response.statusCode})');
    }
  }

  // ── READ (GET single) ──────────────────────────────────────────────────────
  Future<CourseModel> fetchCourseById(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl$_endpoint/$id'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return _applyEnglishContent(
          CourseModel.fromJson(jsonDecode(response.body)));
    } else {
      throw Exception('Failed to load course (${response.statusCode})');
    }
  }

  // ── CREATE (POST) ──────────────────────────────────────────────────────────
  Future<CourseModel> createCourse(CourseModel course) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$_endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 201) {
      final CourseModel created =
          CourseModel.fromJson(jsonDecode(response.body));
      return created.copyWith(title: course.title, body: course.body);
    } else {
      throw Exception('Failed to create course (${response.statusCode})');
    }
  }

  // ── UPDATE (PUT) ───────────────────────────────────────────────────────────
  Future<CourseModel> updateCourse(CourseModel course) async {
    final response = await http.put(
      Uri.parse('$_baseUrl$_endpoint/${course.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 200) {
      final CourseModel updated =
          CourseModel.fromJson(jsonDecode(response.body));
      return updated.copyWith(title: course.title, body: course.body);
    } else {
      throw Exception('Failed to update course (${response.statusCode})');
    }
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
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