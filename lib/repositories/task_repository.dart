import '../models/task.dart';

class TaskRepository {
  static List<Task> tasks = [
    Task(
      title: "Zrobić zakupy",
      description: "Kupić mleko, chleb, masło",
      deadline: "2026-06-25",
      priority: "Wysoki",
    ),
    Task(
      title: "Nauczyć się Fluttera",
      description: "Przerobić laboratorium 7",
      deadline: "2026-06-26",
      priority: "Średni",
    ),
    Task(
      title: "Zadzwonić do dentysty",
      description: "Umówić wizytę kontrolną",
      deadline: "2026-06-27",
      priority: "Niski",
      done: true,
    ),
  ];
}