import 'package:flutter/material.dart';
import '../services/task_service.dart';
import 'add_item_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  DateTime currentMonth = DateTime.now();
  DateTime? selectedDate;

  List<Map<String, dynamic>> allTasks = [];

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _loadTasks();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final data = await TaskService.getTasks();
    setState(() {
      allTasks = data.where((e) => e['type'] == 'Tugas').toList();
    });
  }

  List<Map<String, dynamic>> tasksOn(DateTime date) {
    return allTasks.where((task) {
      if (task['deadline'] == null) return false;
      final d = DateTime.parse(task['deadline']);
      return d.year == date.year &&
          d.month == date.month &&
          d.day == date.day;
    }).toList();
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
  }

  Color _deadlineColor(DateTime date, Color primary) {
    final diff = date.difference(DateTime.now()).inDays;
    if (diff == 0) return Colors.red;
    if (diff <= 2) return Colors.orange;
    return primary;
  }

  Color _taskDotColor(DateTime date, Color primary) {
    final tasks = tasksOn(date);
    if (tasks.isEmpty) return primary;

    final allDone = tasks.every((t) => t['isDone'] == true);
    if (allDone) return Colors.green;

    return _deadlineColor(date, primary);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    final daysInMonth =
        DateTime(currentMonth.year, currentMonth.month + 1, 0).day;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.calendar_month, color: primary),
                  const SizedBox(width: 10),
                  Text(
                    'Kalender',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),

            
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setState(() {
                        currentMonth = DateTime(
                          currentMonth.year,
                          currentMonth.month - 1,
                        );
                        _animController.forward(from: 0);
                      });
                    },
                  ),
                  Text(
                    '${_monthName(currentMonth.month)} ${currentMonth.year}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setState(() {
                        currentMonth = DateTime(
                          currentMonth.year,
                          currentMonth.month + 1,
                        );
                        _animController.forward(from: 0);
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            
            FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: daysInMonth,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    final date = DateTime(
                      currentMonth.year,
                      currentMonth.month,
                      index + 1,
                    );

                    final tasks = tasksOn(date);
                    final hasTask = tasks.isNotEmpty;
                    final isSelected = selectedDate != null &&
                        date.year == selectedDate!.year &&
                        date.month == selectedDate!.month &&
                        date.day == selectedDate!.day;

                    return GestureDetector(
                      onTap: () async {
                        setState(() => selectedDate = date);

                        if (tasks.isEmpty) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddItemScreen(prefilledDate: date),
                            ),
                          );
                          _loadTasks();
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary
                              : _isToday(date)
                                  ? primary.withOpacity(0.12)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: _isToday(date)
                              ? Border.all(color: primary)
                              : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                            if (hasTask)
                              Positioned(
                                bottom: 6,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color:
                                        _taskDotColor(date, primary),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            
            Expanded(
              child: selectedDate == null
                  ? const Center(
                      child: Text(
                        'Pilih tanggal untuk melihat tugas',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: tasksOn(selectedDate!).map((task) {
                        return Container(
                          margin:
                              const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.04),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.assignment,
                                  color: primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  task['title'],
                                  style: const TextStyle(
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(int m) {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[m];
  }
}
