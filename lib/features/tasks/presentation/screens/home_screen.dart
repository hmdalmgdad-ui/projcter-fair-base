import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/auth_error_messages.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/services/task_service.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../widgets/task_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});
  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _offline = false;
  UniqueKey _streamKey = UniqueKey();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _checkConnection();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (results) {
        final offline = results.isEmpty ||
            results.every((result) => result == ConnectivityResult.none);
        if (!mounted || offline == _offline) return;
        setState(() => _offline = offline);
        if (!offline) {
          _resumeSync();
        }
      },
    );
  }

  Future<void> _checkConnection() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (!mounted) return;
      setState(
        () => _offline = connectivity.isEmpty ||
            connectivity.every((result) => result == ConnectivityResult.none),
      );
    } catch (_) {
      if (mounted) setState(() => _offline = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await context.read<AuthService>().signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error))),
      );
    }
  }

  Future<void> _resumeSync({bool showSuccess = false}) async {
    final taskService = context.read<TaskService>();
    try {
      await FirebaseFirestore.instance.enableNetwork();
      await taskService.refreshTasks(widget.user.uid);
      if (mounted) setState(() => _streamKey = UniqueKey());
      if (mounted && showSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث المهام ومزامنتها.')),
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_firestoreErrorMessage(error))),
        );
      }
    }
  }

  Future<void> _refresh() async {
    await _checkConnection();
    if (_offline) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يوجد اتصال بالإنترنت.')),
        );
      }
      return;
    }

    await _resumeSync(showSuccess: true);
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<TaskService>();
    final bloc = context.read<TaskBloc>();
    return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
              title: const Text('مهامي',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              actions: [
                IconButton(
                    tooltip: 'تسجيل الخروج',
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout_rounded)),
                const SizedBox(width: 6)
              ]),
          floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _editDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة مهمة')),
          body: SafeArea(
              child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _HeroCard(email: widget.user.email ?? ''),
              if (_offline) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(children: [
                    Icon(Icons.wifi_off_rounded,
                        color: Theme.of(context).colorScheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          'لا يوجد اتصال بالشبكة. ستتم المزامنة عند عودة الاتصال.',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer)),
                    ),
                  ]),
                ),
              ],
              const SizedBox(height: 18),
              Row(children: [
                Text('قائمة المهام',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                Icon(_offline ? Icons.cloud_off_outlined : Icons.sync_rounded,
                    color: _offline ? Colors.orange : Colors.green, size: 18),
                const SizedBox(width: 5),
                Text(_offline ? 'غير متصل' : 'مزامنة مباشرة',
                    style: const TextStyle(fontSize: 12)),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: BlocListener<TaskBloc, TaskState>(
                  listener: (context, state) {
                    if (state.message != null) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text(state.message!),
                        ));
                    }
                  },
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: StreamBuilder<TaskFeed>(
                      key: _streamKey,
                      stream: service.watchTasks(widget.user.uid),
                      builder: (context, snapshot) {
                        if (snapshot.hasError && !snapshot.hasData) {
                          final error = snapshot.error;
                          final message = error is FirebaseException
                              ? _firestoreErrorMessage(error)
                              : 'حدث خطأ أثناء تحميل المهام. اسحب للأسفل للمحاولة مجددًا.';
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: 260,
                                child: _EmptyPanel(
                                  icon: Icons.error_outline,
                                  title: 'تعذر تحميل المهام',
                                  subtitle: message,
                                ),
                              ),
                            ],
                          );
                        }
                        if (!snapshot.hasData) {
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(
                                height: 260,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            ],
                          );
                        }

                        final feed = snapshot.data!;
                        final tasks = feed.tasks;
                        final done = tasks.where((t) => t.isCompleted).length;
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            if (snapshot.hasError)
                              _FeedError(
                                message: snapshot.error is FirebaseException
                                    ? _firestoreErrorMessage(
                                        snapshot.error! as FirebaseException,
                                      )
                                    : 'تعذر تحديث البيانات. اسحب للأسفل للمحاولة مجددًا.',
                                onRetry: _refresh,
                              ),
                            _SyncStatus(
                              fromCache: feed.isFromCache,
                              pendingWrites: feed.hasPendingWrites,
                              offline: _offline,
                            ),
                            if (tasks.isEmpty)
                              const SizedBox(
                                height: 230,
                                child: _EmptyPanel(
                                  icon: Icons.checklist_rounded,
                                  title: 'لا توجد مهام حتى الآن',
                                  subtitle:
                                      'أضف مهمتك الأولى وابدأ بتنظيم يومك.',
                                ),
                              )
                            else ...[
                              _Progress(total: tasks.length, done: done),
                              const SizedBox(height: 12),
                              for (final task in tasks)
                                TaskItem(
                                  task: task,
                                  onToggle: () => bloc.add(ToggleTask(task)),
                                  onEdit: () =>
                                      _editDialog(context, task: task),
                                  onDelete: () => _deleteDialog(context, task),
                                ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ]),
          )),
        ));
  }

  Future<void> _editDialog(BuildContext context, {Task? task}) async {
    final key = GlobalKey<FormState>();
    final title = TextEditingController(text: task?.title ?? '');
    final description = TextEditingController(text: task?.description ?? '');
    await showDialog<void>(
        context: context,
        builder: (dialogContext) => Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: Text(task == null ? 'إضافة مهمة' : 'تعديل المهمة'),
                content: SizedBox(
                    width: 420,
                    child: SingleChildScrollView(
                        child: Form(
                            key: key,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextFormField(
                                      controller: title,
                                      maxLength: 90,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return 'عنوان المهمة مطلوب';
                                        }
                                        return null;
                                      },
                                      decoration: const InputDecoration(
                                          labelText: 'عنوان المهمة',
                                          prefixIcon:
                                              Icon(Icons.title_rounded))),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                      controller: description,
                                      minLines: 2,
                                      maxLines: 4,
                                      maxLength: 500,
                                      decoration: const InputDecoration(
                                          labelText: 'الوصف (اختياري)',
                                          prefixIcon:
                                              Icon(Icons.notes_rounded))),
                                ])))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء')),
                  FilledButton(
                      onPressed: () {
                        if (!key.currentState!.validate()) {
                          return;
                        }
                        if (task == null) {
                          context
                              .read<TaskBloc>()
                              .add(AddTask(title.text, description.text));
                        } else {
                          context.read<TaskBloc>().add(EditTask(task.copyWith(
                              title: title.text.trim(),
                              description: description.text.trim())));
                        }
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('حفظ')),
                ],
              ),
            ));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      title.dispose();
      description.dispose();
    });
  }

  Future<void> _deleteDialog(BuildContext context, Task task) async {
    final accepted = await showDialog<bool>(
        context: context,
        builder: (d) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
                title: const Text('حذف المهمة؟'),
                content: Text('هل تريد حذف «${task.title}»؟'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(d, false),
                      child: const Text('إلغاء')),
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error),
                      onPressed: () => Navigator.pop(d, true),
                      child: const Text('حذف')),
                ])));
    if (accepted == true && context.mounted) {
      context.read<TaskBloc>().add(RemoveTask(task.id));
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.email});
  final String email;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [c.primary, Color.lerp(c.primary, c.tertiary, .4)!]),
            borderRadius: BorderRadius.circular(25)),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('خطوة بخطوة نحو إنجازك ✨',
                    style: TextStyle(
                        color: c.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 17)),
                const SizedBox(height: 7),
                Text(email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: c.onPrimary.withValues(alpha: .8),
                        fontSize: 12)),
                const SizedBox(height: 6),
                Text('رتّب أولوياتك وأنجز ما يهمك.',
                    style: TextStyle(color: c.onPrimary)),
              ])),
          Icon(Icons.track_changes_rounded,
              size: 48, color: c.onPrimary.withValues(alpha: .9)),
        ]));
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.total, required this.done});
  final int total, done;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: c.secondaryContainer,
            borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          Row(children: [
            Text('إنجاز المهام',
                style: TextStyle(
                    color: c.onSecondaryContainer,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('$done / $total',
                style: TextStyle(
                    color: c.onSecondaryContainer, fontWeight: FontWeight.w800))
          ]),
          const SizedBox(height: 10),
          ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  minHeight: 8,
                  backgroundColor:
                      c.onSecondaryContainer.withValues(alpha: .13))),
        ]));
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel(
      {required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Center(
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                      color: c.primaryContainer, shape: BoxShape.circle),
                  child: Icon(icon, size: 40, color: c.primary)),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.onSurfaceVariant, height: 1.5)),
            ])));
  }
}

String _firestoreErrorMessage(FirebaseException error) => switch (error.code) {
      'permission-denied' =>
        'رفضت قواعد Firestore الوصول. تحقق من صلاحيات المستخدم والقواعد المنشورة.',
      'unauthenticated' => 'انتهت جلسة الدخول. سجّل الدخول مجددًا.',
      'unavailable' ||
      'deadline-exceeded' =>
        'لا يمكن الوصول إلى الإنترنت أو خادم Firebase. تحقق من الاتصال واسحب للأسفل لإعادة المحاولة.',
      'failed-precondition' =>
        'قاعدة البيانات غير جاهزة أو يتطلب الاستعلام إعدادًا إضافيًا.',
      'not-found' => 'قاعدة Firestore غير موجودة لهذا المشروع.',
      'resource-exhausted' => 'تم تجاوز حد الاستخدام. حاول مجددًا لاحقًا.',
      _ => error.message ??
          'تعذر تحميل البيانات من Firebase. اسحب للأسفل للمحاولة مجددًا.',
    };

class _FeedError extends StatelessWidget {
  const _FeedError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('إعادة')),
        ],
      ),
    );
  }
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({
    required this.fromCache,
    required this.pendingWrites,
    required this.offline,
  });

  final bool fromCache;
  final bool pendingWrites;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final message = offline
        ? 'غير متصل — تعرض آخر نسخة محفوظة'
        : pendingWrites
            ? 'جارٍ مزامنة التغييرات…'
            : fromCache
                ? 'بيانات محفوظة — جارٍ الاتصال بالخادم'
                : 'تمت المزامنة';
    final icon = offline || fromCache
        ? Icons.cloud_off_outlined
        : pendingWrites
            ? Icons.sync_rounded
            : Icons.cloud_done_outlined;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(icon, size: 16, color: offline ? colors.error : colors.primary),
          const SizedBox(width: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: offline ? colors.error : colors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
