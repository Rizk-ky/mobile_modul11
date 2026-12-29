import 'package:flutter/material.dart';
import 'package:modul_11/db_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _refreshItems() async {
    final data = await DbHelper.getItems();
    if (!mounted) return;
    setState(() {
      _items = data;
    });
  }

  Future<void> _updateItem(int id, String title, String? description) async {
    await DbHelper.updateItem(id, title, description);
    await _refreshItems();
  }

  Future<void> _createItem(String title, String? description) async {
    await DbHelper.createItem(title, description);
    await _refreshItems();
  }

  Future<void> _deleteItem(int id) async {
    await DbHelper.deleteItem(id);
    await _refreshItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SQLite CRUD')),
      body: _items.isEmpty
          ? const Center(child: Text('Belum ada data'))
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(_items[index]['title'] ?? ''),
                subtitle: Text(_items[index]['description'] ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _openFormModal(id: _items[index]['id']),
                      icon: const Icon(Icons.edit, color: Colors.blue),
                    ),
                    IconButton(
                      onPressed: () => _deleteItem(_items[index]['id']),
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFormModal,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({int? id}) {
    if (id != null) {
      final existingItem = _items.firstWhere((element) => element['id'] == id);
      titleController.text = existingItem['title'] ?? '';
      descriptionController.text = existingItem['description'] ?? '';
    } else {
      titleController.clear();
      descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final description = descriptionController.text.trim();
                if (title.isEmpty) return;

                if (id != null) {
                  await _updateItem(id, title, description);
                } else {
                  await _createItem(title, description);
                }
                if (!sheetContext.mounted) return;
                Navigator.of(sheetContext).pop();
              },
              child: Text(id != null ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
