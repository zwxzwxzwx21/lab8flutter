import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_api_service.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedFilter = "wszystkie";
  List<Task> allTasks = []; // Przechowuje wszystkie zadania z API
  bool isLoading = true; // Czy dane się ładują
  String? errorMessage; // Komunikat błędu

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Pobieranie zadań z API
  Future<void> _loadTasks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final tasks = await TaskApiService.fetchTasks();
      setState(() {
        allTasks = tasks;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filtrowanie zadań
    List<Task> filteredTasks = allTasks;
    if (selectedFilter == "wykonane") {
      filteredTasks = allTasks.where((task) => task.done).toList();
    } else if (selectedFilter == "do zrobienia") {
      filteredTasks = allTasks.where((task) => !task.done).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("KrakFlow"),
        actions: [
          // Przycisk odświeżania danych z API
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTasks,
          ),
          // Przycisk usuwania wszystkich zadań
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: allTasks.isEmpty
                ? null
                : () => _showDeleteAllDialog(context),
          ),
        ],
      ),
      body: _buildBody(filteredTasks),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final Task? newTask = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTaskScreen(),
            ),
          );
          if (newTask != null) {
            setState(() {
              allTasks.add(newTask);
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // ZADANIE 3: Główna metoda budująca body z obsługą stanów
  Widget _buildBody(List<Task> filteredTasks) {
    // Stan ładowania
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              "Ładowanie zadań...",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Stan błędu
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              "Błąd: $errorMessage",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadTasks,
              icon: const Icon(Icons.refresh),
              label: const Text("Spróbuj ponownie"),
            ),
          ],
        ),
      );
    }

    // Stan z danymi - normalny widok
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pobrano ${allTasks.length} zadań z API",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip("Wszystkie", "wszystkie"),
                    const SizedBox(width: 8),
                    _buildFilterChip("Do zrobienia", "do zrobienia"),
                    const SizedBox(width: 8),
                    _buildFilterChip("Wykonane", "wykonane"),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: filteredTasks.isEmpty
              ? const Center(
            child: Text(
              "Brak zadań do wyświetlenia",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          )
              : ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              final originalIndex = allTasks.indexOf(task);

              return Dismissible(
                key: ValueKey(task.title + task.deadline),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  final removedTask = allTasks[originalIndex];
                  setState(() {
                    allTasks.removeAt(originalIndex);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Usunięto zadanie: "${removedTask.title}"'),
                      duration: const Duration(seconds: 3),
                      action: SnackBarAction(
                        label: 'OK',
                        onPressed: () {},
                      ),
                    ),
                  );
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                child: TaskCard(
                  title: task.title,
                  subtitle:
                  "termin: ${task.deadline} | priorytet: ${task.priority}",
                  done: task.done,
                  onChanged: (value) {
                    setState(() {
                      task.done = value!;
                    });
                  },
                  onTap: () async {
                    final Task? updatedTask = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditTaskScreen(task: task),
                      ),
                    );
                    if (updatedTask != null) {
                      setState(() {
                        allTasks[originalIndex] = updatedTask;
                      });
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String filter) {
    final isActive = selectedFilter == filter;
    return FilterChip(
      label: Text(label),
      selected: isActive,
      onSelected: (selected) {
        setState(() {
          selectedFilter = filter;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.3),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Potwierdzenie"),
          content: const Text("Czy na pewno chcesz usunąć wszystkie zadania?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Anuluj"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  allTasks.clear();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Wszystkie zadania zostały usunięte"),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Usuń wszystko"),
            ),
          ],
        );
      },
    );
  }
}