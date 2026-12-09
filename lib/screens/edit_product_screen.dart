import 'package:flutter/material.dart';

import '../services/api_service.dart';

class EditProductScreen extends StatefulWidget {
  final int productId;

  const EditProductScreen({
    super.key,
    required this.productId,
  });

  @override
  State<EditProductScreen> createState() =>
      _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  // =====================================
  // WARNA APLIKASI
  // =====================================

  static const Color cream = Color(0xFFFFF4E8);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color softPink = Color(0xFFF8D9D5);
  static const Color coralPink = Color(0xFFE98F86);

  // =====================================
  // FORM DAN CONTROLLER
  // =====================================

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  List<dynamic> categories = [];
  int? selectedCategoryId;

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  // =====================================
  // INISIALISASI
  // =====================================

  @override
  void initState() {
    super.initState();
    loadProduct();
  }

  // =====================================
  // AMBIL DATA PRODUK DARI API
  // =====================================

  Future<void> loadProduct() async {
    if (!ApiService.isAdmin) {
      setState(() {
        errorMessage = 'Hanya admin yang dapat mengedit produk';
        isLoading = false;
      });
      return;
    }

    try {
      final product = await ApiService.getProductById(
        widget.productId,
      );

      final categoryList = await ApiService.getCategories();

      if (!mounted) return;

      final categoryId = product['categoryId'] as int;

      setState(() {
        nameController.text = product['name'].toString();

        descriptionController.text =
            product['description'].toString();

        priceController.text = product['price'].toString();

        stockController.text = product['stock'].toString();

        categories = categoryList;

        selectedCategoryId = categoryList.any(
          (category) => category['id'] == categoryId,
        )
            ? categoryId
            : null;

        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal mengambil data produk: $error';
        isLoading = false;
      });
    }
  }

  // =====================================
  // SIMPAN PERUBAHAN PRODUK
  // =====================================

  Future<void> saveProduct() async {
    if (isSaving || !ApiService.isAdmin) return;

    if (!formKey.currentState!.validate()) return;

    if (selectedCategoryId == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      await ApiService.updateProduct(
        productId: widget.productId,
        categoryId: selectedCategoryId!,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        price: int.parse(priceController.text.trim()),
        stock: int.parse(stockController.text.trim()),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan perubahan: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // =====================================
  // HAPUS CONTROLLER DARI MEMORI
  // =====================================

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();

    super.dispose();
  }

  // =====================================
  // WIDGET INPUT FORM
  // =====================================

  Widget buildField({
    required String label,
    required TextEditingController controller,
    bool isNumber = false,
    bool allowZero = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber
            ? TextInputType.number
            : TextInputType.text,
        style: const TextStyle(
          color: darkBrown,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: lightBrown,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (text.isEmpty) {
            return '$label wajib diisi';
          }

          if (isNumber) {
            final number = int.tryParse(text);

            if (number == null ||
                (allowZero ? number < 0 : number <= 0)) {
              return '$label tidak valid';
            }
          }

          return null;
        },
      ),
    );
  }

  // =====================================
  // TAMPILAN HALAMAN EDIT PRODUK
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: darkBrown,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Edit Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: coralPink,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: darkBrown,
                      ),
                    ),
                  ),
                )
              : Form(
                  key: formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // =====================================
                      // INFORMASI FORM
                      // =====================================

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: softPink,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'Perbarui informasi produk bakery.',
                          style: TextStyle(
                            color: darkBrown,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // =====================================
                      // NAMA PRODUK
                      // =====================================

                      buildField(
                        label: 'Nama Produk',
                        controller: nameController,
                      ),

                      // =====================================
                      // KATEGORI PRODUK
                      // =====================================

                      DropdownButtonFormField<int>(
                        initialValue: selectedCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Kategori',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: categories.map((category) {
                          return DropdownMenuItem<int>(
                            value: category['id'] as int,
                            child: Text(
                              category['name'].toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: isSaving
                            ? null
                            : (value) {
                                setState(() {
                                  selectedCategoryId = value;
                                });
                              },
                        validator: (value) {
                          if (value == null) {
                            return 'Kategori wajib dipilih';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // =====================================
                      // DESKRIPSI PRODUK
                      // =====================================

                      buildField(
                        label: 'Deskripsi Produk',
                        controller: descriptionController,
                        maxLines: 3,
                      ),

                      // =====================================
                      // HARGA PRODUK
                      // =====================================

                      buildField(
                        label: 'Harga Produk',
                        controller: priceController,
                        isNumber: true,
                      ),

                      // =====================================
                      // STOK PRODUK
                      // =====================================

                      buildField(
                        label: 'Stok Produk',
                        controller: stockController,
                        isNumber: true,
                        allowZero: true,
                      ),

                      const SizedBox(height: 10),

                      // =====================================
                      // TOMBOL SIMPAN
                      // =====================================

                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : saveProduct,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: coralPink,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: isSaving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
