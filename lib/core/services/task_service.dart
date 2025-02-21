import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task.dart';

final taskServiceProvider = Provider((ref) => TaskService(Supabase.instance.client));

class TaskService {
  final SupabaseClient _supabase;

  TaskService(this._supabase);

  Future<List<Task>> getTasks() async {
    try {
      final response = await _supabase
          .from('tasks')
          .select()
          .order('priority', ascending: false);

      return (response as List).map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching tasks: $e');
      return [];
    }
  }

  Future<Task?> createTask({
    required String title,
    String? description,
    int priority = 0,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw 'User not authenticated';

      final response = await _supabase.from('tasks').insert({
        'user_id': userId,
        'title': title,
        'description': description,
        'priority': priority,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).select().single();

      return Task.fromJson(response);
    } catch (e) {
      print('Error creating task: $e');
      return null;
    }
  }

  Future<Task?> updateTask(Task task) async {
    try {
      final response = await _supabase
          .from('tasks')
          .update({
            'title': task.title,
            'description': task.description,
            'is_completed': task.isCompleted,
            'priority': task.priority,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', task.id)
          .select()
          .single();

      return Task.fromJson(response);
    } catch (e) {
      print('Error updating task: $e');
      return null;
    }
  }

  Future<bool> toggleTaskCompletion(Task task) async {
    try {
      await _supabase.from('tasks').update({
        'is_completed': !task.isCompleted,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', task.id);

      return true;
    } catch (e) {
      print('Error toggling task completion: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _supabase.from('tasks').delete().eq('id', taskId);
      return true;
    } catch (e) {
      print('Error deleting task: $e');
      return false;
    }
  }
} 