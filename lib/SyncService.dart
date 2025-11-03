import 'package:sudha_shree_products/Database/database_helper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SyncManager {
  final dbHelper = DatabaseHelper.instance;
  final supabase = Supabase.instance.client;

  // 🔹 Manual sync trigger
  Future<void> syncNow() async {
    final allData = await dbHelper.getAllLocalData();

    for (var customer in allData['customers']) {
      await supabase.from('customers').upsert(customer);
    }
    for (var battery in allData['batteries']) {
      await supabase.from('batteries').upsert(battery);
    }
    for (var folder in allData['folders']) {
      await supabase.from('folders').upsert(folder);
    }
  }

  // (you can still keep startListening() if you also want background sync)
}
