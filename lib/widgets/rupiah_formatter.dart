import 'package:intl/intl.dart';

class RupiahFormatter {
  // Simpan formatter di variabel statis agar lebih hemat memori
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Mengonversi angka int ke format Rupiah (Contoh: Rp 150.000)
  static String format(num number) {
    return _formatter.format(number);
  }

  /// Mengonversi string input (dari TextField) kembali ke angka murni
  /// Sangat berguna untuk keperluan perhitungan atau simpan ke DB
  static int parse(String formattedString) {
    return int.parse(formattedString.replaceAll(RegExp(r'[^0-9]'), ''));
  }
}