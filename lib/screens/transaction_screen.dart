
import 'package:flutter/material.dart';
import '../services/api_service.dart';

// =====================================
// MODEL TRANSAKSI
// =====================================

class BakeryTransaction {
  final String id;
  final String productName;
  final String imageUrl;
  final int quantity;
  final int totalPrice;
  final DateTime date;
  final String status;

  const BakeryTransaction({
    required this.id,
    required this.productName,
    required this.imageUrl,
    required this.quantity,
    required this.totalPrice,
    required this.date,
    this.status = 'Diproses',
  });

  // GAMBAR CADANGAN PRODUK
  static const Map<String, String> productImages = {
    'croissant':
        'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=600',
    'donat cokelat':
        'https://www.simonandsons.id/web/image/product.template/12568/image_1920?unique=3eaa2ca',
    'cupcake':
        'https://frenchvillage.com/cdn/shop/products/Cupcakes---Hero-Angle---Mixed-Box---WEB_2048x.jpg?v=1612194804',
    'cookies':
        'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
  };

  // MENGUBAH JSON MENJADI MODEL TRANSAKSI
  factory BakeryTransaction.fromJson(
    Map<String, dynamic> json,
  ) {
    final name =
        json['productName']?.toString() ?? 'Produk';

    final image =
        json['imageUrl']?.toString().trim() ?? '';

    final rawStatus =
        json['status']?.toString().toLowerCase() ?? '';

    String status;

    switch (rawStatus) {
      case 'diproses':
        status = 'Diproses';
        break;

      case 'selesai':
        status = 'Selesai';
        break;

      case 'dibatalkan':
        status = 'Dibatalkan';
        break;

      default:
        status = 'Tidak diketahui';
    }

    return BakeryTransaction(
      id: 'KR${json['orderId']}',
      productName: name,
      imageUrl: image.isNotEmpty
          ? image
          : (productImages[name.toLowerCase()] ?? ''),
      quantity: int.parse(
        json['quantity'].toString(),
      ),
      totalPrice: int.parse(
        json['totalPrice'].toString(),
      ),
      date: DateTime.parse(
        json['createdAt'].toString(),
      ).toLocal(),
      status: status,
    );
  }
}

// =====================================
// KOMPATIBILITAS KODE PEMBELIAN LAMA
// =====================================

class TransactionStore {
  static final ValueNotifier<List<BakeryTransaction>>
      transactions =
      ValueNotifier<List<BakeryTransaction>>([]);

  static void addTransaction({
    required String productName,
    required String imageUrl,
    required int quantity,
    required int totalPrice,
  }) {
    final now = DateTime.now();

    final transaction = BakeryTransaction(
      id: 'KR${now.microsecondsSinceEpoch}',
      productName: productName,
      imageUrl: imageUrl,
      quantity: quantity,
      totalPrice: totalPrice,
      date: now,
    );

    transactions.value = [
      transaction,
      ...transactions.value,
    ];
  }
}

// =====================================
// HALAMAN TRANSAKSI
// =====================================

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() =>
      _TransactionScreenState();
}

class _TransactionScreenState
    extends State<TransactionScreen> {
  // WARNA KUCING ROTI
  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color pink = Color(0xFFE95F79);
  static const Color softPink = Color(0xFFF8D9D5);
  static const Color softGreen = Color(0xFFD9F3C2);
  static const Color softYellow = Color(0xFFFFE7B0);

  String selectedFilter = 'Semua';

  final List<String> filters = [
    'Semua',
    'Diproses',
    'Selesai',
    'Dibatalkan',
  ];

  // =====================================
  // DATA TRANSAKSI DARI DATABASE
  // =====================================

  List<BakeryTransaction> transactions = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getOrders();

      final results = data.map((item) {
        return BakeryTransaction.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        transactions = results;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        transactions = [];
        errorMessage = error.toString().replaceFirst(
          'Exception: ',
          '',
        );
        isLoading = false;
      });
    }
  }

  // =====================================
  // FORMAT HARGA
  // =====================================

  String formatRupiah(int amount) {
    final text = amount.toString();

    return 'Rp${text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  // =====================================
  // FORMAT TANGGAL
  // =====================================

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;

    final hour = date.hour.toString().padLeft(2, '0');
    final minute =
        date.minute.toString().padLeft(2, '0');

    return '$day $month $year, $hour:$minute';
  }

  // =====================================
  // FILTER TRANSAKSI
  // =====================================

  List<BakeryTransaction> filterTransactions(
    List<BakeryTransaction> data,
  ) {
    if (selectedFilter == 'Semua') {
      return data;
    }

    return data.where((transaction) {
      return transaction.status == selectedFilter;
    }).toList();
  }

  // =====================================
  // HALAMAN UTAMA
  // =====================================

  @override
  Widget build(BuildContext context) {
    final results = filterTransactions(transactions);

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20, 25, 20, 15,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Riwayat Transaksi',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          'Lihat semua pesanan kamu di Kucing Roti.',
                          style: TextStyle(
                            fontSize: 13,
                            color: lightBrown,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: softPink,
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: brown,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            // FILTER STATUS
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(width: 8);
                },
                itemBuilder: (context, index) {
                  final filter = filters[index];
                  final isSelected =
                      selectedFilter == filter;

                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (selected) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                    selectedColor: pink,
                    backgroundColor: softPink,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : brown,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(25),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // DAFTAR PESANAN
            Expanded(
              child: buildTransactionList(results),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // LOADING DAN DAFTAR TRANSAKSI
  // =====================================

  Widget buildTransactionList(
    List<BakeryTransaction> results,
  ) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: pink,
        ),
      );
    }

    if (errorMessage != null) {
      return buildErrorState();
    }

    if (results.isEmpty) {
      return buildEmptyState();
    }

    return RefreshIndicator(
      color: pink,
      onRefresh: loadTransactions,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          20, 0, 20, 25,
        ),
        itemCount: results.length,
        itemBuilder: (context, index) {
          return buildTransactionCard(
            results[index],
          );
        },
      ),
    );
  }

  // =====================================
  // TAMPILAN ERROR
  // =====================================

  Widget buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 65,
              color: pink,
            ),

            const SizedBox(height: 20),

            const Text(
              'Gagal Memuat Transaksi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              errorMessage ??
                  'Gagal mengambil data dari server',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: lightBrown,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loadTransactions,
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // KARTU TRANSAKSI
  // =====================================

  Widget buildTransactionCard(
    BakeryTransaction transaction,
  ) {
    Color statusColor;
    Color statusTextColor;
    IconData statusIcon;

    switch (transaction.status) {
      case 'Selesai':
        statusColor = softGreen;
        statusTextColor = const Color(0xFF397A32);
        statusIcon = Icons.check_circle_outline;
        break;

      case 'Diproses':
        statusColor = softYellow;
        statusTextColor = const Color(0xFFAC6918);
        statusIcon = Icons.access_time;
        break;

      case 'Dibatalkan':
        statusColor = softPink;
        statusTextColor = pink;
        statusIcon = Icons.cancel_outlined;
        break;

      default:
        statusColor = softPink;
        statusTextColor = brown;
        statusIcon = Icons.info_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFF4DDD3),
        ),
        boxShadow: [
          BoxShadow(
            color: brown.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NOMOR DAN STATUS
          Row(
            children: [
              const Icon(
                Icons.receipt_outlined,
                color: brown,
                size: 22,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${transaction.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: brown,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      formatDate(transaction.date),
                      style: const TextStyle(
                        color: lightBrown,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      statusIcon,
                      size: 15,
                      color: statusTextColor,
                    ),

                    const SizedBox(width: 4),

                    Text(
                      transaction.status,
                      style: TextStyle(
                        color: statusTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // INFORMASI PRODUK
          Row(
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(14),
                child: buildProductImage(
                  transaction.imageUrl,
                  size: 75,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: brown,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      '${transaction.quantity} produk',
                      style: const TextStyle(
                        color: lightBrown,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      formatRupiah(transaction.totalPrice),
                      style: const TextStyle(
                        color: pink,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(color: Color(0xFFF4DDD3)),
          const SizedBox(height: 10),

          // STATUS DAN DETAIL
          Row(
            children: [
              Icon(
                statusIcon,
                color: brown,
                size: 19,
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  transaction.status == 'Selesai'
                      ? 'Pembelian selesai'
                      : 'Status: ${transaction.status}',
                  style: const TextStyle(
                    color: lightBrown,
                    fontSize: 11,
                  ),
                ),
              ),

              OutlinedButton(
                onPressed: () {
                  showTransactionDetail(transaction);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: pink,
                  side: const BorderSide(color: pink),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Lihat Detail',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================
  // GAMBAR PRODUK
  // =====================================

  Widget buildProductImage(
    String imageUrl, {
    double size = 75,
  }) {
    if (imageUrl.isEmpty) {
      return buildImageFallback(size);
    }

    return Image.network(
      imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return buildImageFallback(size);
      },
    );
  }

  Widget buildImageFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: softPink,
      child: const Icon(
        Icons.bakery_dining,
        color: brown,
        size: 35,
      ),
    );
  }

  // =====================================
  // TAMPILAN BELUM ADA TRANSAKSI
  // =====================================

  Widget buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: softPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 60,
                color: pink,
              ),
            ),

            const SizedBox(height: 25),

            Text(
              selectedFilter == 'Semua'
                  ? 'Belum Ada Transaksi'
                  : 'Belum Ada Pesanan $selectedFilter',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Pesanan roti kamu akan muncul di sini\n'
              'setelah melakukan pembelian.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: lightBrown,
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.maybePop(context);
              },
              icon: const Icon(
                Icons.shopping_bag_outlined,
              ),
              label: const Text('Mulai Belanja'),
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // DETAIL TRANSAKSI
  // =====================================

  void showTransactionDetail(
    BakeryTransaction transaction,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(
            24, 16, 24, 30,
          ),
          decoration: const BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Detail Transaksi',
                    style: TextStyle(
                      color: brown,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Nomor: ${transaction.id}',
                    style: const TextStyle(
                      color: lightBrown,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    formatDate(transaction.date),
                    style: const TextStyle(
                      color: lightBrown,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(12),
                          child: buildProductImage(
                            transaction.imageUrl,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                transaction.productName,
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                  fontSize: 16,
                                  color: brown,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                'Jumlah: ${transaction.quantity}',
                                style: const TextStyle(
                                  color: lightBrown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembelian',
                        style: TextStyle(
                          color: brown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        formatRupiah(
                          transaction.totalPrice,
                        ),
                        style: const TextStyle(
                          color: pink,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status',
                        style: TextStyle(
                          color: brown,
                        ),
                      ),

                      Text(
                        transaction.status,
                        style: TextStyle(
                          color: transaction.status ==
                                  'Selesai'
                              ? const Color(0xFF397A32)
                              : transaction.status ==
                                      'Diproses'
                                  ? const Color(0xFFAC6918)
                                  : pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
