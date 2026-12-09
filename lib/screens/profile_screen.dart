
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'login_screen.dart';
import 'transaction_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onOpenOrders,
    required this.onLogout,
  });

  final VoidCallback onOpenOrders;
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // WARNA APLIKASI
  static const Color cream = Color(0xFFFFF4E8);
  static const Color brown = Color(0xFF843F16);
  static const Color darkBrown = Color(0xFF713D24);
  static const Color lightBrown = Color(0xFF9B7355);

  // DATA PENGGUNA DARI LOGIN API
  String get username =>
      ApiService.user?['username']?.toString() ??
      'Pengguna Bakery';

  String get email =>
      ApiService.user?['email']?.toString() ?? '-';

  String get userId =>
      ApiService.user?['id']?.toString() ?? '-';

  String get role =>
      ApiService.user?['role']?.toString() ?? '-';

  // LOGOUT
  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Keluar dari Akun?',
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun Bakery?',
            style: TextStyle(color: lightBrown),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: brown),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    widget.onLogout();

    ApiService.logout();
    TransactionStore.transactions.value = [];

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // INFORMASI PROFIL
  void showProfileInformation() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(24),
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: lightBrown,
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Informasi Profil',
                    style: TextStyle(
                      color: darkBrown,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildInformationItem(
                    Icons.badge_outlined,
                    'ID Pengguna',
                    userId,
                  ),
                  buildInformationItem(
                    Icons.person_outline,
                    'Username',
                    username,
                  ),
                  buildInformationItem(
                    Icons.email_outlined,
                    'Email',
                    email,
                  ),
                  buildInformationItem(
                    Icons.verified_user_outlined,
                    'Role',
                    role,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(sheetContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brown,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text('Tutup'),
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

  // KARTU INFORMASI AKUN
  Widget buildInformationItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: brown),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: lightBrown,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: darkBrown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HALAMAN PROFIL
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 25),

          // FOTO PROFIL
          Container(
            width: 120,
            height: 120,
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/kucing_roti.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.person,
                    size: 60,
                    color: brown,
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // IDENTITAS PENGGUNA
          Text(
            username,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: darkBrown,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(color: lightBrown),
          ),

          const SizedBox(height: 30),

          // MENU PROFIL
          buildProfileMenu(
            icon: Icons.person_outline,
            title: 'Informasi Profil',
            onTap: showProfileInformation,
          ),
          buildProfileMenu(
            icon: Icons.history,
            title: 'Riwayat Pesanan',
            onTap: widget.onOpenOrders,
          ),
          buildProfileMenu(
            icon: Icons.help_outline,
            title: 'Bantuan',
          ),
          buildProfileMenu(
            icon: Icons.info_outline,
            title: 'Tentang Aplikasi',
          ),

          const SizedBox(height: 15),

          // TOMBOL LOGOUT
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ITEM MENU PROFIL
  Widget buildProfileMenu({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: brown),
        title: Text(
          title,
          style: const TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: brown,
          size: 16,
        ),
        onTap: onTap ??
            () {
              showMessage('$title belum tersedia');
            },
      ),
    );
  }

  // PESAN APLIKASI
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
