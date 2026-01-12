import 'package:flutter/material.dart';
import '../services/task_service.dart';
import 'add_item_screen.dart';

class TaskScreen extends StatefulWidget {
  TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  int selectedIndex = 0;
  bool isGridView = false;

  final List<String> filters = ['Semua', 'Tugas', 'Catatan'];
  List<Map<String, dynamic>> allItems = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final data = await TaskService.getTasks();
    setState(() => allItems = data);
  }

  List<Map<String, dynamic>> get filteredItems {
    if (selectedIndex == 0) return allItems;
    if (selectedIndex == 1) {
      return allItems.where((e) => e['type'] == 'Tugas').toList();
    }
    return allItems.where((e) => e['type'] == 'Catatan').toList();
  }

  // ================= POPUP DETAIL =================
  void _showDetailDialog(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(item['title']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((item['description'] ?? '').isNotEmpty)
              Text(
                item['description'],
                style: const TextStyle(color: Colors.grey),
              ),
            if (item['type'] == 'Tugas' && item['deadline'] != null) ...[
              const SizedBox(height: 12),
              Text(
                'Deadline: ${item['deadline'].toString().substring(0, 10)}',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddItemScreen()),
          );
          _loadItems();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            /// FILTER
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                children: List.generate(filters.length, (index) {
                  final isActive = selectedIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isActive ? primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          filters[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            /// TOGGLE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: Icon(
                    isGridView ? Icons.list : Icons.grid_view,
                    color: primary,
                  ),
                  onPressed: () {
                    setState(() => isGridView = !isGridView);
                  },
                ),
              ),
            ),

            /// CONTENT
            Expanded(
              child: filteredItems.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada data',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )

                  /// ================= GRID VIEW =================
                  : isGridView
                      ? GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final realIndex = allItems.indexOf(item);
                            final isDone = item['isDone'] ?? false;

                            return GestureDetector(
                              onTap: () =>
                                  _showDetailDialog(context, item),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (item['type'] == 'Tugas')
                                          Checkbox(
                                            value: isDone,
                                            activeColor: primary,
                                            onChanged: (_) async {
                                              await TaskService.toggleDone(
                                                  realIndex);
                                              _loadItems();
                                            },
                                          ),
                                        Expanded(
                                          child: Text(
                                            item['title'],
                                            maxLines: 2,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if ((item['description'] ?? '')
                                        .isNotEmpty)
                                      Text(
                                        item['description'],
                                        maxLines: 3,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    const Spacer(),
                                    if (item['type'] == 'Tugas' &&
                                        item['deadline'] != null)
                                      Text(
                                        item['deadline']
                                            .toString()
                                            .substring(0, 10),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    Row(
                                      children: [
                                        _typeBadge(
                                            item['type'], primary),
                                        const Spacer(),
                                        IconButton(
                                          icon: Icon(Icons.edit,
                                              color: primary, size: 18),
                                          onPressed: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AddItemScreen(
                                                  isEdit: true,
                                                  task: item,
                                                  taskIndex:
                                                      realIndex,
                                                ),
                                              ),
                                            );
                                            _loadItems();
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red, size: 18),
                                          onPressed: () async {
                                            await TaskService.deleteTask(
                                                realIndex);
                                            _loadItems();
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )

                  /// ================= LIST VIEW =================
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final realIndex = allItems.indexOf(item);
                            final isDone = item['isDone'] ?? false;

                            return GestureDetector(
                              onTap: () =>
                                  _showDetailDialog(context, item),
                              child: Container(
                                margin:
                                    const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withOpacity(0.04),
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (item['type'] == 'Tugas')
                                          Checkbox(
                                            value: isDone,
                                            activeColor: primary,
                                            onChanged: (_) async {
                                              await TaskService.toggleDone(
                                                  realIndex);
                                              _loadItems();
                                            },
                                          ),
                                        Expanded(
                                          child: Text(
                                            item['title'],
                                            style: TextStyle(
                                              fontWeight:
                                                  FontWeight.w600,
                                              decoration: isDone
                                                  ? TextDecoration
                                                      .lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        _typeBadge(
                                            item['type'], primary),
                                      ],
                                    ),
                                    if ((item['description'] ?? '')
                                        .isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 8, top: 6),
                                        child: Text(
                                          item['description'],
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    if (item['type'] == 'Tugas' &&
                                        item['deadline'] != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 8, top: 4),
                                        child: Text(
                                          'Deadline: ${item['deadline'].toString().substring(0, 10)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit,
                                              color: primary, size: 20),
                                          onPressed: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AddItemScreen(
                                                  isEdit: true,
                                                  task: item,
                                                  taskIndex:
                                                      realIndex,
                                                ),
                                              ),
                                            );
                                            _loadItems();
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red,
                                              size: 20),
                                          onPressed: () async {
                                            await TaskService.deleteTask(
                                                realIndex);
                                            _loadItems();
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeBadge(String type, Color primary) {
    final isTask = type == 'Tugas';
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isTask
            ? primary.withOpacity(0.15)
            : Colors.green.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isTask ? primary : Colors.green,
        ),
      ),
    );
  }
}
