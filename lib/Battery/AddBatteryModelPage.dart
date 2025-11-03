import 'package:flutter/material.dart';
import 'package:sudha_shree_products/Database/database_helper.dart';

class AddBatteryModelPage extends StatefulWidget {
  const AddBatteryModelPage({super.key});

  @override
  _AddBatteryModelPageState createState() => _AddBatteryModelPageState();
}

class _AddBatteryModelPageState extends State<AddBatteryModelPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _phoneModelController = TextEditingController();
  final TextEditingController _mahController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  bool _isSaving = false;

  Future<void> _saveBatteryModel() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = {
        'name': _modelController.text.trim(),
        'brand': _brandController.text.trim(),
        'phone_models': _phoneModelController.text.trim(),
        'mah': _mahController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
      };

      await DatabaseHelper.instance.insertBattery(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Battery model added successfully')),
        );

        _brandController.clear();
        _modelController.clear();
        _phoneModelController.clear();
        _mahController.clear();
        _priceController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Battery Model'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(_brandController, 'Brand Name'),
              _buildTextField(_modelController, 'Model Code'),
              _buildTextField(_phoneModelController, 'Mobile Phone Models'),
              _buildTextField(_mahController, 'MAH'),
              _buildTextField(
                _priceController,
                'Price (INR)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveBatteryModel,
                icon: const Icon(Icons.save),
                label: Text(_isSaving ? 'Saving...' : 'Add Battery'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String labelText, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: labelText,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
    );
  }
}
