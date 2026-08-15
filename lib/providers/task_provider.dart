import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/task_model/task_model.dart';
import '../models/task_reply/task_reply.dart';
import '../models/task_status/task_status.dart';
import '../models/user_model/user_model.dart';

class TaskProvider extends ChangeNotifier {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<List<TaskModel>> streamAllTasks() {
    return db
        .collection('tasks')
        .orderBy('createdat', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => TaskModel.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<TaskModel>> streamMyTasks(String userId) {
    return db
        .collection('tasks')
        .where('assignedTo', arrayContains: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskModel.fromMap(d.data(), d.id))
            .toList()
          ..sort((a, b) => b.creatAt.compareTo(a.creatAt)));
  }

  Stream<List<UserModel>> streamUsers() {
    return db
        .collection('users')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => UserModel.fromMap(d.data(), d.id))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name)));
  }

  Stream<List<TaskStatus>> streamTaskStatuses(String taskId) {
    return db
        .collection('taskstatus')
        .where('taskid', isEqualTo: taskId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskStatus.fromMap(d.data(), d.id))
            .toList());
  }

  Stream<List<TaskReply>> streamTaskReplies(String taskId) {
    return db
        .collection('userreply')
        .where('taskid', isEqualTo: taskId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskReply.fromMap(d.data(), d.id))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Stream<TaskStatus?> streamMyStatus(String taskId, String userId) {
    return db
        .collection('taskstatus')
        .where('taskid', isEqualTo: taskId)
        .where('userid', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : TaskStatus.fromMap(snap.docs.first.data(), snap.docs.first.id));
  }

  Stream<TaskReply?> streamMyReply(String taskId, String userId) {
    return db
        .collection('userreply')
        .where('taskid', isEqualTo: taskId)
        .where('userid', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskReply.fromMap(d.data(), d.id))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        .map((list) => list.isEmpty ? null : list.first);
  }

  Future<void> addTask({
    required String title,
    required String desc,
    required DateTime dueAt,
    required List<String> assignedTo,
  }) async {
    await db.collection('tasks').add({
      'tasktitle': title.trim(),
      'taskdes': desc.trim(),
      'createdat': Timestamp.now(),
      'dueat': Timestamp.fromDate(dueAt),
      'isActive': true,
      'assignedTo': assignedTo,
    });
  }

  Future<void> setStatus({
    required String taskId,
    required String userId,
    required bool isdone,
  }) async {
    final query = await db
        .collection('taskstatus')
        .where('taskid', isEqualTo: taskId)
        .where('userid', isEqualTo: userId)
        .get();

    if (query.docs.isEmpty) {
      await db.collection('taskstatus').add({
        'taskid': taskId,
        'userid': userId,
        'isdone': isdone,
        'doneat': isdone ? Timestamp.now() : null,
      });
    } else {
      await query.docs.first.reference.update({
        'isdone': isdone,
        'doneat': isdone ? Timestamp.now() : null,
      });
    }
  }

  Future<void> addReply({
    required String taskId,
    required String userId,
    required String message,
  }) async {
    final msg = message.trim();
    if (msg.isEmpty) return;

    final query = await db
        .collection('userreply')
        .where('taskid', isEqualTo: taskId)
        .where('userid', isEqualTo: userId)
        .get();

    if (query.docs.isEmpty) {
      await db.collection('userreply').add({
        'taskid': taskId,
        'userid': userId,
        'message': msg,
        'createdat': Timestamp.now(),
      });
    } else {
      await query.docs.first.reference.update({
        'message': msg,
        'createdat': Timestamp.now(),
      });
    }
  }
}
