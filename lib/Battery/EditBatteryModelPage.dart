import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditBatteryModelPage extends StatefulWidget {
  final DocumentSnapshot doc;

  const EditBatteryModelPage({super.key, required this.doc});

  @override
  State<EditBatteryModelPage> createState() => _EditBatteryModelPageState();
}

class _EditBatteryModelPageState extends State<EditBatteryModelPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _phoneModelController;
  late TextEditingController _mahController;
  late TextEditingController _priceController;

  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void initState() {
    final data = widget.doc.data() as Map<String, dynamic>;
    _brandController = TextEditingController(text: data['BRAND']);
    _modelController = TextEditingController(text: data['MODELS']);
    _phoneModelController = TextEditingController(text: data['MOBILE PHONE MODELS']);
    _mahController = TextEditingController(text: data['MAH']);
    _priceController = TextEditingController(text: data['PRICES']);
    super.initState();
  }
  String normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  Future<void> _updateBatteryModel() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('battery_models').doc(widget.doc.id).update({
        'BRAND': _brandController.text.trim(),
        'MODELS': _modelController.text.trim(),
        'MOBILE PHONE MODELS': _phoneModelController.text.trim(),
        'MAH': _mahController.text.trim(),
        'PRICES': _priceController.text.trim(),
        'NORMALIZED_MODELS': normalize(_modelController.text.trim().toLowerCase()),
        'NORMALIZED_MOBILE_PHONE_MODELS': normalize(_phoneModelController.text.trim().toLowerCase()),
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Battery model updated successfully")));
      setState(() {
        _isEditing = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Battery Model'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.cancel : Icons.edit),
            tooltip: _isEditing ? 'Cancel Editing' : 'Edit Details',
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            tooltip: 'Delete Model',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(_brandController, 'Brand'),
              _buildTextField(_modelController, 'Model'),
              _buildTextField(_phoneModelController, 'Mobile Phone Models'),
              _buildTextField(_mahController, 'MAH'),
              _buildTextField(_priceController, 'Price'),
              const SizedBox(height: 20),
              if (_isEditing)
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _updateBatteryModel,
                  icon: Icon(Icons.save),
                  label: Text(_isSaving ? 'Saving...' : 'Update Battery'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this battery model?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text('Delete')),
        ],
      ),
    );

    if (confirm == true) {
      _deleteBatteryModel();
    }
  }

  Future<void> _deleteBatteryModel() async {
    try {
      await FirebaseFirestore.instance.collection('battery_models').doc(widget.doc.id).delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Battery model deleted")));
      Navigator.pop(context); // Go back after deletion
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
    }
  }


  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        style: TextStyle(fontWeight: FontWeight.bold), // Bold input text

        controller: controller,
        decoration: InputDecoration(
          labelText: label,
           border: OutlineInputBorder(),
        ),
        readOnly: !_isEditing,
        validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
      ),
    );
  }

}
