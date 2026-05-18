import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasimanajemenproduct/main.dart';

void main() {
  testWidgets('menampilkan menu utama Smart Inventory', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Smart Inventory'), findsOneWidget);
    expect(find.text('Tambah Produk'), findsOneWidget);
    expect(find.text('Daftar Produk'), findsOneWidget);
    expect(find.text('Laporan Stok'), findsOneWidget);
    expect(find.textContaining('counter'), findsNothing);
  });
}
