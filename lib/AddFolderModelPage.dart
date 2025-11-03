import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddFolderModelPage extends StatefulWidget {
  @override
  _AddFolderModelPageState createState() => _AddFolderModelPageState();
}

class _AddFolderModelPageState extends State<AddFolderModelPage> {
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  // Dynamic price fields per company
  final Map<String, TextEditingController> _priceControllers = {
    'Bhajwad': TextEditingController(),
    'Quinix': TextEditingController(),
    'Anyfco': TextEditingController(),
    'Sk Royal': TextEditingController(),
    'Bhajwad WF': TextEditingController(),
  };

  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  String normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  Future<void> _saveToFirestore() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final brand = _brandController.text.trim();
    final model = _modelController.text.trim();

    // Construct PRICES map
    final prices = <String, String>{};
    _priceControllers.forEach((company, controller) {
      final value = controller.text.trim();
      if (value.isNotEmpty) {
        prices[company] = value;
      }
    });

    final data = {
      'BRAND': brand,
      'MODELS': model,
      'PRICES': prices,
      // Optional normalized fields
      'NORMALIZED_MODELS': normalize(model.toLowerCase()),
      'NORMALIZED_MOBILE_PHONE_MODELS': normalize(model.toLowerCase()), // update as needed
    };

    try {
      await FirebaseFirestore.instance.collection('folders').add(data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Folder model added successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _priceControllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Folder Model'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _brandController,
                decoration: InputDecoration(labelText: 'Brand'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Brand is required' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _modelController,
                decoration: InputDecoration(labelText: 'Model'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Model is required' : null,
              ),
              SizedBox(height: 20),
              Text(
                'Prices (per company)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ..._priceControllers.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextFormField(
                    controller: entry.value,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '${entry.key} Price (₹)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                );
              }).toList(),
              /// Add Company Button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _addCompanyField,
                  icon: Icon(Icons.add),
                  label: Text("Add Company"),
                ),
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveToFirestore,
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Save Folder Model'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _addCompanyField() {
    TextEditingController companyNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add Company Price Field"),
        content: TextField(
          controller: companyNameController,
          decoration: InputDecoration(labelText: "Company Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final companyName = companyNameController.text.trim();
              if (companyName.isNotEmpty && !_priceControllers.containsKey(companyName)) {
                setState(() {
                  _priceControllers[companyName] = TextEditingController();
                });
              }
              Navigator.pop(context);
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

}
