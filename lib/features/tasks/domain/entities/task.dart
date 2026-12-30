import 'package:equatable/equatable.dart';

class Task extends Equatable {
  const Task({required this.id, required this.ownerId, required this.title,
    required this.description, required this.isCompleted, required this.createdAt});
  final String id, ownerId, title, description;
  final bool isCompleted;
  final DateTime createdAt;

  Task copyWith({String? title, String? description, bool? isCompleted}) => Task(
    id: id, ownerId: ownerId, title: title ?? this.title,
    description: description ?? this.description,
    isCompleted: isCompleted ?? this.isCompleted, createdAt: createdAt);

  @override
  List<Object?> get props => [id, ownerId, title, description, isCompleted, createdAt];
}
