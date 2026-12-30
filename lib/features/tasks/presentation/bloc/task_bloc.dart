import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/task_service.dart';
import '../../domain/entities/task.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class AddTask extends TaskEvent {
  const AddTask(this.title, this.description);
  final String title, description;
  @override
  List<Object?> get props => [title, description];
}

class EditTask extends TaskEvent {
  const EditTask(this.task);
  final Task task;
  @override
  List<Object?> get props => [task];
}

class ToggleTask extends TaskEvent {
  const ToggleTask(this.task);
  final Task task;
  @override
  List<Object?> get props => [task];
}

class RemoveTask extends TaskEvent {
  const RemoveTask(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

enum TaskActionStatus { idle, loading, success, failure }

class TaskState extends Equatable {
  const TaskState({this.status = TaskActionStatus.idle, this.message});
  final TaskActionStatus status;
  final String? message;
  @override
  List<Object?> get props => [status, message];
}

/// Bloc يدير أوامر CRUD، ويترك تحديث قائمة المهام للـ StreamBuilder المباشر.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc(this.service, this.uid) : super(const TaskState()) {
    on<AddTask>((e, emit) => _perform(
        emit,
        () => service.addTask(uid, e.title, e.description),
        'تمت إضافة المهمة.'));
    on<EditTask>((e, emit) => _perform(
        emit, () => service.updateTask(uid, e.task), 'تم تعديل المهمة.'));
    on<ToggleTask>((e, emit) => _perform(
        emit, () => service.toggleTask(uid, e.task), 'تم تحديث حالة المهمة.'));
    on<RemoveTask>((e, emit) =>
        _perform(emit, () => service.deleteTask(uid, e.id), 'تم حذف المهمة.'));
  }
  final TaskService service;
  final String uid;

  Future<void> _perform(Emitter<TaskState> emit,
      Future<void> Function() operation, String success) async {
    emit(const TaskState(status: TaskActionStatus.loading));
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.isEmpty ||
          connectivity.every((result) => result == ConnectivityResult.none)) {
        emit(const TaskState(
          status: TaskActionStatus.failure,
          message: 'لا يوجد اتصال بالشبكة. اتصل بالإنترنت ثم أعد المحاولة.',
        ));
        return;
      }
      await operation().timeout(const Duration(seconds: 20));
      emit(TaskState(status: TaskActionStatus.success, message: success));
    } catch (error) {
      final message = switch (error) {
        FirebaseException(code: 'permission-denied') =>
          'لا تملك صلاحية لهذه العملية. تحقق من قواعد Firestore.',
        FirebaseException(code: 'unauthenticated') =>
          'انتهت جلسة الدخول. سجّل الدخول مجددًا.',
        FirebaseException(code: 'unavailable') ||
        FirebaseException(code: 'deadline-exceeded') =>
          'تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجددًا.',
        FirebaseException(code: 'failed-precondition') =>
          'الخدمة غير جاهزة. تحقق من إعداد قاعدة Firestore.',
        FirebaseException(code: 'not-found') =>
          'لم تعد هذه المهمة موجودة. حدّث القائمة وحاول مجددًا.',
        FirebaseException(code: 'resource-exhausted') =>
          'تم تجاوز حد الاستخدام مؤقتًا. حاول لاحقًا.',
        TimeoutException() =>
          'تأخر رد Firebase. تحقق من الإنترنت؛ قد تحتاج إلى إعادة المحاولة.',
        ArgumentError() =>
          error.toString().replaceFirst('Invalid argument(s): ', ''),
        _ => 'حدث خطأ غير متوقع. تحقق من اتصال الإنترنت وحاول مجددًا.',
      };
      emit(TaskState(status: TaskActionStatus.failure, message: message));
    }
  }
}
