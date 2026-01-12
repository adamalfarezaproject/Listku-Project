import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../services/notification_service.dart';

class AddItemScreen extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? task;
  final int? taskIndex;
  final DateTime? prefilledDate;

  AddItemScreen({
    super.key,
    this.isEdit = false,
    this.task,
    this.taskIndex,
    this.prefilledDate,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  String selectedType = 'Tugas';

  final titleController = TextEditingController();
  final descController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.task != null) {
      selectedType = widget.task!['type'];
      titleController.text = widget.task!['title'];
      descController.text = widget.task!['description'] ?? '';

      if (widget.task!['deadline'] != null) {
        final parsed = DateTime.parse(widget.task!['deadline']);
        selectedDate = parsed;
        selectedTime =
            TimeOfDay(hour: parsed.hour, minute: parsed.minute);
      }
    } else if (widget.prefilledDate != null) {
      selectedType = 'Tugas';
      selectedDate = widget.prefilledDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final fieldBg = primary.withOpacity(0.08);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Tugas' : 'Tambah Data'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jenis Data',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: const [
                DropdownMenuItem(value: 'Tugas', child: Text('Tugas')),
                DropdownMenuItem(value: 'Catatan', child: Text('Catatan')),
              ],
              onChanged: (v) => setState(() => selectedType = v!),
              decoration: InputDecoration(
                filled: true,
                fillColor: fieldBg,
                prefixIcon: Icon(Icons.category, color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text('Judul',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Masukkan judul',
                filled: true,
                fillColor: fieldBg,
                prefixIcon: Icon(Icons.title, color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text('Deskripsi',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Tambahkan deskripsi',
                filled: true,
                fillColor: fieldBg,
                prefixIcon: Icon(Icons.notes, color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (selectedType == 'Tugas') ...[
              Text('Deadline',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: Icon(Icons.calendar_month, color: primary),
                label: Text(
                  selectedDate == null || selectedTime == null
                      ? 'Pilih Deadline'
                      : '${selectedDate!.day}-${selectedDate!.month}-${selectedDate!.year} '
                        '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}',
                ),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (d == null) return;

                  final t = await showTimePicker(
                    context: context,
                    initialTime: selectedTime ?? TimeOfDay.now(),
                  );
                  if (t == null) return;

                  setState(() {
                    selectedDate =
                        DateTime(d.year, d.month, d.day, t.hour, t.minute);
                    selectedTime = t;
                  });
                },
              ),
            ],

            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                child: Text(widget.isEdit ? 'Update' : 'Simpan'),
                onPressed: () async {
                  if (titleController.text.trim().isEmpty) return;

                  final data = {
                    'type': selectedType,
                    'title': titleController.text.trim(),
                    'description': descController.text.trim(),
                    'deadline': selectedType == 'Tugas'
                        ? selectedDate!.toIso8601String()
                        : null,
                    'isDone': widget.task?['isDone'] ?? false,
                    'createdAt': widget.task?['createdAt'] ??
                        DateTime.now().toIso8601String(),
                  };

                  final notifId = widget.taskIndex ??
                      DateTime.now().millisecondsSinceEpoch ~/ 1000;

                  if (widget.isEdit) {
                    await TaskService.updateTask(widget.taskIndex!, data);
                    await NotificationService.cancel(notifId);
                  } else {
                    await TaskService.addTask(data);
                  }

                  if (mounted) {
                    Navigator.pop(context, true);
                  }

                  if (selectedType == 'Tugas') {
                    NotificationService.scheduleDeadline(
                      id: notifId,
                      title: titleController.text,
                      date: selectedDate!,
                    );
                    NotificationService.scheduleHMinusOne(
                      id: notifId,
                      title: titleController.text,
                      date: selectedDate!,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
