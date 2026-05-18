import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'form_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ================= DATA LOGIC =================
  Future<void> _loadData() async {
    final data = await DBHelper.instance.getAll();
    setState(() {
      _allProducts = data;
      _filteredProducts = data;
      _isLoading = false;
    });
  }

  void _search(String keyword) {
    setState(() {
      _filteredProducts = _allProducts
          .where((p) => p.name.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    });
  }

  Future<void> _deleteProduct(int id) async {
    await DBHelper.instance.delete(id);
    _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil dihapus"), behavior: SnackBarBehavior.floating),
      );
    }
  }

  // ================= UI HELPERS =================
  bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width > 600;

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Belum ada produk terdaftar",
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ================= ITEM BUILDER =================
  Widget _buildItem(Product p) {
    return Dismissible(
      key: Key(p.id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Konfirmasi"),
            content: const Text("Hapus produk ini dari inventaris?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Hapus", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => _deleteProduct(p.id!),
      child: ProductCard(
        product: p,
        onEdit: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FormScreen(product: p)),
        ).then((_) => _loadData()),
        onDelete: () => _deleteProduct(p.id!),
      ),
    );
  }

  // ================= MAIN BUILD =================
  @override
  Widget build(BuildContext context) {
    final isTablet = _isTablet(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Inventory", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_rounded),
            tooltip: "Analytics",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // SEARCH BAR
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _search,
                    decoration: InputDecoration(
                      hintText: "Cari berdasarkan nama produk...",
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                // LIST / GRID
                Expanded(
                  child: _filteredProducts.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: isTablet
                              ? GridView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisExtent: 110,
                                    crossAxisSpacing: 10,
                                  ),
                                  itemCount: _filteredProducts.length,
                                  itemBuilder: (context, index) => _buildItem(_filteredProducts[index]),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.only(bottom: 100),
                                  itemCount: _filteredProducts.length,
                                  itemBuilder: (context, index) => _buildItem(_filteredProducts[index]),
                                ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormScreen()),
        ).then((_) => _loadData()),
        icon: const Icon(Icons.add_rounded),
        label: const Text("Produk Baru"),
      ),
    );
  }
}