// lib/Pages/folder_page.dart
import 'package:flutter/material.dart';
import '../Database/database_helper.dart';

class FolderPage extends StatefulWidget {
  const FolderPage({Key? key}) : super(key: key);

  @override
  State<FolderPage> createState() => _FolderPageState();
}

class _FolderPageState extends State<FolderPage> {
  final dbHelper = DatabaseHelper.instance;

  List<Map<String, dynamic>> _folders = [];
  String _searchKeyword = "";

  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final data = _searchKeyword.isEmpty
        ? await dbHelper.getFolders()
        : await dbHelper.searchFolders(_searchKeyword);
    setState(() {
      _folders = data;
    });
  }

  void _showFolderDialog({Map<String, dynamic>? folder}) {
    if (folder != null) {
      _brandController.text = folder['brand'];
      _modelController.text = folder['model'];
      _priceController.text = folder['price'].toString();
    } else {
      _brandController.clear();
      _modelController.clear();
      _priceController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(folder == null ? 'Add Folder' : 'Edit Folder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Brand'),
            ),
            TextField(
              controller: _modelController,
              decoration: const InputDecoration(labelText: 'Model'),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final brand = _brandController.text.trim();
              final model = _modelController.text.trim();
              final price = double.tryParse(_priceController.text.trim()) ?? 0.0;

              if (brand.isEmpty || model.isEmpty) return;

              if (folder == null) {
                await dbHelper.insertFolder({
                  'brand': brand,
                  'model': model,
                  'price': price,
                });
              } else {
                await dbHelper.updateFolder(folder['id'], {
                  'brand': brand,
                  'model': model,
                  'price': price,
                });
              }

              Navigator.pop(context);
              _loadFolders();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Confirmation'),
        content: const Text('Are you sure you want to delete this folder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await dbHelper.deleteFolder(id);
              Navigator.pop(context);
              _loadFolders();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Folders'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                _searchKeyword = value;
                _loadFolders();
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _folders.length,
              itemBuilder: (_, index) {
                final folder = _folders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text("${folder['brand']} - ${folder['model']}"),
                    subtitle: Text("₹ ${folder['price']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showFolderDialog(folder: folder),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(folder['id']),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFolderDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
