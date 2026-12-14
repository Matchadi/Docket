
import 'package:material_ui/material_ui.dart';
import '../models/task.dart';
import '../database/task_database.dart';
import '../services/notification_service.dart';
import 'edit_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final Task task;

  const TaskDetailsScreen({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Task _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFF8D9D6);
      case 'Medium':
        return const Color(0xFFFFEFC2);
      case 'Low':
        return const Color(0xFFDDF1E5);
      default:
        return const Color(0xFFDCEAF7);
    }
  }

  Color _priorityTextColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFF9B514C);
      case 'Medium':
        return const Color(0xFF96742B);
      case 'Low':
        return const Color(0xFF47765A);
      default:
        return const Color(0xFF315C85);
    }
  }

  Future<void> _toggleCompletion() async {
    final updatedTask = Task(
      id: _task.id,
      title: _task.title,
      description: _task.description,
      priority: _task.priority,
      dueDate: _task.dueDate,
      isCompleted: !_task.isCompleted,
    );

    await TaskDatabase.instance.updateTask(updatedTask);

    if (_task.id != null) {
      if (updatedTask.isCompleted) {
        await NotificationService.cancelTaskReminders(_task.id!);
      } else {
        await NotificationService.scheduleTaskReminders(
          taskId: _task.id!,
          taskTitle: updatedTask.title,
          dueDate: DateTime.parse(updatedTask.dueDate),
        );
      }
    }

    if (!mounted) return;

    setState(() {
      _task = updatedTask;
    });
  }

  Future<void> _editTask() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskScreen(task: _task),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF8FAFD),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete Task',
          style: TextStyle(
            color: Color(0xFF315C85),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this task?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF315C85)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Color(0xFFB75C58),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await TaskDatabase.instance.deleteTask(_task.id!);
      await NotificationService.cancelTaskReminders(_task.id!);

      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  Widget _detailCard({
    required String title,
    required Widget content,
    required IconData icon,
  }) {
    return _HoverEffect(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFEDF1F6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: const Color(0xFF8EB5D8),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF315C85),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dueDate = DateTime.parse(_task.dueDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text(
          'Task Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF315C85),
          ),
        ),
        backgroundColor: const Color(0xFFF8FAFD),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF315C85),
        ),
        actions: [
          _HoverEffect(
            interactive: true,
            child: IconButton(
              onPressed: _editTask,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Task',
            ),
          ),
          _HoverEffect(
            interactive: true,
            child: IconButton(
              onPressed: _deleteTask,
              icon: const Icon(
                Icons.delete_outline,
                color: Color(0xFFB75C58),
              ),
              tooltip: 'Delete Task',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _task.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF315C85),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _task.isCompleted
                  ? 'This task has been completed.'
                  : 'Keep track of this task until it is done.',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 25),

            _detailCard(
              title: 'Description',
              icon: Icons.notes_rounded,
              content: Text(
                _task.description?.isNotEmpty == true
                    ? _task.description!
                    : 'No description provided.',
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),

            _detailCard(
              title: 'Priority',
              icon: Icons.flag_outlined,
              content: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _priorityColor(_task.priority),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _task.priority,
                    style: TextStyle(
                      color: _priorityTextColor(_task.priority),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),

            _detailCard(
              title: 'Due Date',
              icon: Icons.calendar_today_outlined,
              content: Text(
                '${dueDate.month}/${dueDate.day}/${dueDate.year}',
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 15),

            _detailCard(
              title: 'Status',
              icon: Icons.check_circle_outline,
              content: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _task.isCompleted
                        ? const Color(0xFFDDF1E5)
                        : const Color(0xFFE7F0FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _task.isCompleted ? 'Completed' : 'Pending',
                    style: TextStyle(
                      color: _task.isCompleted
                          ? const Color(0xFF47765A)
                          : const Color(0xFF315C85),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            _HoverEffect(
              interactive: true,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _toggleCompletion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _task.isCompleted
                        ? const Color(0xFFFFEFC2)
                        : const Color(0xFFDDF1E5),
                    foregroundColor: _task.isCompleted
                        ? const Color(0xFF96742B)
                        : const Color(0xFF47765A),
                    elevation: 0,
                    padding: const EdgeInsets.all(17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _task.isCompleted
                        ? 'Mark as Pending'
                        : 'Mark as Completed',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverEffect extends StatefulWidget {
  final Widget child;
  final bool interactive;

  const _HoverEffect({
    this.interactive = false,
    required this.child,
  });

  @override
  State<_HoverEffect> createState() => _HoverEffectState();
}

class _HoverEffectState extends State<_HoverEffect> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: AnimatedScale(
        scale: _isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF315C85).withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
