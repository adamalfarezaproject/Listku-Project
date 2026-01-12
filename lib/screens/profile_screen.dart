import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/task_service.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String email = '';
  String? photoPath;

  int totalTask = 0;
  int totalDone = 0;
  int totalUndone = 0;

  List<Map<String, dynamic>> upcomingTasks = [];

  bool notifEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadSummary();
    _loadNotifSetting();
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.getProfile();
    setState(() {
      name = data['name'] ?? '';
      email = data['email'] ?? '';
      photoPath = data['avatar'];
    });
  }

  Future<void> _loadNotifSetting() async {
    final data = await ProfileService.getProfile();
    notifEnabled = data['notif'] ?? true;
    NotificationService.setEnabled(notifEnabled);
    setState(() {});
  }

  Future<void> _saveNotif(bool value) async {
    setState(() => notifEnabled = value);
    NotificationService.setEnabled(value);

    await ProfileService.saveProfile(
      name,
      email,
      avatar: photoPath,
      notif: value,
    );
  }

  Future<void> _loadSummary() async {
    final tasks = await TaskService.getTasks();

    final taskOnly = tasks.where((e) => e['type'] == 'Tugas').toList();
    final done = taskOnly.where((e) => e['isDone'] == true).toList();
    final undone = taskOnly.where((e) => e['isDone'] != true).toList();

    undone.sort((a, b) {
      if (a['deadline'] == null) return 1;
      if (b['deadline'] == null) return -1;
      return a['deadline'].compareTo(b['deadline']);
    });

    setState(() {
      totalTask = taskOnly.length;
      totalDone = done.length;
      totalUndone = undone.length;
      upcomingTasks = undone.take(3).toList();
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ===================== FIX PESAN WHATSAPP =====================
  String _buildWhatsAppMessage(List<Map<String, dynamic>> tasks) {
    final undone = tasks
        .where((e) => e['type'] == 'Tugas' && e['isDone'] != true)
        .toList();

    if (undone.isEmpty) {
      return 'Tidak ada tugas yang belum selesai.';
    }

    final now = DateTime.now();
    String message =
        'TUGAS BELUM SELESAI\n'
        'Aplikasi: ListKu\n'
        'Update: ${now.day}-${now.month}-${now.year}\n\n';

    int no = 1;
    for (var task in undone) {
      message += '$no. ${task['title']}\n';

      if (task['deadline'] != null) {
        final d = DateTime.parse(task['deadline']);
        message +=
            '   Deadline: ${d.day}-${d.month}-${d.year} '
            '${d.hour.toString().padLeft(2, '0')}:'
            '${d.minute.toString().padLeft(2, '0')}\n';
      }

      final desc = task['description'] ?? '';
      if (desc.toString().trim().isNotEmpty) {
        final shortDesc =
            desc.length > 100 ? '${desc.substring(0, 100)}...' : desc;
        message += '   Catatan: $shortDesc\n';
      }

      message += '\n';
      no++;
    }

    message += 'Dikirim dari aplikasi ListKu';
    return message;
  }
  // ==============================================================

  Future<void> _shareToWhatsApp() async {
    final tasks = await TaskService.getTasks();
    final text = _buildWhatsAppMessage(tasks);
    final encodedText = Uri.encodeComponent(text);

    final waUri = Uri.parse('whatsapp://send?text=$encodedText');
    final webUri = Uri.parse('https://wa.me/?text=$encodedText');

    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp tidak ditemukan di perangkat'),
          ),
        );
      }
    }
  }

  double get progress => totalTask == 0 ? 0 : totalDone / totalTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      key: ValueKey(photoPath),
                      radius: 28,
                      backgroundColor: Colors.white24,
                      backgroundImage:
                          photoPath != null ? FileImage(File(photoPath!)) : null,
                      child: photoPath == null
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? 'Pengguna' : name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen(),
                                ),
                              );
                              _loadProfile();
                            },
                            child: const Text(
                              'Edit Profil',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: _logout,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text('Pengaturan', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),

              _card(
                child: Row(
                  children: [
                    Icon(Icons.notifications_active, color: primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Notifikasi Deadline',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Switch(
                      value: notifEnabled,
                      activeColor: primary,
                      onChanged: _saveNotif,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              _card(
                child: ListTile(
                  leading: const Icon(Icons.message, color: Colors.green),
                  title: const Text(
                    'Bagikan ke WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: const Text('Kirim daftar tugas ke WhatsApp'),
                  onTap: _shareToWhatsApp,
                ),
              ),

              const SizedBox(height: 24),
              Text('Progress Tugas', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),

              _card(
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 90,
                          height: 90,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.grey.shade300,
                            color: primary,
                          ),
                        ),
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        '$totalDone dari $totalTask tugas telah diselesaikan',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              Text('Statistik', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),

              Row(
                children: [
                  _statCard('Total', totalTask),
                  const SizedBox(width: 12),
                  _statCard('Selesai', totalDone),
                  const SizedBox(width: 12),
                  _statCard('Belum', totalUndone),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, double marginBottom = 0}) {
    return Container(
      margin: EdgeInsets.only(bottom: marginBottom),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: child,
    );
  }

  Widget _statCard(String title, int value) {
    return Expanded(
      child: _card(
        child: Column(
          children: [
            Text(
              value.toString(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
