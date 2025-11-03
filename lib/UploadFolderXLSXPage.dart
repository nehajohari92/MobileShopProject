import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart' as xls;

class UploadFolderXLSXPage extends StatefulWidget {
  @override
  State<UploadFolderXLSXPage> createState() => _UploadFolderXLSXPageState();
}

class _UploadFolderXLSXPageState extends State<UploadFolderXLSXPage> {
  bool _isLoading = false;
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload Folder XLSX'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.upload_file),
              label: Text('Upload XLSX File'),
              onPressed: _uploadFoldersExcelToFirebase,
            ),
            const SizedBox(height: 20),
            if (_isLoading) CircularProgressIndicator(),
            if (_status.isNotEmpty) Text(_status),
          ],
        ),
      ),
    );
  }

  String normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  Future<void> _uploadFoldersExcelToFirebase() async {
    setState(() {
      _isLoading = true;
      _status = 'Reading folders file...';
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (result != null) {
        debugPrint("FOLDER UPLOAD ::: File selected: ${result.files.single.name}");

        Uint8List? fileBytes = result.files.single.bytes;

        if (fileBytes == null && result.files.single.path != null) {
          debugPrint("FOLDER UPLOAD ::: Reading from file path: ${result.files.single.path}");
          final file = File(result.files.single.path!);
          fileBytes = await file.readAsBytes();
        }

        if (fileBytes != null) {
          debugPrint("FOLDER UPLOAD ::: File bytes loaded: ${fileBytes.length} bytes");
          var excel = xls.Excel.decodeBytes(fileBytes);

          var sheet = excel.tables[excel.tables.keys.first];
          if (sheet == null) {
            setState(() {
              _status = 'Invalid Excel sheet.';
              _isLoading = false;
            });
            return;
          }

          List<String> headers = sheet.rows.first.map((cell) => cell?.value.toString().trim() ?? '').toList();
          debugPrint("FOLDER UPLOAD ::: Headers: $headers");

          final firestore = FirebaseFirestore.instance;

          final brandIndex = headers.indexOf('BRAND');
          final modelIndex = headers.indexOf('Models');

          final companyIndices = <String, int>{};
          for (int i = 0; i < headers.length; i++) {
            if (i != brandIndex && i != modelIndex && headers[i].isNotEmpty) {
              companyIndices[headers[i]] = i;
            }
          }

          for (var row in sheet.rows.skip(1)) {
            final brand = brandIndex >= 0 && brandIndex < row.length ? row[brandIndex]?.value.toString().trim() ?? '' : '';
            final model = modelIndex >= 0 && modelIndex < row.length ? row[modelIndex]?.value.toString().trim() ?? '' : '';

            if (brand.isEmpty || model.isEmpty) {
              debugPrint("FOLDER UPLOAD ::: Skipped empty row");
              continue;
            }

            final prices = <String, String>{};
            companyIndices.forEach((company, index) {
              final value = index < row.length ? row[index]?.value.toString().trim() ?? '' : '';
              prices[company] = value;
            });

            final docData = {
              'BRAND': brand,
              'MODELS': model,
              'PRICES': prices,
              'NORMALIZED_MODELS': normalize(model),
            };

            final docId = model.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_') + brand;
            final docRef = firestore.collection('folders').doc(docId);
            final docSnapshot = await docRef.get();

            if (!docSnapshot.exists) {
              await docRef.set(docData);
              debugPrint("FOLDER UPLOAD ::: Uploaded: $docId -> $docData");
            } else {
              debugPrint("FOLDER UPLOAD ::: Skipped (already exists): $docId");
            }
          }

          setState(() {
            _status = 'Folder XLSX uploaded successfully.';
          });
        } else {
          debugPrint("FOLDER UPLOAD ::: Unable to read file bytes.");
          setState(() {
            _status = 'Unable to read file bytes.';
          });
        }
      } else {
        debugPrint("FOLDER UPLOAD ::: No file selected.");
        setState(() {
          _status = 'No file selected.';
        });
      }
    } catch (e) {
      debugPrint("FOLDER UPLOAD ::: Error: $e");
      setState(() {
        _status = 'Upload failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
