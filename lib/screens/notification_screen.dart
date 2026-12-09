import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // WARNA APLIKASI
  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF843F16);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);
  static const Color softPeach = Color(0xFFFFE0B8);

  // DATA NOTIFIKASI
  List<dynamic> notifications = [];
  final Set<int> updatingIds = {};

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // MENGAMBIL NOTIFIKASI
  Future<void> loadNotifications() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getNotifications();

      if (!mounted) return;

      setState(() {
        notifications = data;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
        isLoading = false;
      });
    }
  }

  // MENANDAI NOTIFIKASI SUDAH DIBACA
  Future<void> markAsRead(int id) async {
    if (updatingIds.contains(id)) return;

    setState(() {
      updatingIds.add(id);
    });

    try {
      await ApiService.markNotificationAsRead(id);

      if (!mounted) return;

      setState(() {
        for (final notification in notifications) {
          if (notification['id'] == id) {
            notification['isRead'] = true;
          }
        }
      });
    } catch (error) {
      if (!mounted) return;
      showError(error);
    } finally {
      if (mounted) {
        setState(() {
          updatingIds.remove(id);
        });
      }
    }
  }

  // KONFIRMASI DAN HAPUS NOTIFIKASI
  Future<void> deleteNotification(int id) async {
    if (updatingIds.contains(id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus Notifikasi?',
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Notifikasi ini akan dihapus secara permanen. '
            'Riwayat transaksi tetap tersimpan.',
            style: TextStyle(
              color: lightBrown,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: lightBrown),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB6463B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    if (updatingIds.contains(id)) return;

    setState(() {
      updatingIds.add(id);
    });

    try {
      await ApiService.deleteNotification(id);

      if (!mounted) return;

      setState(() {
        notifications.removeWhere(
          (notification) => notification['id'] == id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi berhasil dihapus'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showError(error);
    } finally {
      if (mounted) {
        setState(() {
          updatingIds.remove(id);
        });
      }
    }
  }

  // MENAMPILKAN PESAN ERROR
  void showError(Object error) {
    if (!mounted) return;

    final message = error.toString().replaceFirst(
          'Exception: ',
          '',
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // JUMLAH NOTIFIKASI BELUM DIBACA
  int get unreadCount {
    return notifications.where((notification) {
      return notification['isRead'] != true;
    }).length;
  }

  // FORMAT TANGGAL
  String formatDate(dynamic value) {
    final parsed = DateTime.tryParse(
      value?.toString() ?? '',
    );

    if (parsed == null) return '-';

    final date = parsed.toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day} ${months[date.month - 1]} '
        '${date.year}, $hour:$minute';
  }

  // TAMPILAN UTAMA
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
          'Notifikasi',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: darkBrown,
          ),
        ),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadNotifications,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                15,
                20,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notifikasi Kamu',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isLoading
                        ? 'Memuat notifikasi...'
                        : errorMessage != null
                            ? 'Notifikasi belum dapat dimuat'
                            : '$unreadCount notifikasi belum dibaca',
                    style: const TextStyle(
                      color: lightBrown,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // DAFTAR NOTIFIKASI
            Expanded(
              child: buildNotificationList(),
            ),
          ],
        ),
      ),
    );
  }

  // DAFTAR NOTIFIKASI
  Widget buildNotificationList() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: brown,
        ),
      );
    }

    if (errorMessage != null) {
      return buildErrorState();
    }

    if (notifications.isEmpty) {
      return buildEmptyState();
    }

    return RefreshIndicator(
      color: brown,
      onRefresh: loadNotifications,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          20,
          0,
          20,
          25,
        ),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return buildNotificationCard(
            notifications[index],
          );
        },
      ),
    );
  }

  // KARTU NOTIFIKASI
  Widget buildNotificationCard(dynamic notification) {
    final int id = notification['id'] as int;
    final bool isRead = notification['isRead'] == true;

    final String title =
        notification['title']?.toString() ?? 'Notifikasi';

    final String message =
        notification['message']?.toString() ?? '';

    final bool isUpdating = updatingIds.contains(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isRead
            ? Colors.white
            : const Color(0xFFFFEBD5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRead
              ? const Color(0xFFF1DED0)
              : softPeach,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (!isRead && !isUpdating) {
              markAsRead(id);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IKON NOTIFIKASI
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: softPeach,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: brown,
                    size: 27,
                  ),
                ),

                const SizedBox(width: 13),

                // ISI NOTIFIKASI
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: darkBrown,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        message,
                        style: const TextStyle(
                          color: lightBrown,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        formatDate(
                          notification['createdAt'],
                        ),
                        style: const TextStyle(
                          color: lightBrown,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isRead
                            ? 'Sudah dibaca'
                            : 'Ketuk untuk menandai dibaca',
                        style: TextStyle(
                          color: isRead
                              ? Colors.green
                              : brown,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // STATUS DAN TOMBOL HAPUS
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isUpdating)
                      const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: brown,
                        ),
                      )
                    else if (!isRead)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: brown,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                        size: 19,
                      ),

                    const SizedBox(height: 12),

                    IconButton(
                      onPressed: isUpdating
                          ? null
                          : () => deleteNotification(id),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFB6463B),
                        size: 22,
                      ),
                      tooltip: 'Hapus notifikasi',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TAMPILAN NOTIFIKASI KOSONG
  Widget buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: softPeach,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 65,
                color: brown,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Belum Ada Notifikasi',
              style: TextStyle(
                fontSize: 22,
                color: darkBrown,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Informasi pembelian dan pesanan kamu '
              'akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: lightBrown,
                fontSize: 14,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: loadNotifications,
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 65,
              color: brown,
            ),

            const SizedBox(height: 20),

            const Text(
              'Gagal Memuat Notifikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                color: darkBrown,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: lightBrown,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loadNotifications,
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
}
