import 'package:flutter/material.dart';

class PharmacyStockScreen extends StatefulWidget {
  const PharmacyStockScreen({super.key});

  @override
  State<PharmacyStockScreen> createState() => _PharmacyStockScreenState();
}

class _PharmacyStockScreenState extends State<PharmacyStockScreen> {
  // Stock list
  final List<Map<String, dynamic>> _stock = [
    {'name': 'Doliprane 1000mg', 'category': 'Analgésique', 'inStock': true, 'quantity': '45 btes'},
    {'name': 'Augmentin 1g', 'category': 'Antibiotique', 'inStock': true, 'quantity': '12 btes'},
    {'name': 'Panadole Extra', 'category': 'Analgésique', 'inStock': false, 'quantity': '0 btes'},
    {'name': 'Clamoxyl 500mg', 'category': 'Antibiotique', 'inStock': true, 'quantity': '22 btes'},
    {'name': 'Inexium 40mg', 'category': 'Estomac', 'inStock': true, 'quantity': '08 btes'},
    {'name': 'Spasfon Lyoc', 'category': 'Antispasmodique', 'inStock': false, 'quantity': '0 btes'},
  ];

  void _showAddDialog() {
    final nameController = TextEditingController();
    final categoryController = TextEditingController();
    final quantityController = TextEditingController();
    bool inStock = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ajouter un article'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nom du médicament')),
                TextField(controller: categoryController, decoration: const InputDecoration(labelText: 'Catégorie')),
                TextField(controller: quantityController, decoration: const InputDecoration(labelText: 'Quantité'), keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('En stock'),
                  value: inStock,
                  onChanged: (val) => setDialogState(() => inStock = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  setState(() {
                    _stock.insert(0, {
                      'name': nameController.text,
                      'category': categoryController.text,
                      'inStock': inStock,
                      'quantity': '${quantityController.text} btes',
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic calculations
    final inStockCount = _stock.where((item) => item['inStock']).length;
    final outOfStockCount = _stock.length - inStockCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Gestion de Stock', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
          IconButton(onPressed: _showAddDialog, icon: const Icon(Icons.add_rounded)),
        ],
      ),
      body: Column(
        children: [
          _buildSummary(inStockCount, outOfStockCount),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Inventaire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${_stock.length} articles', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _stock.length,
              itemBuilder: (context, index) {
                final item = _stock[index];
                return _buildStockItem(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(int inStock, int rupture) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _buildStatCard('En stock', inStock.toString().padLeft(2, '0'), Colors.teal),
          const SizedBox(width: 12),
          _buildStatCard('Rupture', rupture.toString().padLeft(2, '0'), Colors.redAccent),
          const SizedBox(width: 12),
          _buildStatCard('Alerte', '01', Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildStockItem(Map<String, dynamic> item) {
    final bool inStock = item['inStock'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: inStock ? Colors.grey[200]! : Colors.red.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: (inStock ? Colors.blue : Colors.grey).withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.medication_rounded, color: inStock ? Colors.blue : Colors.grey, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'], style: TextStyle(fontWeight: FontWeight.bold, color: inStock ? Colors.black87 : Colors.grey)),
                Text(item['category'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(item['quantity'], style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                inStock ? 'DISPONIBLE' : 'RUPTURE',
                style: TextStyle(
                  color: inStock ? Colors.teal : Colors.redAccent, 
                  fontSize: 10, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
