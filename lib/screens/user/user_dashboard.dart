import 'package:cph4/models/task_model/task_model.dart';
import 'package:cph4/models/task_reply/task_reply.dart';
import 'package:cph4/models/task_status/task_status.dart';
import 'package:cph4/providers/auth_provider.dart';
import 'package:cph4/providers/task_provider.dart';
import 'package:cph4/screens/user/task_details.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final userId = auth.user?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: taskProvider.streamMyTasks(userId),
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
              child: Text('No tasks assigned to you yet.',
                  textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tasks.length,
            itemBuilder: (context, index) => UserTaskCard(task: tasks[index]),
          );
        },
      ),
    );
  }
}

class UserTaskCard extends StatelessWidget {
  final TaskModel task;

  const UserTaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final userId = auth.user?.id ?? '';

    return StreamBuilder<TaskStatus?>(
      stream: taskProvider.streamMyStatus(task.taskid, userId),
      builder: (context, statusSnap) {
        final status = statusSnap.data;
        final bool? isdone = status?.isdone;

        return StreamBuilder<TaskReply?>(
          stream: taskProvider.streamMyReply(task.taskid, userId),
          builder: (context, replySnap) {
            final reply = replySnap.data;
            final String review =
                (reply == null || reply.message.isEmpty) ? '' : reply.message;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TaskDetailsScreen(task: task),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.tasktitle,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          _StatusBadge(isdone: isdone),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.taskdes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.event,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Due: ${_formatDate(task.dueAt)}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      if (review.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.rate_review_outlined,
                                size: 16, color: Colors.indigo),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'My review: $review',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.indigo),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final bool? isdone;

  const _StatusBadge({this.isdone});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = isdone == null
        ? ('Pending', Colors.grey, Icons.hourglass_empty)
        : isdone!
            ? ('Done', Colors.green, Icons.check_circle)
            : ('Not Done', Colors.red, Icons.cancel);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
