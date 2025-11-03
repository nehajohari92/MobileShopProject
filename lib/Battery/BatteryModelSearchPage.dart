import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'EditBatteryModelPage.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class BatteryModelSearchPage extends StatefulWidget {
  @override
  _BatteryModelSearchPageState createState() => _BatteryModelSearchPageState();
}

class _BatteryModelSearchPageState extends State<BatteryModelSearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _results = [];
  bool _isLoading = false;

  // Method to fetch all battery models from Firestore and sort by brand
  Future<void> _fetchAllBatteryModels() async {
    setState(() {
      _isLoading = true;
      _results.clear();
    });




    debugPrint("SEARCH BATTERY: Fetching all battery models...");

    final firestore = FirebaseFirestore.instance;

    try {
      final snapshot = await firestore.collection('battery_models').get();

      debugPrint("SEARCH BATTERY: Fetched ${snapshot.docs.length} total documents.");

      final allDocs = snapshot.docs;


      //
      // allDocs.sort((a, b) {
      //   String brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
      //   String brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';
      //   int brandCompare = brandA.compareTo(brandB);
      //   if (brandCompare != 0) return brandCompare;
      //
      //   String modelA = a.data()['MODELS']?.toString().toLowerCase() ?? '';
      //   String modelB = b.data()['MODELS']?.toString().toLowerCase() ?? '';
      //   int modelCompare = modelA.compareTo(modelB);
      //   if (modelCompare != 0) return modelCompare;
      //
      //   String normalizedMobileA = a.data()['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
      //   String normalizedMobileB = b.data()['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
      //   int normalizedMobileCompare = normalizedMobileA.compareTo(normalizedMobileB);
      //   if (normalizedMobileCompare != 0) return normalizedMobileCompare;
      //
      //   String normalizedModelA = a.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
      //   String normalizedModelB = b.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
      //   return normalizedModelA.compareTo(normalizedModelB);
      // });
      //

      allDocs.sort((a, b) {
        String brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
        String brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';
        int brandCompare = brandA.compareTo(brandB);
        if (brandCompare != 0) return brandCompare;

        String normalizedModelA = a.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
        String normalizedModelB = b.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
        return normalizedModelA.compareTo(normalizedModelB);
      });

      setState(() {
        _results = allDocs;
        _isLoading = false;
      });

      debugPrint("SEARCH BATTERY: Total records fetched and sorted: ${allDocs.length}");
    } catch (e) {
      debugPrint("SEARCH BATTERY: Error occurred - $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Method to search battery models by query
  Future<void> _searchBatteryModels(String query) async {
    setState(() {
      _isLoading = true;
      _results.clear();
    });

    debugPrint("SEARCH BATTERY: Starting search for '$query'...");

    final firestore = FirebaseFirestore.instance;
    final queryLower = query.toLowerCase();

    try {
      final snapshot = await firestore.collection('battery_models').get();

      debugPrint("SEARCH BATTERY: Fetched ${snapshot.docs.length} total documents.");

      final matchedDocs = snapshot.docs.where((doc) {
        final data = doc.data();
        final model = data['BRAND']?.toString().toLowerCase() ?? '';
        final brand = data['MODELS']?.toString().toLowerCase() ?? '';
        final mobileModel = data['MOBILE PHONE MODELS']?.toString().toLowerCase() ?? '';
        final normalizedMobileModel = data['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
        final normalizedModels = data['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';

        final isMatch = model.contains(queryLower) || mobileModel.contains(queryLower) || brand.contains(queryLower) || normalizedModels.contains(queryLower) || normalizedMobileModel.contains(queryLower);

        return isMatch;
      }).toList();

      // Sort the matched documents by the 'BRAND' field

      // matchedDocs.sort((a, b) {
      //   String brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
      //   String brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';
      //   int brandCompare = brandA.compareTo(brandB);
      //   if (brandCompare != 0) return brandCompare;
      //
      //   String modelA = a.data()['MODELS']?.toString().toLowerCase() ?? '';
      //   String modelB = b.data()['MODELS']?.toString().toLowerCase() ?? '';
      //   int modelCompare = modelA.compareTo(modelB);
      //   if (modelCompare != 0) return modelCompare;
      //
      //   String normalizedMobileA = a.data()['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
      //   String normalizedMobileB = b.data()['NORMALIZED_MOBILE_PHONE_MODELS']?.toString().toLowerCase() ?? '';
      //   int normalizedMobileCompare = normalizedMobileA.compareTo(normalizedMobileB);
      //   if (normalizedMobileCompare != 0) return normalizedMobileCompare;
      //
      //   String normalizedModelA = a.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
      //   String normalizedModelB = b.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
      //   return normalizedModelA.compareTo(normalizedModelB);
      // });

      matchedDocs.sort((a, b) {
        String brandA = a.data()['BRAND']?.toString().toLowerCase() ?? '';
        String brandB = b.data()['BRAND']?.toString().toLowerCase() ?? '';
        int brandCompare = brandA.compareTo(brandB);
        if (brandCompare != 0) return brandCompare;

        String normalizedModelA = a.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
        String normalizedModelB = b.data()['NORMALIZED_MODELS']?.toString().toLowerCase() ?? '';
        return normalizedModelA.compareTo(normalizedModelB);
      });


      setState(() {
        _results = matchedDocs; // docs, not just data
        _isLoading = false;
      });

      debugPrint("SEARCH BATTERY: Total matches found and sorted: ${matchedDocs.length}");
    } catch (e) {
      debugPrint("SEARCH BATTERY: Error occurred - $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Fetch all battery models when the page loads
    _fetchAllBatteryModels();
  }

  Future<void> generateBatteryPdf(List<Map<String, dynamic>> batteryData) async {
    final pdf = pw.Document();

    const headers = ['BRAND', 'MODELS', 'MOBILE PHONE MODELS', 'MAH', 'PRICE'];

    final data = batteryData.map((item) {
      return [
        item['BRAND'] ?? '',
        item['MODELS'] ?? '',
        item['MOBILE PHONE MODELS'] ?? '',
        item['MAH'] ?? '',
        item['PRICES'] ?? '',
      ];
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'Battery Model List',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: headers,
            data: data,
            border: pw.TableBorder.all(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'battery_data.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Battery Models'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Search by Model/Brand/Mobile Phone Model',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => _searchBatteryModels(_controller.text.trim()),
                ),
              ),
              onSubmitted: (val) => _searchBatteryModels(val.trim()),
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : Expanded(
              child: _results.isEmpty
                  ? Text('No results found.')
                  : ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final doc = _results[index];
                  final item = doc.data();

                  return Card(
                    child: ListTile(
                      onTap: (){
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditBatteryModelPage(doc: doc),
                          ),
                        );
                      },
                      title: RichText(
                        text: TextSpan(
                          style: DefaultTextStyle.of(context).style,
                          children: [
                            TextSpan(
                              text: '${item['BRAND'] ?? 'Unknown'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: '      '),
                            TextSpan(
                              text: '${item['MODELS'] ?? 'Unknown'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      subtitle: RichText(
                        text: TextSpan(
                          style: DefaultTextStyle.of(context).style,
                          children: [
                            const TextSpan(text: 'Phone: '),
                            TextSpan(
                              text: '${item['MOBILE PHONE MODELS'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: ' • MAH: '),
                            TextSpan(
                              text: '${item['MAH'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: ' • Price: ₹'),
                            TextSpan(
                              text: '${item['PRICES'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      /// ✅ Floating Action Button Here
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // Example action: trigger PDF generation or add new entry
      //     final batteryList = _results.map((doc) => doc.data() as Map<String, dynamic>).toList();
      //     generateBatteryPdf(batteryList); // <-- Replace with your action
      //   },
      //   child: const Icon(Icons.download),
      //   backgroundColor: Theme.of(context).colorScheme.primary,
      //   tooltip: 'Download PDF',
      // ),



/*
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final shouldUpdate = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: Text("Confirm Price Update"),
              content: Text("Are you sure you want to reduce ₹100 from all listed battery prices?"),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Yes")),
              ],
            ),
          );

          if (shouldUpdate == true) {
            await updateBatteryPricesByMinus100();
          }
        },
        child: const Icon(Icons.price_change),
        backgroundColor: Theme.of(context).colorScheme.primary,
        tooltip: 'Reduce Prices by ₹100',
      ),
*/

    );
  }



  Future<void> exportBatteryModelsToJson() async {
    try {
      final batteryList = _results.map((doc) => doc.data()).toList();

      // Handle Firestore Timestamps
      String jsonStr = jsonEncode(batteryList, toEncodable: (value) {
        if (value is Timestamp) {
          return value.toDate().toIso8601String(); // Or just value.toString()
        }
        return value.toString(); // fallback
      });

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/battery_backup.json';
      final file = File(filePath);

      await file.writeAsString(jsonStr);

      debugPrint("✅ Backup saved at: $filePath");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Backup saved to file: battery_backup.json")),
      );
    } catch (e) {
      debugPrint("❌ Failed to export JSON: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save backup: $e")),
      );
    }
  }


  Future<void> updateBatteryPricesByMinus100() async {
    final firestore = FirebaseFirestore.instance;

    for (final doc in _results) {
      final data = doc.data();
      final currentPrice = data['PRICES'];

      if (currentPrice != null) {
        try {
          final price = int.tryParse(currentPrice.toString());
          if (price != null && price > 100) {
            final updatedPrice = price - 100;

            // Optional: Keep a backup field
            await firestore.collection('battery_models').doc(doc.id).update({
              'PRICES': updatedPrice,
              'OLD_PRICE': price, // Backup field
            });

            debugPrint("✅ Updated ${doc.id}: ₹$price → ₹$updatedPrice");
          } else {
            debugPrint("⚠️ Skipped ${doc.id}: price is invalid or too low");
          }
        } catch (e) {
          debugPrint("❌ Error updating ${doc.id}: $e");
        }
      }
    }

    await _fetchAllBatteryModels();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Prices updated. Backup stored in 'ORIGINAL_PRICE'")),
    );
  }

}
