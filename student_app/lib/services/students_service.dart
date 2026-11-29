
import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://127.0.0.1:8000';

Future<List<dynamic>> getStudents() async {
  final response = await http.get(
    Uri.parse('$baseUrl/students/'),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  throw Exception(response.body);
}

// Ангиудыг авах
Future<List<dynamic>> getCabinets() async {
  final response = await http.get(
    Uri.parse('$baseUrl/cabinets/'),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  throw Exception(response.body);
}

// Оюутан бүртгэх
Future<void> addStudent(Map<String, dynamic> data) async {
  final response = await http.post(
    Uri.parse('$baseUrl/students/'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );

  if (response.statusCode != 201) {
    throw Exception(response.body);
  }
}

// Оюутан засах
Future<void> updateStudent(int id, Map<String, dynamic> data) async {
  final response = await http.put(
    Uri.parse('$baseUrl/students/$id/'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(data),
  );

  if (response.statusCode != 200) {
    throw Exception(response.body);
  }
}

// Оюутан устгах
Future<void> deleteStudent(int id) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/students/$id/'),
  );

  if (response.statusCode != 204) {
    throw Exception(response.body);
  }
}
