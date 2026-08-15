import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String taskid;
  final String tasktitle;
  final String taskdes;
  final DateTime creatAt;
  final DateTime dueAt;
  final bool isActive;
  final List<String> assignedTo;

  TaskModel({
    required this.taskid,
    required this.tasktitle,
    required this.taskdes,
    required this.creatAt,
    required this.dueAt,
    required this.isActive,
    required this.assignedTo,
  });

  factory TaskModel.fromMap(Map<String, dynamic> data, String id) {
    return TaskModel(
      taskid: id,
      tasktitle: data['tasktitle'] ?? '',
      taskdes: data['taskdes'] ?? '',
      creatAt: (data['createdat'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dueAt: (data['dueat'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      assignedTo: List<String>.from(data['assignedTo'] ?? const []),
    );
  }
}
