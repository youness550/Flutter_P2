import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import '../models/question.dart';

class ApiService {
  // Replace with your actual GitHub raw URL
  final String baseUrl = 'https://raw.githubusercontent.com/your-repo/otaku-quiz-data/main/questions.json';

  Future<List<Question>> fetchQuestions() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Question.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load questions');
      }
    } catch (e) {
      // Fallback to local data
      return await _loadLocalQuestions();
    }
  }

  Future<List<Question>> _loadLocalQuestions() async {
    try {
      String jsonString = await rootBundle.loadString('assets/data/questions.json');
      List<dynamic> data = json.decode(jsonString);
      return data.map((json) => Question.fromJson(json)).toList();
    } catch (e) {
      return []; // empty if no local
    }
  }
}