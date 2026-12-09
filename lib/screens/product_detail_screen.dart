import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'edit_product_screen.dart';
import 'transaction_screen.dart';

// =====================================
// HALAMAN DETAIL PRODUK
// =====================================

class ProductDetailScreen extends StatefulWidget {
  final int? productId;
  final String name;
  final String price;
  final String imageUrl;
  final String description;

  const ProductDetailScreen({
    super.key,
    this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.description =
        'Dibuat dengan bahan pilihan dan dipanggang dengan '
        'sepenuh hati. Nikmati kelezatan dan kehangatan '
        'dari Kucing Roti.',
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {
  // =====================================
  // WARNA APLIKASI
  // =====================================

  static const Color cream = Color(0xFFFFF4E8);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color softPink = Color(0xFFF8D9D5);
  static const Color coralPink = Color(0xFFE98F86);

  // =====================================
  // STATE
  // =====================================

  int quantity = 1;
  bool isPurchasing = false;

  // =====================================
  // JUMLAH PRODUK
  // =====================================

  void increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  // =====================================
  // PERHITUNGAN HARGA
  // =====================================

  int get productPrice {
    final numbers = widget.price.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    return int.tryParse(numbers) ?? 0;
  }

  int get totalPrice => productPrice * quantity;

  String formatRupiah(int amount) {
    final text = amount.toString();

    return 'Rp${text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  // =====================================
  // PROSES PEMBELIAN
  // =====================================

  Future<void> buyNow() async {
    if (isPurchasing) return;

    if (widget.productId == null ||
        widget.productId! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID produk tidak ditemukan'),
        ),
      );
      return;
    }

    if (ApiService.token == null ||
        ApiService.token!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() {
      isPurchasing = true;
    });

    final success = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _PurchaseLoadingSheet(
          productId: widget.productId!,
          productName: widget.name,
          productImage: widget.imageUrl,
          quantity: quantity,
        );
      },
    );

    if (!mounted) return;

    setState(() {
      isPurchasing = false;
    });

    if (success == true) {
      Navigator.pop(context);
    }
  }

  // =====================================
  // EDIT PRODUK KHUSUS ADMIN
  // =====================================

  Future<void> openEditProduct() async {
    if (!ApiService.isAdmin ||
        widget.productId == null) {
      return;
    }

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProductScreen(
          productId: widget.productId!,
        ),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil diperbarui'),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  // =====================================
  // TAMPILAN DETAIL PRODUK
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        foregroundColor: darkBrown,
        centerTitle: true,
        title: const Text(
          'Detail Produk',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // =====================================
                    // FOTO PRODUK
                    // =====================================

                    Container(
                      width: double.infinity,
                      height: 280,
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius:
                            BorderRadius.circular(28),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: widget.imageUrl.isEmpty
                          ? buildImageFallback()
                          : Image.network(
                              widget.imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) {
                                return buildImageFallback();
                              },
                            ),
                    ),

                    const SizedBox(height: 24),

                    // =====================================
                    // LABEL PRODUK
                    // =====================================

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Freshly Baked',
                        style: TextStyle(
                          color: darkBrown,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // =====================================
                    // NAMA PRODUK
                    // =====================================

                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // =====================================
                    // HARGA PRODUK
                    // =====================================

                    Text(
                      widget.price,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: coralPink,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // =====================================
                    // DESKRIPSI PRODUK
                    // =====================================

                    const Text(
                      'Deskripsi Produk',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      widget.description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: lightBrown,
                      ),
                    ),

                    // =====================================
                    // TOMBOL EDIT KHUSUS ADMIN
                    // =====================================

                    if (ApiService.isAdmin &&
                        widget.productId != null) ...[
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: openEditProduct,
                          icon: const Icon(
                            Icons.edit_outlined,
                          ),
                          label: const Text(
                            'Edit Produk',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: darkBrown,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // =====================================
                    // JUMLAH PESANAN
                    // =====================================

                    const Text(
                      'Jumlah Pesanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // TOMBOL TAMBAH DAN KURANG
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: quantity > 1 &&
                                    !isPurchasing
                                ? decreaseQuantity
                                : null,
                            icon: const Icon(Icons.remove),
                            color: darkBrown,
                          ),

                          Padding(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            child: Text(
                              '$quantity',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkBrown,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: isPurchasing
                                ? null
                                : increaseQuantity,
                            icon: const Icon(Icons.add),
                            color: darkBrown,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // =====================================
                    // INFORMASI TOKO
                    // =====================================

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius:
                            BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.favorite,
                            color: coralPink,
                            size: 24,
                          ),

                          SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              'Dibuat dengan cinta oleh Kucing Roti',
                              style: TextStyle(
                                color: darkBrown,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),

            // =====================================
            // TOTAL HARGA DAN TOMBOL BELI
            // =====================================

            Container(
              padding: const EdgeInsets.fromLTRB(
                20,
                15,
                20,
                20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Harga',
                          style: TextStyle(
                            color: lightBrown,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          formatRupiah(totalPrice),
                          style: const TextStyle(
                            color: darkBrown,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed:
                            isPurchasing ? null : buyNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: coralPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Beli Sekarang',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // GAMBAR PENGGANTI
  // =====================================

  Widget buildImageFallback() {
    return Container(
      color: softPink,
      child: const Center(
        child: Icon(
          Icons.bakery_dining,
          size: 100,
          color: darkBrown,
        ),
      ),
    );
  }
}

// =====================================
// BOTTOM SHEET PEMBELIAN
// =====================================

class _PurchaseLoadingSheet extends StatefulWidget {
  final int productId;
  final String productName;
  final String productImage;
  final int quantity;

  const _PurchaseLoadingSheet({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.quantity,
  });

  @override
  State<_PurchaseLoadingSheet> createState() =>
      _PurchaseLoadingSheetState();
}

class _PurchaseLoadingSheetState
    extends State<_PurchaseLoadingSheet> {
  // =====================================
  // WARNA BOTTOM SHEET
  // =====================================

  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color softPink = Color(0xFFF8D9D5);
  static const Color coralPink = Color(0xFFE98F86);

  // =====================================
  // STATE PEMBELIAN
  // =====================================

  bool isLoading = true;
  String? errorMessage;
  int finalTotalPrice = 0;

  @override
  void initState() {
    super.initState();
    processPurchase();
  }

  // =====================================
  // PROSES PEMBELIAN KE BACKEND
  // =====================================

  Future<void> processPurchase() async {
    try {
      final result = await ApiService.createOrder(
        widget.productId,
        widget.quantity,
      );

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          errorMessage =
              result['message']?.toString() ??
                  'Pembelian gagal';

          isLoading = false;
        });
        return;
      }

      final data = result['data'];

      final total = int.tryParse(
        data['totalPrice'].toString(),
      );

      if (total == null) {
        setState(() {
          errorMessage =
              'Pesanan diproses, tetapi rincian harga '
              'tidak dapat dibaca. Periksa pesanan sebelum membeli ulang.';

          isLoading = false;
        });
        return;
      }

      // SIMPAN RIWAYAT SEMENTARA
      TransactionStore.addTransaction(
        productName: widget.productName,
        imageUrl: widget.productImage,
        quantity: widget.quantity,
        totalPrice: total,
      );

      // TAMPILKAN PEMBELIAN BERHASIL
      setState(() {
        finalTotalPrice = total;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Status pembelian belum dapat dipastikan. '
            'Periksa pesanan sebelum membeli ulang.';

        isLoading = false;
      });
    }
  }

  // =====================================
  // FORMAT RUPIAH
  // =====================================

  String formatRupiah(int amount) {
    final text = amount.toString();

    return 'Rp${text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  // =====================================
  // KEMBALI KE HOME
  // =====================================

  void backToHome() {
    Navigator.pop(context, true);
  }

  // =====================================
  // TAMPILAN BOTTOM SHEET
  // =====================================

  @override
  Widget build(BuildContext context) {
    final screenHeight =
        MediaQuery.sizeOf(context).height;

    return PopScope(
      canPop: false,
      child: Container(
        width: double.infinity,
        height: screenHeight * 0.58,
        padding: const EdgeInsets.fromLTRB(
          24,
          12,
          24,
          25,
        ),
        decoration: const BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(32),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // GARIS KECIL DI ATAS
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5BFB1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              Expanded(
                child: AnimatedSwitcher(
                  duration:
                      const Duration(milliseconds: 350),
                  child: isLoading
                      ? buildLoadingContent()
                      : errorMessage != null
                          ? buildErrorContent()
                          : buildSuccessContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // TAMPILAN LOADING
  // =====================================

  Widget buildLoadingContent() {
    return Column(
      key: const ValueKey('loading'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 125,
          height: 125,
          padding: const EdgeInsets.all(23),
          decoration: const BoxDecoration(
            color: softPink,
            shape: BoxShape.circle,
          ),
          child: const CircularProgressIndicator(
            color: coralPink,
            strokeWidth: 6,
          ),
        ),

        const SizedBox(height: 30),

        const Text(
          'Memproses Pembelian...',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: brown,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Mohon tunggu sebentar,\n'
          'kami sedang memproses pesanan kamu.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: lightBrown,
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // =====================================
  // TAMPILAN PEMBELIAN GAGAL
  // =====================================

  Widget buildErrorContent() {
    return SingleChildScrollView(
      key: const ValueKey('error'),
      child: Column(
        children: [
          const SizedBox(height: 35),

          Container(
            width: 85,
            height: 85,
            decoration: const BoxDecoration(
              color: softPink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              color: coralPink,
              size: 55,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Pembelian Belum Berhasil Dikonfirmasi',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            errorMessage ?? 'Pembelian gagal',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: lightBrown,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: coralPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Kembali',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // TAMPILAN PEMBELIAN BERHASIL
  // =====================================

  Widget buildSuccessContent() {
    return SingleChildScrollView(
      key: const ValueKey('success'),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // =====================================
          // IKON BERHASIL
          // =====================================

          Container(
            width: 85,
            height: 85,
            decoration: const BoxDecoration(
              color: Color(0xFFDFF2DF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF57A568),
              size: 55,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Pembelian Berhasil!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: brown,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Terima kasih sudah berbelanja\n'
            'di Kucing Roti!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: lightBrown,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          // =====================================
          // RINGKASAN PEMBELIAN
          // =====================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(12),
                      child: widget.productImage.isEmpty
                          ? buildSmallImageFallback()
                          : Image.network(
                              widget.productImage,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stack) {
                                return buildSmallImageFallback();
                              },
                            ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: brown,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            'Jumlah: ${widget.quantity}',
                            style: const TextStyle(
                              color: lightBrown,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                const Divider(),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pembelian',
                      style: TextStyle(
                        color: brown,
                        fontSize: 14,
                      ),
                    ),

                    Text(
                      formatRupiah(finalTotalPrice),
                      style: const TextStyle(
                        color: coralPink,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // =====================================
          // TOMBOL KEMBALI KE HOME
          // =====================================

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: backToHome,
              style: ElevatedButton.styleFrom(
                backgroundColor: coralPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Kembali ke Beranda',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // GAMBAR PENGGANTI KECIL
  // =====================================

  Widget buildSmallImageFallback() {
    return Container(
      width: 60,
      height: 60,
      color: softPink,
      child: const Icon(
        Icons.bakery_dining,
        color: brown,
        size: 30,
      ),
    );
  }
}
