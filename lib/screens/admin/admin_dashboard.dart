import 'package:cph4/models/task_model/task_model.dart';
import 'package:cph4/models/task_reply/task_reply.dart';
import 'package:cph4/models/task_status/task_status.dart';
import 'package:cph4/models/user_model/user_model.dart';
import 'package:cph4/providers/auth_provider.dart';
import 'package:cph4/providers/task_provider.dart';
import 'package:cph4/screens/admin/create_task.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: taskProvider.streamAllTasks(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;
          if (tasks.isEmpty) {
            return const Center(
              child: Text('No tasks yet.\nTap + to create one.',
                  textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tasks.length,
            itemBuilder: (context, index) =>
                AdminTaskCard(task: tasks[index]),
          );
        },
      ),
    );
  }
}

class AdminTaskCard extends StatelessWidget {
  final TaskModel task;

  const AdminTaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.tasktitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(task.taskdes),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.event, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Due: ${_formatDate(task.dueAt)}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const Divider(height: 20),
            const Text(
              'Employees Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            StreamBuilder<List<UserModel>>(
              stream: taskProvider.streamUsers(),
              builder: (context, usersSnap) {
                final users = usersSnap.data ?? <UserModel>[];
                final assigned = task.assignedTo
                    .map((uid) => users.firstWhere(
                        (u) => u.id == uid,
                        orElse: () => UserModel(
                            id: uid, name: 'Unknown', email: '', role: '')))
                    .toList();

                if (assigned.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('No employees assigned.',
                        style: TextStyle(color: Colors.grey)),
                  );
                }

                return Column(
                  children: [
                    for (final user in assigned)
                      _EmployeeStatusTile(task: task, user: user),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _EmployeeStatusTile extends StatelessWidget {
  final TaskModel task;
  final UserModel user;

  const _EmployeeStatusTile({required this.task, required this.user});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return StreamBuilder<TaskStatus?>(
      stream: taskProvider.streamMyStatus(task.taskid, user.id),
      builder: (context, statusSnap) {
        final status = statusSnap.data;
        final bool? isdone = status?.isdone;

        return StreamBuilder<TaskReply?>(
          stream: taskProvider.streamMyReply(task.taskid, user.id),
          builder: (context, replySnap) {
            final reply = replySnap.data;

            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                child: Text(user.name.isNotEmpty
                    ? user.name.substring(0, 1).toUpperCase()
                    : '?'),
              ),
              title: Text(user.name),
              subtitle: Text(
                reply == null || reply.message.isEmpty
                    ? 'No review'
                    : 'Review: ${reply.message}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Icon(
                isdone == null
                    ? Icons.hourglass_empty
                    : isdone
                        ? Icons.check_circle
                        : Icons.cancel,
                color: isdone == null
                    ? Colors.grey
                    : isdone
                        ? Colors.green
                        : Colors.red,
              ),
            );
          },
        );
      },
    );
  }
}
