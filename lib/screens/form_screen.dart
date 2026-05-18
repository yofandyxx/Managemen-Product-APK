import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/product.dart';

class FormScreen extends StatefulWidget {
  final Product? product;
  const FormScreen({super.key, this.product});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  String category = 'Makanan';
  File? imageFile;
  final picker = ImagePicker();

  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      nameController.text = widget.product!.name;
      priceController.text = formatter.format(widget.product!.price);
      stockController.text = widget.product!.stock.toString();
      category = widget.product!.category;
      if (widget.product!.imagePath != null) {
        imageFile = File(widget.product!.imagePath!);
      }
    }
    priceController.addListener(_formatRupiah);
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }

  // ================= IMAGE LOGIC =================
  Future<void> _pickImage(ImageSource source) async {
    final picked = await picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Ambil Foto Kamera"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Pilih dari Galeri"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= FORMATTERS =================
  void _formatRupiah() {
    String text = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (text.isEmpty) return;
    final number = int.parse(text);
    final newText = formatter.format(number);

    if (newText != priceController.text) {
      priceController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
  }

  // ================= SAVE LOGIC =================
  void _save() async {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        id: widget.product?.id,
        name: nameController.text,
        price: int.parse(
          priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ),
        stock: int.parse(stockController.text),
        category: category,
        imagePath: imageFile?.path,
      );

      if (widget.product == null) {
        await DBHelper.instance.insert(product);
      } else {
        await DBHelper.instance.update(product);
      }

      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? "Tambah Produk" : "Edit Produk"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildImagePicker(),
              const SizedBox(height: 30),
              _buildTextField(
                controller: nameController,
                label: "Nama Produk",
                icon: Icons.inventory_2_outlined,
                validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: priceController,
                label: "Harga Jual",
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Harga tidak valid" : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: stockController,
                label: "Jumlah Stok",
                icon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Stok tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: _inputDecoration(
                  "Kategori",
                  Icons.category_outlined,
                ),
                items: ['Makanan', 'Minuman', 'Elektronik', 'Lainnya']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.save_rounded),
                  label: const Text(
                    "Simpan Produk",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: _showImagePicker,
        child: Stack(
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.blue.shade100, width: 2),
              ),
              child: imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(23),
                      child: Image.file(imageFile!, fit: BoxFit.cover),
                    )
                  : Icon(
                      Icons.add_a_photo_rounded,
                      size: 40,
                      color: Colors.blue.shade300,
                    ),
            ),
            if (imageFile != null)
              const Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 18,
                  child: Icon(Icons.edit, size: 18, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _inputDecoration(label, icon),
      validator: validator,
    );
  }
}
