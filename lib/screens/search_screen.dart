
import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  final List<Map<String, String>> products;

  const SearchScreen({
    super.key,
    required this.products,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF843F16);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get filteredProducts {
    return widget.products.where((product) {
      final name = (product['name'] ?? '').toLowerCase();

      return name.contains(searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredProducts;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        foregroundColor: darkBrown,
        title: const Text(
          'Cari Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // KOLOM PENCARIAN
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: searchController,
              autofocus: true,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari roti favoritmu...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: brown,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                        icon: const Icon(
                          Icons.close,
                          color: brown,
                        ),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // JUMLAH HASIL
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                searchQuery.isEmpty
                    ? 'Semua Produk'
                    : '${results.length} produk ditemukan',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // HASIL PENCARIAN
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 65,
                          color: lightBrown,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Produk tidak ditemukan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: darkBrown,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Coba kata kunci lainnya',
                          style: TextStyle(
                            color: lightBrown,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: results.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final product = results[index];

                      final name = product['name'] ?? 'Produk';
                      final price = product['price'] ?? 'Rp0';
                      final imageUrl = product['image'] ?? '';

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(12),
                                child: imageUrl.isEmpty
                                    ? const Center(
                                        child: Icon(
                                          Icons.bakery_dining,
                                          size: 50,
                                          color: brown,
                                        ),
                                      )
                                    : Image.network(
                                        imageUrl,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stack) {
                                          return const Center(
                                            child: Icon(
                                              Icons.bakery_dining,
                                              size: 50,
                                              color: brown,
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkBrown,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              price,
                              style: const TextStyle(
                                color: brown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
