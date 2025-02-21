import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task.dart';
import '../services/task_service.dart';

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier(TaskService(Supabase.instance.client));
});

class TaskNotifier extends StateNotifier<List<Task>> {
  final TaskService _taskService;

  TaskNotifier(this._taskService) : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final tasks = await _taskService.getTasks();
    state = tasks;
  }

  Future<void> createTask({
    required String title,
    String? description,
    int priority = 0,
  }) async {
    final task = await _taskService.createTask(
      title: title,
      description: description,
      priority: priority,
    );
    if (task != null) {
      state = [...state, task];
    }
  }

  Future<void> updateTask(Task task) async {
    final updatedTask = await _taskService.updateTask(task);
    if (updatedTask != null) {
      state = [
        for (final t in state)
          if (t.id == task.id) updatedTask else t
      ];
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final success = await _taskService.toggleTaskCompletion(task);
    if (success) {
      await loadTasks(); // Reload tasks to get the updated state
    }
  }

  Future<void> deleteTask(String taskId) async {
    final success = await _taskService.deleteTask(taskId);
    if (success) {
      state = state.where((task) => task.id != taskId).toList();
    }
  }
} 