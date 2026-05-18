class Product {
  final int? id;
  final String name;
  final int price;
  final int stock;
  final String category;
  final String? imagePath;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    this.imagePath,
  });

  // Mengubah Map ke objek Product (biasanya digunakan saat ambil data dari SQLite)
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      price: map['price'] as int,
      stock: map['stock'] as int,
      category: map['category'] as String,
      imagePath: map['imagePath'] as String?,
    );
  }

  // Mengubah objek Product ke Map (biasanya digunakan saat simpan data ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'category': category,
      'imagePath': imagePath,
    };
  }

  // Opsional: Fungsi copyWith untuk memudahkan update data
  Product copyWith({
    int? id,
    String? name,
    int? price,
    int? stock,
    String? category,
    String? imagePath,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}