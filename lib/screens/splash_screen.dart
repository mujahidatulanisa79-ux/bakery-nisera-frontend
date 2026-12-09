
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color background = Color(0xFFFFF7EE);
  static const Color brown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFFD9AA7D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Stack(
                  children: [
                    // Dekorasi bagian atas
                    Positioned(
                      top: -80,
                      left: -85,
                      child: Container(
                        width: 220,
                        height: 180,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF2D8BC),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),

                    const Positioned(
                      top: 30,
                      right: 28,
                      child: Icon(
                        Icons.bakery_dining_outlined,
                        color: lightBrown,
                        size: 45,
                      ),
                    ),

                    // Konten utama
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 35,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 70,
                        ),
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: 35),

                            Column(
                              children: [
                                // Logo
                                Container(
                                  width: 170,
                                  height: 170,
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: brown.withValues(
                                          alpha: 0.10,
                                        ),
                                        blurRadius: 25,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/kucing_roti.jpg',
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.bakery_dining,
                                          size: 80,
                                          color: brown,
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // Nama toko
                                const Text(
                                  'bakery Roti',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    color: brown,
                                    letterSpacing: -1.2,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                // Subjudul
                                const Text(
                                  'FRESH & TASTY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 3,
                                    color: Color(0xFFB17A50),
                                  ),
                                ),

                                const SizedBox(height: 30),

                                Container(
                                  width: 45,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: lightBrown,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // Slogan
                                const Text(
                                  'Roti Lezat,\nHidup Lebih Manis',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    height: 1.35,
                                    color: brown,
                                  ),
                                ),

                                const SizedBox(height: 14),

                                const Text(
                                  'Nikmati kehangatan dan kelezatan\n'
                                  'di setiap gigitan.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.6,
                                    color: Color(0xFF947664),
                                  ),
                                ),
                              ],
                            ),

                            // Bagian bawah
                            Column(
                              children: [
                                const Icon(
                                  Icons.bakery_dining,
                                  size: 65,
                                  color: Color(0xFFD19B69),
                                ),

                                const SizedBox(height: 25),

                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen(),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: brown,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Mulai Sekarang',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                const Text(
                                  'Dibuat dengan cinta, disajikan hangat.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFB49A86),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
