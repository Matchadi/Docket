
import 'package:material_ui/material_ui.dart';
import '../database/task_database.dart';
import '../models/task.dart';
import 'task_details_screen.dart';

class MainManagementScreen extends StatefulWidget {
  const MainManagementScreen({super.key});

  @override
  State<MainManagementScreen> createState() =>
      _MainManagementScreenState();
}

class _MainManagementScreenState extends State<MainManagementScreen> {
  List<Task> _tasks = [];
  String _selectedPriority = 'All';
  String _selectedSort = 'Due Date';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await TaskDatabase.instance.getAllTasks();

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
    });
  }

  String _formatDueDate(String date) {
    final parsedDate = DateTime.parse(date);

    final month = parsedDate.month.toString().padLeft(2, '0');
    final day = parsedDate.day.toString().padLeft(2, '0');
    final year = parsedDate.year.toString();

    return '$month/$day/$year';
  }

  List<Task> get _filteredTasks {
    final filtered = _tasks.where((task) {
      if (_selectedPriority == 'All') return true;
      return task.priority == _selectedPriority;
    }).toList();

    if (_selectedSort == 'Due Date') {
      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    } else {
      filtered.sort(
        (a, b) => a.title.toLowerCase().compareTo(
              b.title.toLowerCase(),
            ),
      );
    }

    return filtered;
  }

  Future<void> _toggleCompletion(Task task) async {
    final updatedTask = Task(
      id: task.id,
      title: task.title,
      description: task.description,
      priority: task.priority,
      dueDate: task.dueDate,
      isCompleted: !task.isCompleted,
    );

    await TaskDatabase.instance.updateTask(updatedTask);
    await _loadTasks();
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFF8D9D6);
      case 'Medium':
        return const Color(0xFFFFEFC2);
      default:
        return const Color(0xFFDDF1E5);
    }
  }

  Color _priorityTextColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFF9B514C);
      case 'Medium':
        return const Color(0xFF96742B);
      default:
        return const Color(0xFF47765A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFD),
        foregroundColor: const Color(0xFF315C85),
        title: const Text(
          'Main Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage your tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF315C85),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _HoverEffect(
                        interactive: true,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedPriority,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFDCE6F0),
                              ),
                            ),
                          ),
                          items: ['All', 'High', 'Medium', 'Low']
                              .map((priority) {
                            return DropdownMenuItem(
                              value: priority,
                              child: Text(priority),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedPriority = value;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _HoverEffect(
                        interactive: true,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedSort,
                          decoration: InputDecoration(
                            labelText: 'Sort by',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFDCE6F0),
                              ),
                            ),
                          ),
                          items: ['Due Date', 'Title'].map((sort) {
                            return DropdownMenuItem(
                              value: sort,
                              child: Text(sort),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedSort = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredTasks.isEmpty
                ? const Center(
                    child: Text(
                      'No tasks found.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadTasks,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = _filteredTasks[index];

                        return _HoverEffect(
                          interactive: true,
                          child: Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isCompleted,
                                activeColor: const Color(0xFF8EBB9B),
                                onChanged: (_) =>
                                    _toggleCompletion(task),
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
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Due: ${_formatDueDate(task.dueDate)}',
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _priorityColor(
                                              task.priority,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            task.priority,
                                            style: TextStyle(
                                              color: _priorityTextColor(
                                                task.priority,
                                              ),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          task.isCompleted
                                              ? 'Completed'
                                              : 'Pending',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: task.isCompleted
                                                ? const Color(0xFF47765A)
                                                : Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: Color(0xFF8EAAC4),
                              ),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        TaskDetailsScreen(task: task),
                                  ),
                                );

                                if (result == true) {
                                  await _loadTasks();
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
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
                      color: const Color(0xFF315C85)
                          .withValues(alpha: 0.12),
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
