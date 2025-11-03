import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditFolderModelPage extends StatefulWidget {
  final DocumentSnapshot doc;

  const EditFolderModelPage({super.key, required this.doc});

  @override
  State<EditFolderModelPage> createState() => _EditFolderModelPageState();

}

class _EditFolderModelPageState extends State<EditFolderModelPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late Map<String, TextEditingController> _priceControllers;

  bool _isSaving = false;
  bool _isEditing = false;
  Future<bool> _onWillPop() async {
    if (_isEditing && !_isSaving) {
      return (await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Unsaved Changes'),
          content: Text('You have unsaved changes. Do you want to discard them?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancel')),
            TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text('Discard')),
          ],
        ),
      )) ?? false;
    }
    return true;
  }

  @override
  void initState() {
    final data = widget.doc.data() as Map<String, dynamic>;
    debugPrint("Ce2lite / RlM 9 Pro 5g:::  $data ");
    _brandController = TextEditingController(text: data['BRAND'] ?? '');
    _modelController = TextEditingController(text: data['MODELS'] ?? '');

    // Convert PRICES map from Firestore to controller map
    final Map<String, dynamic> priceData = Map<String, dynamic>.from(data['PRICES'] ?? {});
    _priceControllers = {
      for (var entry in priceData.entries)
        entry.key: TextEditingController(text: entry.value.toString())
    };

    super.initState();
  }

  String normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  Future<void> _updateFolderModel() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    // Build the PRICES map from controllers
    final Map<String, String> updatedPrices = {};
    _priceControllers.forEach((key, controller) {
      final value = controller.text.trim();
      if (value.isNotEmpty) {
        updatedPrices[key] = value;
      }
    });

    try {
      await FirebaseFirestore.instance.collection('folders').doc(widget.doc.id).update({
        'BRAND': _brandController.text.trim(),
        'MODELS': _modelController.text.trim(),
        'PRICES': updatedPrices,
        'NORMALIZED_MODELS': normalize(_modelController.text.trim().toLowerCase()),
        'NORMALIZED_MOBILE_PHONE_MODELS': normalize(_modelController.text.trim().toLowerCase()),
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Folder model updated successfully")));
      setState(() => _isEditing = false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _isSaving = false);
  }

  void _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this folder model?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text('Delete')),
        ],
      ),
    );

    if (confirm == true) {
      _deleteFolderModel();
    }
  }

  Future<void> _deleteFolderModel() async {
    try {
      await FirebaseFirestore.instance.collection('folders').doc(widget.doc.id).delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Folder model deleted")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
    }
  }

  void _addCompanyField() {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController newCompanyController = TextEditingController();
        return AlertDialog(
          title: Text("Add Company Price Field"),
          content: TextField(
            controller: newCompanyController,
            decoration: InputDecoration(labelText: "Company Name"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final companyName = newCompanyController.text.trim();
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
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: !_isEditing,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        style: TextStyle(fontWeight: FontWeight.bold),
        validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
      ),
    );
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
    return WillPopScope(
      onWillPop: _onWillPop,

      child: Scaffold(
        appBar: AppBar(
          title: Text('Edit Folder Model'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            IconButton(
              icon: Icon(_isEditing ? Icons.cancel : Icons.edit),
              tooltip: _isEditing ? 'Cancel Editing' : 'Edit Details',
              onPressed: () => setState(() => _isEditing = !_isEditing),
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
                const SizedBox(height: 20),
                Text(
                  'Prices (Per Company)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                ..._priceControllers.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: entry.value,
                            readOnly: !_isEditing,
                            decoration: InputDecoration(
                              labelText: '${entry.key} Price (₹)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        if (_isEditing)
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Remove ${entry.key}',
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Delete Company Price'),
                                  content: Text('Are you sure you want to remove "${entry.key}" from the price list?'),
                                  actions: [
                                    TextButton(
                                      child: Text('Cancel'),
                                      onPressed: () => Navigator.of(context).pop(false),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: Text('Delete'),
                                      onPressed: () => Navigator.of(context).pop(true),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                setState(() {
                                  _priceControllers.remove(entry.key);
                                });
                              }
                            },
                          ),

                      ],
                    ),
                  );
                }),
                if (_isEditing)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _addCompanyField,
                      icon: Icon(Icons.add),
                      label: Text("Add Company"),
                    ),
                  ),
                const SizedBox(height: 20),
                if (_isEditing)
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _updateFolderModel,
                    icon: Icon(Icons.save),
                    label: Text(_isSaving ? 'Saving...' : 'Update Folder'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
