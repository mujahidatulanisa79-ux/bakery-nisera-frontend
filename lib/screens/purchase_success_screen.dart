
import 'package:flutter/material.dart';

class PurchaseSuccessScreen extends StatelessWidget {
  final String productName;
  final String productImage;
  final int quantity;
  final int totalPrice;

  const PurchaseSuccessScreen({
    super.key,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.totalPrice,
  });

  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF713D24);
  static const Color pink = Color(0xFFE98F86);
  static const Color softPink = Color(0xFFF8D9D5);

  String formatRupiah(int amount) {
    final text = amount.toString();
    return 'Rp${text.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // IKON BERHASIL
              Container(
                width: 115,
                height: 115,
                decoration: const BoxDecoration(
                  color: softPink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 85,
                  color: pink,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Pembelian Berhasil!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Terima kasih sudah berbelanja\n'
                'di Kucing Roti!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Color(0xFF9B7355),
                ),
              ),

              const SizedBox(height: 35),

              // RINGKASAN PEMBELIAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Pembelian',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: productImage.isEmpty
                              ? const SizedBox(
                                  width: 75,
                                  height: 75,
                                  child: Icon(
                                    Icons.bakery_dining,
                                    color: brown,
                                  ),
                                )
                              : Image.network(
                                  productImage,
                                  width: 75,
                                  height: 75,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stack) {
                                    return const SizedBox(
                                      width: 75,
                                      height: 75,
                                      child: Icon(
                                        Icons.bakery_dining,
                                        color: brown,
                                      ),
                                    );
                                  },
                                ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: brown,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Jumlah: $quantity',
                                style: const TextStyle(
                                  color: Color(0xFF9B7355),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Divider(),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembelian',
                          style: TextStyle(
                            fontSize: 15,
                            color: brown,
                          ),
                        ),
                        Text(
                          formatRupiah(totalPrice),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: pink,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // KEMBALI KE HOME
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Beranda',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
