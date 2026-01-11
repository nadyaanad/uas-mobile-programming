import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kantin/db_menu.dart';
import 'package:kantin/pages/detail_menu_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<Map<String, dynamic>> menus = [];

  final namaC = TextEditingController();
  final deskC = TextEditingController();
  final hargaC = TextEditingController();
  String kategori = 'Makanan';
  String? imagePath;

  final ImagePicker picker = ImagePicker();

  String searchQuery = ''; // STATE UNTUK PENCARIAN

  @override
  void initState() {
    super.initState();
    loadMenus();
  }

  @override
  void dispose() {
    namaC.dispose();
    deskC.dispose();
    hargaC.dispose();
    super.dispose();
  }

  Future<void> loadMenus() async {
    final data = await DBMenu.instance.getMenus();
    if (!mounted) return;
    setState(() {
      menus = data;
    });
  }

  Future<void> pickImage() async {
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        imagePath = file.path;
      });
    }
  }

  void showForm({Map<String, dynamic>? menu}) {
    if (menu != null) {
      namaC.text = menu['nama'] ?? '';
      deskC.text = menu['deskripsi'] ?? '';
      hargaC.text = (menu['harga'] ?? 0).toString();
      kategori = menu['kategori'] ?? 'Makanan';
      imagePath = menu['imagePath'];
    } else {
      namaC.clear();
      deskC.clear();
      hargaC.clear();
      kategori = 'Makanan';
      imagePath = null;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(menu == null ? 'Tambah Menu' : 'Edit Menu'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaC, decoration: const InputDecoration(labelText: 'Nama')),
              TextField(controller: deskC, decoration: const InputDecoration(labelText: 'Deskripsi')),
              TextField(controller: hargaC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga')),
              DropdownButtonFormField<String>(
                value: kategori,
                items: const [
                  DropdownMenuItem(value: 'Makanan', child: Text('Makanan')),
                  DropdownMenuItem(value: 'Minuman', child: Text('Minuman')),
                ],
                onChanged: (v) {
                  if (v != null) kategori = v;
                },
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: pickImage,
                child: imagePath != null
                    ? Image.file(File(imagePath!), height: 100, width: 100, fit: BoxFit.cover)
                    : Container(height: 100, width: 100, color: Colors.grey[300], child: const Icon(Icons.camera_alt)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaC.text.isEmpty || hargaC.text.isEmpty) return;

              final data = {
                'nama': namaC.text.trim(),
                'deskripsi': deskC.text.trim(),
                'harga': int.tryParse(hargaC.text) ?? 0,
                'kategori': kategori,
                'imagePath': imagePath,
                'status': 'Diproses',
              };

              if (menu == null) {
                await DBMenu.instance.insertMenu(data);
              } else {
                await DBMenu.instance.updateMenu(menu['id'], data);
              }

              if (!mounted) return;
              Navigator.pop(dialogContext);
              loadMenus();
            },
            child: Text(menu == null ? 'Simpan' : 'Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredMenus = menus.where((m) {
      final nama = (m['nama'] ?? '').toString().toLowerCase();
      return nama.contains(searchQuery);
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          Container(color: Colors.white),

          // Gelombang atas tipis
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: 100,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color.fromRGBO(66, 165, 245, 1), Color.fromRGBO(13, 71, 161, 1)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Gelombang bawah tipis
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipPath(
              clipper: WaveClipperBottom(),
              child: Container(
                height: 80,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color.fromRGBO(66, 165, 245, 1), Color.fromRGBO(13, 71, 161, 1)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Menu Kantin',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // SEARCH FIELD
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari menu...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),

                // LIST MENU
                Expanded(
                  child: filteredMenus.isEmpty
                      ? const Center(child: Text('Belum ada menu'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: filteredMenus.length,
                          itemBuilder: (c, i) {
                            final m = filteredMenus[i];
                            return Card(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => DetailMenuPage(menu: m)),
                                  ).then((_) => loadMenus());
                                },
                                leading: m['imagePath'] != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(File(m['imagePath']), width: 50, height: 50, fit: BoxFit.cover),
                                      )
                                    : const Icon(Icons.fastfood),
                                title: Text(
                                  m['nama'] ?? '',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${m['deskripsi'] ?? ''} • Rp ${m['harga'] ?? 0}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => showForm(menu: m),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        await DBMenu.instance.deleteMenu(m['id']);
                                        loadMenus();
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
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

          // FAB
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: () => showForm(),
              child: const Icon(Icons.add),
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
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy, firstEndPoint.dx, firstEndPoint.dy);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy, secondEndPoint.dx, secondEndPoint.dy);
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
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy, firstEndPoint.dx, firstEndPoint.dy);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy, secondEndPoint.dx, secondEndPoint.dy);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
