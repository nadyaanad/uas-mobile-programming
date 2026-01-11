import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kantin/db_menu.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  List<Map<String, dynamic>> menuList = [];

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    final menus = await DBMenu.instance.getMenus();
    setState(() {
      menuList = menus;
    });
  }

  Future<void> _updateStatus(int id, String newStatus) async {
    final menu = menuList.firstWhere((element) => element['id'] == id);
    await DBMenu.instance.updateMenu(id, {
      'nama': menu['nama'],
      'deskripsi': menu['deskripsi'],
      'harga': menu['harga'],
      'kategori': menu['kategori'],
      'imagePath': menu['imagePath'],
      'status': newStatus,
    });
    _loadMenu();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Diproses':
        return Colors.yellow[700]!;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(color: Colors.white), // background putih

          // Gelombang atas
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF42A5F5), Color(0xFF0D47A1)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Gelombang bawah
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipPath(
              clipper: WaveClipperBottom(),
              child: Container(
                height: 80,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF42A5F5), Color(0xFF0D47A1)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),

          // Konten scrollable
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul Pesanan
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: const Text(
                    'Pesanan',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                ),

                // List menu / pesanan
                Expanded(
                  child: menuList.isEmpty
                      ? const Center(child: Text('Belum ada pesanan'))
                      : ListView.builder(
                          itemCount: menuList.length,
                          itemBuilder: (context, index) {
                            final menu = menuList[index];
                            final status = menu['status'] ?? 'Diproses';

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // IMAGE / ICON
                                    menu['imagePath'] != null
                                        ? Image.file(
                                            File(menu['imagePath']),
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            height: 200,
                                            width: double.infinity,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.fastfood, size: 100),
                                          ),
                                    const SizedBox(height: 16),
                                    // TEXT DETAILS
                                    Text('Nama: ${menu['nama']}', style: const TextStyle(fontSize: 20)),
                                    const SizedBox(height: 8),
                                    Text('Deskripsi: ${menu['deskripsi'] ?? '-'}'),
                                    const SizedBox(height: 8),
                                    Text('Kategori: ${menu['kategori'] ?? '-'}'),
                                    const SizedBox(height: 8),
                                    Text('Harga: Rp ${menu['harga'] ?? 0}'),
                                    const SizedBox(height: 8),
                                    // STATUS
                                    Row(
                                      children: [
                                        const Text('Status: '),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(status).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            status,
                                            style: TextStyle(
                                              color: _getStatusColor(status),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // TOMBOL ICON + TEKS DI BAWAH, KANAN CARD
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () => _updateStatus(menu['id'], 'Diproses'),
                                          icon: const Icon(Icons.timelapse, color: Colors.black),
                                          label: const Text('Diproses', style: TextStyle(color: Colors.black)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.yellow[700],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(
                                          onPressed: () => _updateStatus(menu['id'], 'Selesai'),
                                          icon: const Icon(Icons.check_circle, color: Colors.white),
                                          label: const Text('Selesai'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Gelombang atas
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 20);
    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2, size.height - 20);
    var secondControlPoint = Offset(size.width * 3 / 4, size.height - 60);
    var secondEndPoint = Offset(size.width, size.height - 20);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondEndPoint.dx, secondEndPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Gelombang bawah
class WaveClipperBottom extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, 20);
    var firstControlPoint = Offset(size.width / 4, 0);
    var firstEndPoint = Offset(size.width / 2, 20);
    var secondControlPoint = Offset(size.width * 3 / 4, 60);
    var secondEndPoint = Offset(size.width, 20);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondEndPoint.dx, secondEndPoint.dy);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
