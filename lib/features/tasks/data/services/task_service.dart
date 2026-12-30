import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';

class TaskFeed {
  const TaskFeed({
    required this.tasks,
    required this.isFromCache,
    required this.hasPendingWrites,
  });

  final List<Task> tasks;
  final bool isFromCache;
  final bool hasPendingWrites;
}

/// خدمات CRUD وStream Firestore ضمن المسار الخاص بـ UID.
class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  Stream<TaskFeed> watchTasks(String uid) => _collection(uid)
          .orderBy('createdAt', descending: true)
          .snapshots(includeMetadataChanges: true)
          .map((snap) {
        final tasks = snap.docs.map((doc) {
          final data = doc.data();
          final createdAt = data['createdAt'];

          return Task(
            id: doc.id,
            ownerId:
                data['ownerId'] is String ? data['ownerId'] as String : uid,
            title: data['title'] is String ? data['title'] as String : '',
            description: data['description'] is String
                ? data['description'] as String
                : '',
            isCompleted: data['isCompleted'] is bool
                ? data['isCompleted'] as bool
                : false,
            createdAt: createdAt is Timestamp
                ? createdAt.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0),
          );
        }).toList();

        return TaskFeed(
          tasks: tasks,
          isFromCache: snap.metadata.isFromCache,
          hasPendingWrites: snap.metadata.hasPendingWrites,
        );
      });

  Future<void> refreshTasks(String uid) async {
    await _collection(uid).get(
      const GetOptions(source: Source.server),
    );
  }

  Future<void> addTask(String uid, String title, String description) async {
    final trimmedTitle = title.trim();
    final trimmedDescription = description.trim();

    if (trimmedTitle.isEmpty) {
      throw ArgumentError('عنوان المهمة مطلوب.');
    }
    if (trimmedTitle.length > 90) {
      throw ArgumentError('عنوان المهمة يجب ألا يتجاوز 90 حرفًا.');
    }
    if (trimmedDescription.length > 500) {
      throw ArgumentError('الوصف يجب ألا يتجاوز 500 حرفًا.');
    }

    await _collection(uid).add({
      'ownerId': uid,
      'title': trimmedTitle,
      'description': trimmedDescription,
      'isCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(String uid, Task task) async {
    final trimmedTitle = task.title.trim();
    final trimmedDescription = task.description.trim();

    if (trimmedTitle.isEmpty) {
      throw ArgumentError('عنوان المهمة مطلوب.');
    }
    if (trimmedTitle.length > 90) {
      throw ArgumentError('عنوان المهمة يجب ألا يتجاوز 90 حرفًا.');
    }
    if (trimmedDescription.length > 500) {
      throw ArgumentError('الوصف يجب ألا يتجاوز 500 حرفًا.');
    }

    await _collection(uid).doc(task.id).update({
      'title': trimmedTitle,
      'description': trimmedDescription,
    });
  }

  Future<void> toggleTask(String uid, Task task) =>
      _collection(uid).doc(task.id).update({
        'isCompleted': !task.isCompleted,
      });

  Future<void> deleteTask(String uid, String id) =>
      _collection(uid).doc(id).delete();
}
