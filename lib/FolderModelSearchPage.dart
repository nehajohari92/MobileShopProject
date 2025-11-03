import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sudha_shree_products/AddFolderModelPage.dart';

import 'EditFolderModelPage.dart';

class FolderModelSearchPage extends StatefulWidget {
  @override
  _FolderModelSearchPageState createState() => _FolderModelSearchPageState();
}

class _FolderModelSearchPageState extends State<FolderModelSearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _results = [];
  bool _isLoading = false;

  Future<void> _fetchAllFolderModels() async {
    setState(() {
      _isLoading = true;
      _results.clear();
    });

    final firestore = FirebaseFirestore.instance;

    try {
      final snapshot = await firestore.collection('folders').get();
      final allDocs = snapshot.docs;

      allDocs.sort((a, b) {
        final brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
        final brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';

        if (brandA != brandB) {
          return brandA.compareTo(brandB);
        }

        final modelA = a.data()['MODELS']?.toString().toLowerCase() ?? '';
        final modelB = b.data()['MODELS']?.toString().toLowerCase() ?? '';
        return modelA.compareTo(modelB);
      });

      setState(() {
        _results = allDocs;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("SEARCH FOLDER: Error - $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _searchFolderModels(String query) async {
    setState(() {
      _isLoading = true;
      _results.clear();
    });

    final firestore = FirebaseFirestore.instance;
    final queryParts = query.toLowerCase().split(' ').where((e) => e.trim().isNotEmpty).toList();

    try {
      final snapshot = await firestore.collection('folders').get();
      final matchedDocs = snapshot.docs.where((doc) {
        final data = doc.data();
        final brand = data['BRAND']?.toString().toLowerCase() ?? '';
        final model = data['MODELS']?.toString().toLowerCase() ?? '';
        final normalizedMobile = data['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
        final normalizedModel = data['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';

        // Check that all search terms match at least one field
        return queryParts.every((part) =>
        brand.contains(part) ||
            model.contains(part) ||
            normalizedMobile.contains(part) ||
            normalizedModel.contains(part));
      }).toList();

      matchedDocs.sort((a, b) {
        final brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
        final brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';

        if (brandA != brandB) {
          return brandA.compareTo(brandB);
        }

        final modelA = a.data()['MODELS']?.toString().toLowerCase() ?? '';
        final modelB = b.data()['MODELS']?.toString().toLowerCase() ?? '';
        return modelA.compareTo(modelB);
      });

      setState(() {
        _results = matchedDocs;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("SEARCH FOLDER: Error - $e");
      setState(() {
        _isLoading = false;
      });
    }
  }


/*
  Future<void> _searchFolderModels(String query) async {
    setState(() {
      _isLoading = true;
      _results.clear();
    });

    final firestore = FirebaseFirestore.instance;
    final queryLower = query.toLowerCase();

    try {
      final snapshot = await firestore.collection('folders').get();
      final matchedDocs = snapshot.docs.where((doc) {
        final data = doc.data();
        final brand = data['BRAND']?.toString().toLowerCase() ?? '';
        final model = data['MODELS']?.toString().toLowerCase() ?? '';
        final normalizedMobile = data['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
        final normalizedModel = data['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';

        return brand.contains(queryLower) ||
            model.contains(queryLower) ||
            normalizedMobile.contains(queryLower) ||
            normalizedModel.contains(queryLower);
      }).toList();

      matchedDocs.sort((a, b) {
        final brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
        final brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';

        if (brandA != brandB) {
          return brandA.compareTo(brandB);
        }

        final modelA = a.data()['MODELS']?.toString().toLowerCase() ?? '';
        final modelB = b.data()['MODELS']?.toString().toLowerCase() ?? '';
        return modelA.compareTo(modelB);
      });

      setState(() {
        _results = matchedDocs;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("SEARCH FOLDER: Error - $e");
      setState(() {
        _isLoading = false;
      });
    }
  }
*/

  @override
  void initState() {
    super.initState();
    _fetchAllFolderModels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Folder Models'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            IconButton(
            icon: Icon(Icons.add),
            tooltip:  "Add",
            onPressed: () =>  Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddFolderModelPage(),
              ),
            ),
    ),]
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Search by Model/Brand/Phone Model',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => _searchFolderModels(_controller.text.trim()),
                ),
              ),
              onSubmitted: (val) => _searchFolderModels(val.trim()),
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                :Expanded(
              child: _results.isEmpty
                  ? Center(child: Text('No results found.'))
                  : RefreshIndicator(
                onRefresh: () => _searchFolderModels(_controller.text.trim()),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final doc = _results[index];
                    final data = doc.data();
                    final prices = (data['PRICES'] as Map<String, dynamic>?) ?? {};

                    return Card(
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditFolderModelPage(doc: doc),
                            ),
                          );
                        },
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${data['BRAND'] ?? 'Unknown'}     ${data['MODELS'] ?? 'Unknown'}',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text.rich(
                              TextSpan(
                                children: prices.entries.map((e) {
                                  return TextSpan(
                                    children: [
                                      TextSpan(text: '${e.key}: '),
                                      TextSpan(
                                        text: '₹${e.value}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      const TextSpan(text: ' • '),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
