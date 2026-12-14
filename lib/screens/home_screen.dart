
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../database/task_database.dart';
import '../services/notification_service.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';
import 'about_screen.dart';
import 'main_management_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  String _selectedFilter = 'All';
  String _selectedPriority = 'All';
  bool _isLoading = true;

  bool _webRemindersEnabled = false;
  Timer? _webReminderTimer;

  final Set<String> _sentWebReminders = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _webReminderTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final tasks = await TaskDatabase.instance.getAllTasks();

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });

    if (kIsWeb && _webRemindersEnabled) {
      _checkWebReminders();
    }
  }

  Future<void> _enableWebReminders() async {
    final granted =
        await NotificationService.requestWebPermission();

    if (!mounted) return;

    if (granted) {
      setState(() {
        _webRemindersEnabled = true;
      });

      _checkWebReminders();

      _webReminderTimer?.cancel();

      _webReminderTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _checkWebReminders(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Web reminders enabled!'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please allow browser notifications.',
          ),
        ),
      );
    }
  }

  Future<void> _checkWebReminders() async {
    if (!kIsWeb || !_webRemindersEnabled) return;

    final now = DateTime.now();

    if (now.hour < 5) return;

    for (final task in _tasks) {
      if (task.id == null || task.isCompleted) continue;

      final dueDate = DateTime.parse(task.dueDate);

      final dueDay = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
      );

      final today = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final difference = dueDay.difference(today).inDays;

      String? message;

      if (difference == 1) {
        message = 'Your task is due tomorrow.';
      } else if (difference == 0) {
        message = 'Your task is due today!';
      }

      if (message == null) continue;

      final reminderKey = '${task.id}_$difference';

      if (_sentWebReminders.contains(reminderKey)) {
        continue;
      }

      await NotificationService.showWebReminder(
        id: (task.id! * 2) + (difference == 0 ? 1 : 0),
        taskTitle: task.title,
        message: message,
      );

      _sentWebReminders.add(reminderKey);
    }
  }

  List<Task> get _filteredTasks {
    return _tasks.where((task) {
      final matchesStatus = _selectedFilter == 'All' ||
          (_selectedFilter == 'Pending' && !task.isCompleted) ||
          (_selectedFilter == 'Completed' && task.isCompleted);

      final matchesPriority = _selectedPriority == 'All' ||
          task.priority == _selectedPriority;

      return matchesStatus && matchesPriority;
    }).toList();
  }

  List<Task> get _upcomingTasks {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    final upcoming = _tasks.where((task) {
      if (task.isCompleted) return false;

      final dueDate = DateTime.parse(task.dueDate);
      final dueDay = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
      );

      return !dueDay.isBefore(todayDate);
    }).toList();

    upcoming.sort(
      (a, b) => a.dueDate.compareTo(b.dueDate),
    );

    return upcoming;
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

  Future<void> _openAddTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    await _loadTasks();
  }

  Future<void> _openTaskDetails(Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(task: task),
      ),
    );

    await _loadTasks();
  }

  Future<void> _openManagement() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MainManagementScreen(),
      ),
    );

    await _loadTasks();
  }

  String _formatDueDate(String date) {
    final dueDate = DateTime.parse(date);
    return '${dueDate.month}/${dueDate.day}/${dueDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount =
        _tasks.where((task) => !task.isCompleted).length;

    final completedCount =
        _tasks.where((task) => task.isCompleted).length;

    final highPriorityCount = _tasks
        .where((task) => task.priority == 'High' && !task.isCompleted)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text(
          'Docket',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF315C85),
          ),
        ),
        backgroundColor: const Color(0xFFF8FAFD),
        elevation: 0,
        actions: [
          _HoverEffect(
            interactive: true,
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AboutScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.info_outline,
                color: Color(0xFF315C85),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8EB5D8),
              ),
            )
          : RefreshIndicator(
              color: const Color(0xFF315C85),
              onRefresh: _loadTasks,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your Tasks',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF315C85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Keep track of your tasks and deadlines.',
                    style: TextStyle(color: Colors.black54),
                  ),

                  if (kIsWeb) ...[
                    const SizedBox(height: 16),
                    _HoverEffect(
                      interactive: true,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _webRemindersEnabled
                              ? null
                              : _enableWebReminders,
                          icon: const Icon(
                            Icons.notifications_active,
                          ),
                          label: Text(
                            _webRemindersEnabled
                                ? 'Reminders Enabled'
                                : 'Enable Reminders',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDCEAF7),
                            foregroundColor: const Color(0xFF315C85),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      _summaryCard(
                        'Pending',
                        pendingCount,
                        const Color(0xFFE7F0FA),
                      ),
                      const SizedBox(width: 10),
                      _summaryCard(
                        'Completed',
                        completedCount,
                        const Color(0xFFDDF1E5),
                      ),
                      const SizedBox(width: 10),
                      _summaryCard(
                        'High Priority',
                        highPriorityCount,
                        const Color(0xFFF8D9D6),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _HoverEffect(
                    interactive: true,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _openManagement,
                        icon: const Icon(Icons.manage_search_rounded),
                        label: const Text('Manage Tasks'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8E1F5),
                          foregroundColor: const Color(0xFF66558A),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Upcoming Deadlines',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Color(0xFF315C85),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_upcomingTasks.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'No upcoming deadlines.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    )
                  else
                    ..._upcomingTasks.map((task) {
                      return _HoverEffect(
                        interactive: true,
                        child: Card(
                          color: Colors.white,
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: Color(0xFFEDF1F6),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            onTap: () => _openTaskDetails(task),
                            title: Text(
                              task.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF315C85),
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due: ${_formatDueDate(task.dueDate)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _priorityColor(task.priority),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${task.priority} Priority',
                                      style: TextStyle(
                                        color: _priorityTextColor(task.priority),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF8EB5D8),
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 20),

                  const Text(
                    'Filter Tasks',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFF315C85),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    children: ['All', 'Pending', 'Completed'].map((filter) {
                      final isSelected = _selectedFilter == filter;

                      return _HoverEffect(
                        interactive: true,
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          selectedColor: const Color(0xFFDCEAF7),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFFB7D0E8)
                                : const Color(0xFFDCE6F0),
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? const Color(0xFF315C85)
                                : Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 18),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedPriority,
                    decoration: InputDecoration(
                      labelText: 'Priority',
                      labelStyle: const TextStyle(
                        color: Color(0xFF315C85),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFFDCE6F0),
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: ['All', 'High', 'Medium', 'Low'].map((priority) {
                      return DropdownMenuItem(
                        value: priority,
                        child: Text(
                          priority,
                          style: TextStyle(
                            color: priority == 'All'
                                ? const Color(0xFF315C85)
                                : _priorityTextColor(priority),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedPriority = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Task List',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF315C85),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_filteredTasks.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 45,
                              color: Color(0xFFB7CDE2),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No tasks found.',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF315C85),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Add a new task to get started!',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._filteredTasks.map((task) {
                      return _HoverEffect(
                        interactive: true,
                        child: Card(
                          color: Colors.white,
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: Color(0xFFEDF1F6),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            onTap: () => _openTaskDetails(task),
                            leading: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: task.isCompleted
                                  ? const Color(0xFF6EAA83)
                                  : const Color(0xFF8EB5D8),
                              size: 27,
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF315C85),
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _priorityColor(task.priority),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${task.priority} Priority',
                                      style: TextStyle(
                                        color: _priorityTextColor(task.priority),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Due: ${_formatDueDate(task.dueDate)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF8EB5D8),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
      floatingActionButton: _HoverEffect(
        interactive: true,
        child: FloatingActionButton(
          onPressed: _openAddTask,
          backgroundColor: const Color(0xFFDCEAF7),
          foregroundColor: const Color(0xFF315C85),
          elevation: 2,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _summaryCard(String title, int count, Color backgroundColor) {
    return Expanded(
      child: _HoverEffect(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF315C85),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF52677C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable hover animation for cards and interactive elements.
class _HoverEffect extends StatefulWidget {
  final Widget child;
  final bool interactive;

  const _HoverEffect({
    required this.child,
    this.interactive = false,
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
        if (!_isHovered) {
          setState(() {
            _isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (_isHovered) {
          setState(() {
            _isHovered = false;
          });
        }
      },
      child: AnimatedScale(
        scale: _isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF315C85).withValues(alpha: 0.12),
                      blurRadius: 12,
                      spreadRadius: 1,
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
