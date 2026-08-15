import 'package:cloud_firestore/cloud_firestore.dart';

class TaskReply {
  final String id;
  final String userid;
  final String taskid;
  final String message;
  final DateTime createdAt;

  TaskReply({
    required this.id,
    required this.userid,
    required this.taskid,
    required this.message,
    required this.createdAt,
  });

  factory TaskReply.fromMap(Map<String, dynamic> data, String id) {
    return TaskReply(
      id: id,
      userid: data['userid'] ?? '',
      taskid: data['taskid'] ?? '',
      message: data['message'] ?? '',
      createdAt: (data['createdat'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
