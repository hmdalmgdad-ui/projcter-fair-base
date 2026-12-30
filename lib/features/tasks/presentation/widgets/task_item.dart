import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

class TaskItem extends StatelessWidget {
  const TaskItem({super.key, required this.task, required this.onToggle, required this.onEdit, required this.onDelete});
  final Task task;
  final VoidCallback onToggle, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: scheme.surface, borderRadius: BorderRadius.circular(19),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .5))),
      child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        leading: Checkbox(value: task.isCompleted, onChanged: (_) => onToggle(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
        title: Text(task.title, style: TextStyle(fontWeight: FontWeight.w700,
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          color: task.isCompleted ? scheme.onSurfaceVariant : scheme.onSurface)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4),
          child: Text(task.description.isEmpty ? (task.isCompleted ? 'مهمة مكتملة' : 'لا يوجد وصف') : task.description,
            maxLines: 2, overflow: TextOverflow.ellipsis)),
        trailing: PopupMenuButton<String>(onSelected: (v) { if(v=='edit') onEdit(); if(v=='delete') onDelete(); },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('تعديل')),
            PopupMenuItem(value: 'delete', child: Text('حذف')),
          ]),
      ),
    );
  }
}
