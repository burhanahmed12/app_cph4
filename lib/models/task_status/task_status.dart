import 'package:cloud_firestore/cloud_firestore.dart';

class TaskStatus {
  final String id;
  final String userid;
  final String taskid;
  final bool isdone;
  final DateTime? doneAt;

  TaskStatus({
    required this.id,
    required this.userid,
    required this.taskid,
    required this.isdone,
    this.doneAt,
  });

  factory TaskStatus.fromMap(Map<String, dynamic> data, String id) {
    return TaskStatus(
      id: id,
      userid: data['userid'] ?? '',
      taskid: data['taskid'] ?? '',
      isdone: data['isdone'] ?? false,
      doneAt: (data['doneat'] as Timestamp?)?.toDate(),
    );
  }
}
