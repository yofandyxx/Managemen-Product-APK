import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/db_helper.dart';
import '../models/product.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  List<Product> products = [];
  int totalStock = 0;
  int totalValue = 0;
  bool isLoading = true;

  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DBHelper.instance.getAll();
    int stock = 0;
    int value = 0;
    for (var p in data) {
      stock += p.stock;
      value += p.price * p.stock;
    }
    setState(() {
      products = data;
      totalStock = stock;
      totalValue = value;
      isLoading = false;
    });
  }

  // ================= EXPORT PDF DENGAN TABEL =================
  Future<void> _exportPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "LAPORAN INVENTORI PINTAR",
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                "Tanggal: ${DateFormat('dd MMMM yyyy').format(DateTime.now())}",
              ),
              pw.Text("Total Produk: ${products.length}"),
            ],
          ),
          pw.Divider(),
          pw.SizedBox(height: 20),

          // Tabel Produk
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headers: ['Nama Produk', 'Kategori', 'Stok', 'Harga', 'Subtotal'],
            data: products
                .map(
                  (p) => [
                    p.name,
                    p.category,
                    p.stock.toString(),
                    formatter.format(p.price),
                    formatter.format(p.price * p.stock),
                  ],
                )
                .toList(),
          ),

          pw.SizedBox(height: 20),
          pw.Container(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  "Total Keseluruhan Stok: $totalStock",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  "Total Nilai Aset: ${formatter.format(totalValue)}",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text("Preview Laporan")),
          body: PdfPreview(build: (format) => pdf.save()),
        ),
      ),
    );
  }

  // ================= PIE CHART LOGIC =================
  Widget _buildPieChart() {
    if (products.isEmpty) return const Center(child: Text("Tidak ada data"));

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: List.generate(products.length, (i) {
          final p = products[i];
          final double percentage = totalValue > 0
              ? (p.price * p.stock) / totalValue * 100
              : 0;

          return PieChartSectionData(
            color: _getColor(i),
            value: p.price * p.stock.toDouble(),
            title: '${percentage.toStringAsFixed(1)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }),
      ),
    );
  }

  Color _getColor(int index) {
    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.red,
      Colors.purple,
      Colors.teal,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Laporan Inventori"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummarySection(),
                    const SizedBox(height: 20),
                    _buildExportButton(),
                    const SizedBox(height: 30),
                    const Text(
                      "Analisis Distribusi Aset",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AspectRatio(aspectRatio: 1.3, child: _buildPieChart()),
                    const SizedBox(height: 20),
                    _buildLegendList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummarySection() {
    return Row(
      children: [
        _summaryItem(
          "Produk",
          products.length.toString(),
          Icons.inventory_2,
          Colors.blue,
        ),
        _summaryItem(
          "Stok",
          totalStock.toString(),
          Icons.layers,
          Colors.orange,
        ),
        _summaryItem(
          "Aset",
          formatter.format(totalValue),
          Icons.account_balance_wallet,
          Colors.green,
        ),
      ],
    );
  }

  Widget _summaryItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.1)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: _exportPDF,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text(
          "GENERATE PDF REPORT",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLegendList() {
    return Column(
      children: products.asMap().entries.map((entry) {
        int idx = entry.key;
        Product p = entry.value;
        return ListTile(
          leading: CircleAvatar(backgroundColor: _getColor(idx), radius: 6),
          title: Text(p.name, style: const TextStyle(fontSize: 14)),
          subtitle: Text("Stok: ${p.stock}"),
          trailing: Text(
            formatter.format(p.price * p.stock),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      }).toList(),
    );
  }
}
