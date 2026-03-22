
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class CanteenStockScreen extends StatefulWidget {
  const CanteenStockScreen({super.key});

  @override
  State<CanteenStockScreen> createState() => _CanteenStockScreenState();
}

class _CanteenStockScreenState extends State<CanteenStockScreen> {
  String filterStatus = 'all';
  String selectedCategory = 'All';
  Map<String, dynamic>? selectedProduct;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _mainScrollController = ScrollController();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  String _tempCategory = 'Food';

  List<Map<String, dynamic>> allProducts = [
    {'name': 'chicken_sandwich', 'stock': 15, 'max': 100, 'price': 45, 'category': 'Food', 'icon': '🍔', 'trend': 'High', 'supplier': 'Fresh Foods Co.'},
    {'name': 'apple_juice', 'stock': 0, 'max': 50, 'price': 15, 'category': 'Drinks', 'icon': '🥤', 'trend': 'Normal', 'supplier': 'Nature Drinks'},
    {'name': 'croissant', 'stock': 4, 'max': 60, 'price': 25, 'category': 'Bakery', 'icon': '🥐', 'trend': 'High', 'supplier': 'Golden Bakery'},
    {'name': 'water', 'stock': 85, 'max': 150, 'price': 10, 'category': 'Drinks', 'icon': '💧', 'trend': 'Low', 'supplier': 'Pure Life'},
    {'name': 'pizza_slice', 'stock': 8, 'max': 40, 'price': 35, 'category': 'Food', 'icon': '🍕', 'trend': 'Normal', 'supplier': 'Fresh Foods Co.'},
    {'name': 'chocolate_cake', 'stock': 12, 'max': 40, 'price': 30, 'category': 'Sweets', 'icon': '🍰', 'trend': 'High', 'supplier': 'Sweet Delights'},
    {'name': 'donut', 'stock': 5, 'max': 30, 'price': 20, 'category': 'Sweets', 'icon': '🍩', 'trend': 'Normal', 'supplier': 'Sweet Delights'},
    {'name': 'muffin', 'stock': 2, 'max': 30, 'price': 25, 'category': 'Bakery', 'icon': '🧁', 'trend': 'High', 'supplier': 'Golden Bakery'},
  ];

  void _showAddItemDialog(bool isAr, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          title: Row(
            children: [
              const Icon(Icons.add_circle_outline, color: Color(0xFF2D62ED), size: 28),
              const SizedBox(width: 15),
              Text(isAr ? "إضافة صنف جديد" : "Add New Item", style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Container(
            width: MediaQuery.of(context).size.width * 0.45,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogField(_nameController, isAr ? "اسم المنتج" : "Product Name", Icons.edit, isDark),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildDialogField(_priceController, isAr ? "السعر" : "Price", Icons.money, isDark, isNumber: true)),
                    const SizedBox(width: 15),
                    Expanded(child: _buildDialogField(_stockController, isAr ? "الكمية" : "Stock", Icons.inventory, isDark, isNumber: true)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildCategoryDropdown(isDark, setDialogState),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? "إلغاء" : "Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D62ED), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  setState(() {
                    allProducts.insert(0, {
                      'name': _nameController.text,
                      'stock': int.tryParse(_stockController.text) ?? 0,
                      'max': 100,
                      'price': double.tryParse(_priceController.text) ?? 0.0,
                      'category': _tempCategory,
                      'icon': _tempCategory == 'Drinks' ? '🥤' : '🍔',
                      'trend': 'Normal',
                      'supplier': 'Local Store'
                    });
                  });
                  _nameController.clear(); _priceController.clear(); _stockController.clear();
                  Navigator.pop(context);
                }
              },
              child: Text(isAr ? "تأكيد الإضافة" : "Confirm"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isDark = themeProvider.isDarkMode;
    final bool isAr = lp.isArabic;

    List<Map<String, dynamic>> displayedProducts = allProducts.where((p) {
      bool matchesStatus = (filterStatus == 'all') || (filterStatus == 'out' && p['stock'] == 0) || (filterStatus == 'low' && p['stock'] > 0 && p['stock'] < 10);
      bool matchesCategory = (selectedCategory == 'All' || p['category'] == selectedCategory);
      bool matchesSearch = lp.get(p['name']).toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesStatus && matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(lp, isDark, isAr),
                  const SizedBox(height: 30),
                  _buildStatCards(lp, isDark),
                  const SizedBox(height: 30),
                  _buildSearchAndFilters(lp, isDark),
                  const SizedBox(height: 25),
                  _buildMainTable(displayedProducts, lp, isDark),
                ],
              ),
            ),
          ),
          _buildRightAIPanel(lp, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(LanguageProvider lp, bool isDark, bool isAr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lp.get('canteen_title'), style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1A233A))),
          const Text("AI-Powered Inventory Management", style: TextStyle(color: Colors.grey, fontSize: 13)),
        ]),
        ElevatedButton.icon(
          onPressed: () => _showAddItemDialog(isAr, isDark),
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(isAr ? "إضافة منتج" : "Add Product", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D62ED), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
      ],
    );
  }

  Widget _buildStatCards(LanguageProvider lp, bool isDark) {
    return Row(
      children: [
        _statCard(lp.isArabic ? "الإجمالي" : "Total", "${allProducts.length}", Icons.grid_view_rounded, Colors.blue, 'all', isDark),
        const SizedBox(width: 20),
        _statCard(lp.isArabic ? "نفد" : "Out", "${allProducts.where((p) => p['stock'] == 0).length}", Icons.block_flipped, Colors.red, 'out', isDark),
        const SizedBox(width: 20),
        _statCard(lp.isArabic ? "منخفض" : "Low", "${allProducts.where((p) => p['stock'] > 0 && p['stock'] < 10).length}", Icons.trending_down, Colors.orange, 'low', isDark),
      ],
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color col, String slug, bool isDark) {
    bool active = filterStatus == slug;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => filterStatus = slug),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: active ? col : (isDark ? Colors.white10 : Colors.grey.shade200), width: 1.5)),
          child: Row(children: [
            Icon(icon, color: col, size: 28),
            const SizedBox(width: 15),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            ])
          ]),
        ),
      ),
    );
  }

  Widget _buildMainTable(List<Map<String, dynamic>> products, LanguageProvider lp, bool isDark) {
    return Container(
      width: double.infinity, // دي هتخلي البوكس يفرش بعرض الشاشة المتاحة
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200)
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: DataTable(
          columnSpacing: 20,
          horizontalMargin: 20,
          showCheckboxColumn: false,
          columns: [
            DataColumn(label: Container(width: 150, child: Text(lp.isArabic ? "المنتج" : "PRODUCT", style: _headStyle(isDark)))),
            DataColumn(label: Container(width: 100, child: Text(lp.isArabic ? "المخزون" : "STOCK", style: _headStyle(isDark)))),
            DataColumn(label: Container(width: 80, child: Text(lp.isArabic ? "السعر" : "PRICE", style: _headStyle(isDark)))),
            DataColumn(label: Text(lp.isArabic ? "إجراء" : "ACTION", style: _headStyle(isDark))),
          ],
          rows: products.map((p) => DataRow(
            selected: selectedProduct == p,
            onSelectChanged: (v) => setState(() => selectedProduct = p),
            cells: [
              DataCell(Row(children: [
                Text(p['icon'], style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Text(lp.get(p['name']), style: const TextStyle(fontWeight: FontWeight.w600))
              ])),
              DataCell(_buildStockIndicator(p['stock'], p['max'], isDark)),
              DataCell(Text("${p['price']} EGP", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D62ED)))),
              DataCell(IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18), onPressed: () => setState(() => allProducts.remove(p)))),
            ],
          )).toList(),
        ),
      ),
    );
  }
  Widget _buildStockIndicator(int stock, int max, bool isDark) {
    double per = stock / max;
    return Container(
      width: 100,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        LinearProgressIndicator(value: per, color: per < 0.2 ? Colors.red : Colors.green, backgroundColor: isDark ? Colors.white10 : Colors.grey.shade100, minHeight: 5, borderRadius: BorderRadius.circular(10)),
        const SizedBox(height: 4),
        Text("$stock/$max", style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ]),
    );
  }

  Widget _buildRightAIPanel(LanguageProvider lp, bool isDark) {
    return Container(
      width: 330,
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.auto_awesome, color: Colors.amber, size: 20), SizedBox(width: 10), Text("AI SMART VIEW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2))]),
          const SizedBox(height: 40),
          if (selectedProduct != null) ...[
            _aiInfoTile("Product", lp.get(selectedProduct!['name'])),
            _aiInfoTile("Supplier", selectedProduct!['supplier']),
            _aiInfoTile("Status", selectedProduct!['stock'] == 0 ? "⚠️ OUT OF STOCK" : "✅ Available"),
            const Spacer(),
            _aiInsightBox(lp),
          ] else
            const Expanded(child: Center(child: Text("Select a product to\nview AI insights", textAlign: TextAlign.center, style: TextStyle(color: Colors.white24)))),
        ],
      ),
    );
  }

  Widget _aiInfoTile(String label, String val) => Padding(
    padding: const EdgeInsets.only(bottom: 25),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)), Text(val, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))]),
  );

  Widget _aiInsightBox(LanguageProvider lp) {
    bool isUrgent = selectedProduct!['stock'] < 5;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: isUrgent ? Colors.red.withOpacity(0.15) : Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15), border: Border.all(color: isUrgent ? Colors.redAccent : Colors.white10)),
      child: Column(children: [
        Icon(isUrgent ? Icons.bolt : Icons.insights, color: isUrgent ? Colors.redAccent : Colors.blueAccent),
        const SizedBox(height: 10),
        Text(isUrgent ? "AI predicts this will be 100% empty by 2 PM. Order now!" : "This item has stable demand for the next 48 hours.", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.4)),
      ]),
    );
  }

  TextStyle _headStyle(bool isDark) => TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? Colors.white38 : Colors.blueGrey);

  Widget _buildDialogField(TextEditingController ctrl, String hint, IconData icon, bool isDark, {bool isNumber = false}) => TextField(
    controller: ctrl, keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
    decoration: InputDecoration(labelText: hint, prefixIcon: Icon(icon, size: 20), filled: true, fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
  );

  Widget _buildCategoryDropdown(bool isDark, StateSetter setDialogState) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300)),
    child: DropdownButtonHideUnderline(child: DropdownButton<String>(
      value: _tempCategory, isExpanded: true, dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      items: ['Food', 'Drinks', 'Sweets', 'Bakery'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setDialogState(() => _tempCategory = v!),
    )),
  );

  Widget _buildSearchAndFilters(LanguageProvider lp, bool isDark) => Row(children: [
    Expanded(child: Container(height: 45, decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(10)), child: TextField(controller: _searchController, onChanged: (v) => setState(() {}), decoration: InputDecoration(hintText: lp.isArabic ? "بحث..." : "Search...", prefixIcon: const Icon(Icons.search), border: InputBorder.none)))),
    const SizedBox(width: 20),
    _chip("All", isDark), _chip("Food", isDark), _chip("Drinks", isDark),
  ]);

  Widget _chip(String l, bool d) {
    bool s = selectedCategory == l;
    return Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(l), selected: s, onSelected: (v) => setState(() => selectedCategory = l), selectedColor: const Color(0xFF2D62ED), labelStyle: TextStyle(color: s ? Colors.white : (d ? Colors.white70 : Colors.black87))));
  }
}