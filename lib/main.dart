import 'package:flutter/material.dart';
import 'package:sudha_shree_products/Database/database_helper.dart';
import 'package:sudha_shree_products/SyncService.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'customer_creation_page.dart';
import 'Battery/BatteryPage.dart';
import 'FolderPage.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rzhebuyfoxldtssasxfp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ6aGVidXlmb3hsZHRzc2FzeGZwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU0MTg0NTgsImV4cCI6MjA3MDk5NDQ1OH0.RsA5eeqHf-fVcChS4USopXtR_nY59BVSEcxEH5eL_Yc',
  );

  //SyncManager().startListening();

  // Initialize SQLite database
  await DatabaseHelper.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Excel Upload Demo (SQLite)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LandingScreen(),
    );
  }
}

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Future<void> _syncData(BuildContext context) async {
    // Show loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      await SyncManager().syncNow();

      Navigator.pop(context); // close loader
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Data synced successfully")),
      );
    } catch (e) {
      Navigator.pop(context); // close loader
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Sync failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Welcome"),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () => _syncData(context), // 👈 sync with loader
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTabButton(context, "Customer", Icons.person, Colors.blue, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomerCreationPage()),
              );
            }),
            const SizedBox(height: 20),
            _buildTabButton(context, "Product", Icons.shopping_bag, Colors.green, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyHomePage(title: "Sudha Shree Products")),
              );
            }),
            const SizedBox(height: 20),
            _buildTabButton(context, "Bills", Icons.receipt, Colors.orange, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlaceholderScreen(title: "Bills")),
              );
            }),
          ],
        ),
      ),
    );
  }
}


  Widget _buildTabButton(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title screen coming soon')),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          bottom: const TabBar(
            indicatorColor: Colors.deepPurple,
            tabs: [
              Tab(icon: Icon(Icons.list), text: "View Products"),
              Tab(icon: Icon(Icons.add), text: "Add Product"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ProductListTab(),
            ProductCreateTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------- View Products Tab ----------------
class ProductListTab extends StatelessWidget {
  const ProductListTab({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ['BATTERY', 'FOLDER', 'OCA GLASS', 'RINGER BOX'];
    final loopColors = [
      const Color.fromRGBO(255, 234, 238, 0.8),
      const Color.fromRGBO(234, 255, 246, 0.8),
      const Color.fromRGBO(234, 240, 255, 0.8),
      const Color.fromRGBO(255, 249, 234, 0.8),
    ];
    final borderColors = [
      const Color.fromRGBO(200, 100, 120, 1.0),
      const Color.fromRGBO(100, 180, 150, 1.0),
      const Color.fromRGBO(100, 120, 200, 1.0),
      const Color.fromRGBO(200, 170, 100, 1.0),
    ];

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final color = loopColors[index % loopColors.length];
        final brColor = borderColors[index % borderColors.length];

        return GestureDetector(
          onTap: () {
            if (category == "BATTERY") {
              Navigator.push(context, MaterialPageRoute(builder: (context) => BatteryPage()));
            } else if (category == "FOLDER") {
              Navigator.push(context, MaterialPageRoute(builder: (context) => FolderPage()));
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: brColor),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                category,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------- Add Product Tab ----------------
class ProductCreateTab extends StatelessWidget {
  const ProductCreateTab({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: "Product Name",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: priceController,
            decoration: const InputDecoration(
              labelText: "Price",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              // Add SQLite insert logic here later
            },
            icon: const Icon(Icons.save),
            label: const Text("Save Product"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
