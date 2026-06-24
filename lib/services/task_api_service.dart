import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class TaskApiService {
  static const String baseUrl = "https://dummyjson.com";

  static Future<List<Task>> fetchTasks() async {
    final response = await http.get(
      Uri.parse("$baseUrl/todos"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List todos = data["todos"];

      // Opcjonalne: losowanie priorytetów i deadline
      final random = Random();
      final priorities = ["niski", "średni", "wysoki"];

      return todos.map((todo) {
        return Task(
          title: todo["todo"],
          description: "Zadanie z API",
          deadline: "2026-0${random.nextInt(9) + 1}-${(random.nextInt(28) + 1).toString().padLeft(2, '0')}", // losowa data
          priority: priorities[random.nextInt(priorities.length)], // losowy priorytet
          done: todo["completed"],
        );
      }).toList();
    } else {
      throw Exception("Błąd pobierania danych: ${response.statusCode}");
    }
  }
}