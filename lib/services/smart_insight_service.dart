import 'package:intl/intl.dart';
import '../models/product.dart';

class SmartInsightService {
  static final _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String generateInsight(List<Product> products) {
    if (products.isEmpty) return "Belum ada data untuk dianalisis.";

    final lowStockCount = products.where((p) => p.stock < 5).length;
    int totalValue = 0;
    Product? topValueProduct;

    for (var p in products) {
      final int currentValue = p.price * p.stock;
      totalValue += currentValue;

      if (topValueProduct == null || 
          currentValue > (topValueProduct.price * topValueProduct.stock)) {
        topValueProduct = p;
      }
    }

    return """
📊 SMART INSIGHT
────────────────────
⚠️ Stok Menipis      : $lowStockCount item
💰 Nilai Inventori   : ${_formatter.format(totalValue)}
🏆 Aset Tertinggi    : ${topValueProduct?.name ?? "-"}
────────────────────
💡 Tips: Fokus pada stok ${topValueProduct?.name} karena memiliki nilai aset terbesar.
""";
  }

  static List<String> restock(List<Product> products) {
    List<String> suggestions = [];

    for (var p in products) {
      // Logika Laju Penggunaan (Asumsi)
      // Stok < 5: Kritis (perlu banyak)
      // Stok < 20: Menengah
      final int dailyUsage = p.stock < 5 ? 3 : (p.stock < 20 ? 2 : 1);
      final int daysRemaining = (p.stock / dailyUsage).ceil();

      // Jika stok diprediksi habis dalam 3 hari atau kurang
      if (daysRemaining <= 3) {
        // Target stok untuk 7 hari ke depan
        final int targetStok = dailyUsage * 7;
        final int needToBuy = targetStok - p.stock;

        if (needToBuy > 0) {
          suggestions.add("🔴 ${p.name}: Tambah $needToBuy (Sisa ~$daysRemaining hari)");
        }
      }
    }

    return suggestions.isEmpty 
        ? ["✅ Stok saat ini masih mencukupi untuk 3 hari ke depan."] 
        : suggestions;
  }
}