import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class CustomerCreationPage extends StatefulWidget {
  const CustomerCreationPage({super.key});

  @override
  State<CustomerCreationPage> createState() => _CustomerCreationPageState();
}

class _CustomerCreationPageState extends State<CustomerCreationPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _locationController = TextEditingController();
  final _shopController = TextEditingController();

  late TabController _tabController;
  Database? _database;
  List<Map<String, dynamic>> _customers = [];
  int? _editingCustomerId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), 'customers.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, mobile TEXT, location TEXT, shop TEXT)',
        );
      },
      version: 1,
    );
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final data = await _database!.query('customers', orderBy: 'id DESC');
    setState(() {
      _customers = data;
    });
  }

  Future<void> _saveCustomer() async {
    if (_formKey.currentState!.validate()) {
      final customer = {
        "name": _nameController.text.trim(),
        "mobile": _mobileController.text.trim(),
        "location": _locationController.text.trim(),
        "shop": _shopController.text.trim(),
      };

      if (_editingCustomerId == null) {
        await _database!.insert('customers', customer);
      } else {
        await _database!.update('customers', customer,
            where: "id = ?", whereArgs: [_editingCustomerId]);
        _editingCustomerId = null;
      }

      _clearForm();
      _loadCustomers();
      _tabController.animateTo(1);
    }
  }

  void _clearForm() {
    _nameController.clear();
    _mobileController.clear();
    _locationController.clear();
    _shopController.clear();
    setState(() {
      _editingCustomerId = null;
    });
  }

  void _editCustomer(Map<String, dynamic> customer) {
    setState(() {
      _editingCustomerId = customer['id'];
      _nameController.text = customer['name'] ?? '';
      _mobileController.text = customer['mobile'] ?? '';
      _locationController.text = customer['location'] ?? '';
      _shopController.text = customer['shop'] ?? '';
      _tabController.animateTo(0);
    });
  }

  Future<void> _deleteCustomer(int id) async {
    await _database!.delete('customers', where: "id = ?", whereArgs: [id]);
    _loadCustomers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Customer Management"),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          indicatorColor: Colors.blue,
          tabs: const [
            Tab(icon: Icon(Icons.add_circle_outline), text: "Create"),
            Tab(icon: Icon(Icons.list_alt), text: "View"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCreateTab(),
          _buildViewTab(),
        ],
      ),
    );
  }

  Widget _buildCreateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTextField(_nameController, "Name", Icons.person),
            const SizedBox(height: 12),
            _buildTextField(_mobileController, "Mobile", Icons.phone,
                keyboard: TextInputType.phone),
            const SizedBox(height: 12),
            _buildTextField(_locationController, "Location", Icons.location_on),
            const SizedBox(height: 12),
            _buildTextField(_shopController, "Shop Name", Icons.store),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(
                  _editingCustomerId == null ? Icons.save : Icons.update),
              label: Text(_editingCustomerId == null ? "Save" : "Update"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _saveCustomer,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon,
      {TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? "Required" : null,
    );
  }

  Widget _buildViewTab() {
    if (_customers.isEmpty) {
      return const Center(child: Text("No customers found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _customers.length,
      itemBuilder: (context, index) {
        final customer = _customers[index];
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(customer['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("📱 ${customer['mobile'] ?? ''}"),
                Text("📍 ${customer['location'] ?? ''}"),
                Text("🏪 ${customer['shop'] ?? ''}"),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _editCustomer(customer),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteCustomer(customer['id']),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
