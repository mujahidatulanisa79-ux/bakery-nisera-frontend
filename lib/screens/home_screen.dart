import 'dart:async';
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'notification_screen.dart';
import 'product_detail_screen.dart';
import 'transaction_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // WARNA APLIKASI
  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF843F16);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color softPeach = Color(0xFFFFE0B8);

  // NAVIGASI DAN PENCARIAN
  int selectedIndex = 0;
  final TextEditingController searchController =
      TextEditingController();
  String searchQuery = '';

  // DATA BACKEND
  List<Map<String, String>> products = [];
  List<Map<String, String>> categories = [];
  bool isLoading = true;
  String? loadError;

  // NOTIFIKASI
  int unreadCount = 0;
  Timer? notificationTimer;
  bool isFetchingNotifications = false;

  // GAMBAR CADANGAN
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

  static const Map<String, String> categoryImages = {
    'roti':
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300',
    'cake':
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=300',
    'donat':
        'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=300',
    'cookies':
        'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=300',
  };

  @override
  void initState() {
    super.initState();
    loadData();
    loadUnreadCount();
    startNotificationTimer();
  }

  @override
  void dispose() {
    notificationTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // PINDAH HALAMAN
  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });

    if (index == 0) {
      loadUnreadCount();
    }
  }

  // PENCARIAN
  void searchProduct(String value) {
    setState(() {
      searchQuery = value.trim().toLowerCase();
    });
  }

  void clearSearch() {
    searchController.clear();
    searchProduct('');
  }

  // FORMAT HARGA
  String formatPrice(dynamic value) {
    final price = int.tryParse(value.toString()) ?? 0;

    final formatted = price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  // URL GAMBAR DARI API ATAU GAMBAR CADANGAN
  String getImage(
    dynamic value,
    String name,
    Map<String, String> images,
  ) {
    final url = value?.toString().trim() ?? '';

    if (url.isNotEmpty) {
      return url;
    }

    return images[name.toLowerCase()] ?? '';
  }

  // MENGAMBIL PRODUK DAN KATEGORI DARI BACKEND
  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
      ]);

      final newProducts =
          results[0].map<Map<String, String>>((item) {
        final name = item['name']?.toString() ?? '';

        return {
          'id': item['id'].toString(),
          'name': name,
          'price': formatPrice(item['price']),
          'image': getImage(
            item['imageUrl'],
            name,
            productImages,
          ),
        };
      }).toList();

      newProducts.sort(
        (a, b) =>
            (int.tryParse(a['id'] ?? '') ?? 0).compareTo(
          int.tryParse(b['id'] ?? '') ?? 0,
        ),
      );

      final newCategories =
          results[1].map<Map<String, String>>((item) {
        final name = item['name']?.toString() ?? '';

        return {
          'name': name,
          'image': getImage(
            item['imageUrl'],
            name,
            categoryImages,
          ),
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        products = newProducts;
        categories = newCategories;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loadError = 'Gagal mengambil data dari server';
        isLoading = false;
      });
    }
  }

  // FILTER PRODUK
  List<Map<String, String>> get filteredProducts {
    if (searchQuery.isEmpty) {
      return products;
    }

    return products.where((product) {
      final name = (product['name'] ?? '').toLowerCase();
      return name.contains(searchQuery);
    }).toList();
  }

  // MENGAMBIL JUMLAH NOTIFIKASI BELUM DIBACA
  Future<void> loadUnreadCount() async {
    final currentToken = ApiService.token;

    if (!mounted ||
        currentToken == null ||
        currentToken.isEmpty ||
        isFetchingNotifications) {
      return;
    }

    isFetchingNotifications = true;

    try {
      final count = await ApiService.getUnreadCount()
          .timeout(const Duration(seconds: 10));

      if (!mounted || ApiService.token != currentToken) {
        return;
      }

      if (unreadCount != count) {
        setState(() {
          unreadCount = count;
        });
      }
    } catch (error) {
      debugPrint(
        'Gagal mengambil jumlah notifikasi: $error',
      );
    } finally {
      isFetchingNotifications = false;
    }
  }

  // REFRESH NOTIFIKASI SETIAP 5 DETIK
  void startNotificationTimer() {
    notificationTimer?.cancel();

    notificationTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => loadUnreadCount(),
    );
  }

  // BUKA NOTIFIKASI
  Future<void> openNotifications() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationScreen(),
      ),
    );

    if (!mounted) return;
    await loadUnreadCount();
  }

  // BUKA DETAIL PRODUK
  Future<void> openProductDetail(
    Map<String, String> product,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          productId: int.tryParse(product['id'] ?? ''),
          name: product['name'] ?? 'Produk',
          price: product['price'] ?? 'Rp0',
          imageUrl: product['image'] ?? '',
        ),
      ),
    );

    if (!mounted) return;

    await loadUnreadCount();
  }

  // BERHENTI MEMERIKSA NOTIFIKASI KETIKA LOGOUT
  void stopNotificationTimer() {
    notificationTimer?.cancel();
    notificationTimer = null;
  }

  // HALAMAN UTAMA DAN NAVIGASI
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      buildHomePage(),
      buildProductPage(),
      const TransactionScreen(),
      ProfileScreen(
        onOpenOrders: () => changePage(2),
        onLogout: stopNotificationTimer,
      ),
    ];

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: pages[selectedIndex],
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }

  // NAVIGASI BAWAH
  Widget buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: changePage,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: brown,
      unselectedItemColor: Colors.grey,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: 'Produk',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Transaksi',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    );
  }

  // HALAMAN HOME
  Widget buildHomePage() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTopHeader(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategori',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(
                      color: brown,
                    ),
                  )
                else
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final category = categories[index];

                        return buildCategory(
                          category['name'] ?? '',
                          category['image'] ?? '',
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        searchQuery.isEmpty
                            ? 'Menu Favorit'
                            : 'Hasil Pencarian',
                        style: const TextStyle(
                          color: darkBrown,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => changePage(1),
                      child: const Text(
                        'Lihat Semua',
                        style: TextStyle(color: brown),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                buildProductGrid(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HEADER HOME
  Widget buildTopHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1517433670267-08bbd4be890f?w=1200',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: brown);
              },
            ),
          ),
          Positioned.fill(
            child: Container(
              color: brown.withValues(alpha: 0.78),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              20,
              20,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/kucing_roti.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Icon(
                              Icons.bakery_dining,
                              color: brown,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BAKERY NISÉRA ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Fresh Bakery Every Day!',
                            style: TextStyle(
                              color: softPeach,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    buildNotificationButton(),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Pilih Roti dan Kue favoritmu! ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Mau makan roti enak hari ini?',
                  style: TextStyle(
                    color: softPeach,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: searchController,
                  onChanged: searchProduct,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    color: darkBrown,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari roti favoritmu...',
                    hintStyle: const TextStyle(
                      color: lightBrown,
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: brown,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: clearSearch,
                            icon: const Icon(
                              Icons.close,
                              color: brown,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 17,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TOMBOL NOTIFIKASI DAN BADGE
  Widget buildNotificationButton() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: openNotifications,
            tooltip: 'Notifikasi',
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.white,
              size: 24,
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              top: -4,
              right: -4,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    unreadCount > 99
                        ? '99+'
                        : unreadCount.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // HALAMAN PRODUK
  Widget buildProductPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Menu Produk',
            style: TextStyle(
              color: darkBrown,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih roti dan kue favoritmu!',
            style: TextStyle(
              color: lightBrown,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          buildProductGrid(),
        ],
      ),
    );
  }

  // GAMBAR KATEGORI
  Widget buildCategory(
    String name,
    String imageUrl,
  ) {
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: softPeach,
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.isEmpty
                ? const Icon(
                    Icons.bakery_dining,
                    color: brown,
                    size: 32,
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (
                      context,
                      error,
                      stackTrace,
                    ) {
                      return const Icon(
                        Icons.bakery_dining,
                        color: brown,
                        size: 32,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: darkBrown,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // GRID PRODUK
  Widget buildProductGrid() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 45),
        child: Center(
          child: CircularProgressIndicator(
            color: brown,
          ),
        ),
      );
    }

    if (loadError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 45),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                color: brown,
                size: 50,
              ),
              const SizedBox(height: 12),
              Text(
                loadError!,
                style: const TextStyle(
                  color: darkBrown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: loadData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final visibleProducts = filteredProducts;

    if (visibleProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 45),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                color: lightBrown,
                size: 60,
              ),
              SizedBox(height: 12),
              Text(
                'Produk tidak ditemukan',
                style: TextStyle(
                  color: darkBrown,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Coba cari nama roti lainnya',
                style: TextStyle(
                  color: lightBrown,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        const spacing = 15.0;
        final cardWidth =
            (availableWidth - spacing) / 2;
        final cardHeight = cardWidth * 1.52;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleProducts.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 18,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) {
            return buildProductCard(
              visibleProducts[index],
              cardWidth,
            );
          },
        );
      },
    );
  }

  // KARTU PRODUK
  Widget buildProductCard(
    Map<String, String> product,
    double cardWidth,
  ) {
    final name = product['name'] ?? 'Produk';
    final price = product['price'] ?? 'Rp0';
    final imageUrl = product['image'] ?? '';
    final isCompact = cardWidth < 165;

    return Container(
      padding: EdgeInsets.all(
        isCompact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: brown.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: imageUrl.isEmpty
                  ? buildImageFallback()
                  : Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return buildImageFallback();
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: darkBrown,
              fontSize: isCompact ? 15 : 17,
              fontWeight: FontWeight.w600,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: brown,
                    fontSize: isCompact ? 12 : 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: () =>
                      openProductDetail(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 10 : 14,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'Tambah',
                    style: TextStyle(
                      fontSize: isCompact ? 11 : 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // GAMBAR PENGGANTI SAAT GAMBAR TIDAK TERSEDIA
  Widget buildImageFallback() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: softPeach,
      child: const Center(
        child: Icon(
          Icons.bakery_dining,
          color: brown,
          size: 55,
        ),
      ),
    );
  }
}
