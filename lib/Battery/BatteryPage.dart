import 'package:flutter/material.dart';
import 'package:sudha_shree_products/Database/database_helper.dart';

class BatteryPage extends StatefulWidget {
  const BatteryPage({Key? key}) : super(key: key);

  @override
  State<BatteryPage> createState() => _BatteryPageState();
}

class _BatteryPageState extends State<BatteryPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _batteries = [];
  List<Map<String, dynamic>> _filteredBatteries = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _insertStaticData();
    _loadBatteries();
    _searchController.addListener(_filterBatteries);
  }

  // Insert static data only if not exists
  Future<void> _insertStaticData() async {
    List<Map<String, dynamic>> staticData = [
      {"name": "Exide Battery", "capacity": "150Ah", "price": 8000},
      {"name": "Amaron Battery", "capacity": "180Ah", "price": 9000},
      {"name": "Luminous Battery", "capacity": "120Ah", "price": 7500},
    ];

    for (var battery in staticData) {
      List<Map<String, dynamic>> existing =
          await _dbHelper.getBatteryByName(battery['name']);
      if (existing.isEmpty) {
        await _dbHelper.insertBattery(battery);
      }
    }
  }

  Future<void> _loadBatteries() async {
    final batteries = await _dbHelper.getBatteries();
    setState(() {
      _batteries = batteries;
      _filteredBatteries = batteries;
    });
  }

  void _filterBatteries() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBatteries = _batteries.where((battery) {
        return battery['name'].toLowerCase().contains(query);
      }).toList();
    });
  }

  // Add or Edit battery
  void _showBatteryDialog({Map<String, dynamic>? battery}) {
    final TextEditingController nameController =
        TextEditingController(text: battery?['name'] ?? '');
    final TextEditingController capacityController =
        TextEditingController(text: battery?['capacity'] ?? '');
    final TextEditingController priceController =
        TextEditingController(text: battery?['price']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(battery == null ? 'Add Battery' : 'Edit Battery'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: capacityController,
              decoration: const InputDecoration(labelText: 'Capacity'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () async {
              String name = nameController.text.trim();
              String capacity = capacityController.text.trim();
              double price = double.tryParse(priceController.text.trim()) ?? 0;

              if (name.isNotEmpty) {
                if (battery == null) {
                  await _dbHelper.insertBattery({
                    'name': name,
                    'capacity': capacity,
                    'price': price
                  });
                } else {
                  await _dbHelper.updateBattery(battery['id'], {
                    'name': name,
                    'capacity': capacity,
                    'price': price
                  });
                }
                await _loadBatteries();
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  // Delete with confirmation
  void _deleteBattery(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this battery?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Delete"),
            onPressed: () async {
              await _dbHelper.deleteBattery(id);
              await _loadBatteries();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Batteries"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showBatteryDialog(),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: "Search battery...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _filteredBatteries.isEmpty
                ? const Center(child: Text("No batteries found"))
                : ListView.builder(
                    itemCount: _filteredBatteries.length,
                    itemBuilder: (context, index) {
                      var battery = _filteredBatteries[index];
                      return ListTile(
                        title: Text(battery['name']),
                        subtitle: Text(
                            "Capacity: ${battery['capacity']} | Price: ₹${battery['price']}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  _showBatteryDialog(battery: battery),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteBattery(battery['id'] as int),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
