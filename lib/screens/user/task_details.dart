import 'package:cph4/models/task_model/task_model.dart';
import 'package:cph4/models/task_reply/task_reply.dart';
import 'package:cph4/models/task_status/task_status.dart';
import 'package:cph4/providers/auth_provider.dart';
import 'package:cph4/providers/task_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TaskDetailsScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late final TextEditingController _review;
  bool _saving = false;
  bool _reviewLoaded = false;

  @override
  void initState() {
    super.initState();
    _review = TextEditingController();
  }

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _setStatus(bool done) async {
    final auth = context.read<AuthProvider>();
    await context.read<TaskProvider>().setStatus(
          taskId: widget.task.taskid,
          userId: auth.user!.id,
          isdone: done,
        );
  }

  Future<void> _saveReview() async {
    final msg = _review.text.trim();
    if (msg.isEmpty) {
      _showMsg('Please write a review first.');
      return;
    }
    setState(() => _saving = true);
    await context.read<TaskProvider>().addReply(
          taskId: widget.task.taskid,
          userId: context.read<AuthProvider>().user!.id,
          message: msg,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    _showMsg('Review saved.');
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final userId = auth.user?.id ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.task.tasktitle,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(widget.task.taskdes),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.event, size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                'Due: ${_formatDate(widget.task.dueAt)}',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
          const Divider(height: 32),

          const Text(
            'My Status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          StreamBuilder<TaskStatus?>(
            stream: taskProvider.streamMyStatus(widget.task.taskid, userId),
            builder: (context, statusSnap) {
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _setStatus(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Mark Done'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _setStatus(false),
                      icon: const Icon(Icons.close),
                      label: const Text('Not Done'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),
          StreamBuilder<TaskStatus?>(
            stream: taskProvider.streamMyStatus(widget.task.taskid, userId),
            builder: (context, statusSnap) {
              final status = statusSnap.data;
              if (status == null) {
                return const Text('You have not updated this task yet.',
                    style: TextStyle(color: Colors.grey));
              }
              final bool done = status.isdone;
              return Row(
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.cancel,
                    color: done ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Status: ${done ? 'Done' : 'Not Done'}',
                    style: TextStyle(
                      color: done ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (status.doneAt != null) ...[
                    const SizedBox(width: 12),
                    Text(
                      _formatDateTime(status.doneAt!),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              );
            },
          ),

          const Divider(height: 32),

          const Text(
            'My Review',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          StreamBuilder<TaskReply?>(
            stream: taskProvider.streamMyReply(widget.task.taskid, userId),
            builder: (context, replySnap) {
              final existing = replySnap.data?.message ?? '';
              if (!_reviewLoaded && existing.isNotEmpty) {
                _reviewLoaded = true;
                _review.text = existing;
              }

              return TextField(
                controller: _review,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                      'Write your review / comments about this task...',
                  border: OutlineInputBorder(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saving ? null : _saveReview,
            icon: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.send),
            label: const Text('Save Review'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }

  String _formatDateTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year} $h:$m';
  }
}
