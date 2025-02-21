import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:locked_in/config/constants.dart';
import 'package:locked_in/core/services/auth_service.dart';
import 'package:locked_in/core/services/profile_service.dart';
import 'package:locked_in/models/profile.dart';
import 'package:locked_in/features/dashboard/widgets/add_task_dialog.dart';
import 'package:locked_in/shared/widgets/fade_in_animation.dart';
import 'package:locked_in/shared/widgets/scale_tap.dart';
import 'package:locked_in/core/models/task.dart';
import 'package:locked_in/core/services/task_service.dart';
import 'package:locked_in/core/providers/task_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Profile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    ref.read(taskProvider.notifier).loadTasks();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService(Supabase.instance.client).getProfile();
    if (mounted) {
      setState(() => _profile = profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Locked In'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) {
                context.go(AppConstants.loginRoute);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInAnimation(
                child: Text(
                  'Welcome back, ${_profile?.name ?? 'User'}!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              FadeInAnimation(
                duration: const Duration(milliseconds: 700),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        title: 'Start Focus',
                        icon: Icons.timer,
                        color: Theme.of(context).primaryColor,
                        onTap: () => context.push(AppConstants.focusRoute),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _QuickActionCard(
                        title: 'Add Task',
                        icon: Icons.add_task,
                        color: Colors.green,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => const AddTaskDialog(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              FadeInAnimation(
                duration: const Duration(milliseconds: 900),
                child: Text(
                  'Today\'s Tasks',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FadeInAnimation(
                  duration: const Duration(milliseconds: 1100),
                  child: tasks.isEmpty
                      ? const Center(
                          child: Text('No tasks yet. Add one to get started!'),
                        )
                      : ListView.builder(
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return Dismissible(
                              key: Key(task.id),
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) {
                                ref.read(taskProvider.notifier).deleteTask(task.id);
                              },
                              child: Card(
                                child: ListTile(
                                  leading: Checkbox(
                                    value: task.isCompleted,
                                    onChanged: (bool? value) {
                                      ref.read(taskProvider.notifier).toggleTaskCompletion(task);
                                    },
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  subtitle: task.description != null
                                      ? Text(task.description!)
                                      : null,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Priority: ${task.priority}',
                                          style: TextStyle(
                                            color: Theme.of(context).primaryColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ScaleTap(
        onTap: () async {
          await showDialog<void>(
            context: context,
            builder: (context) => const AddTaskDialog(),
          );
        },
        child: Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
} 