import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool kantinAktif = true;
  String namaKantin = 'Kantin Zanuba';

  // Nomor WA developer kamu
  final String developerWA = '6289516814477';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gelombang biru
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: WaveBackgroundPainter(),
          ),

          // Konten utama
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // NAMA KANTIN
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white.withOpacity(0.9),
                    child: ListTile(
                      leading: const Icon(Icons.store),
                      title: const Text('Nama Kantin'),
                      subtitle: Text(namaKantin),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          final ctrl = TextEditingController(text: namaKantin);
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Ubah Nama Kantin'),
                              content: TextField(controller: ctrl),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Batal')),
                                ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      namaKantin = ctrl.text;
                                    });
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Simpan'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // STATUS KANTIN
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white.withOpacity(0.9),
                    child: SwitchListTile(
                      secondary: const Icon(Icons.power_settings_new),
                      title: const Text('Status Kantin'),
                      subtitle: Text(kantinAktif ? 'Aktif' : 'Nonaktif'),
                      value: kantinAktif,
                      onChanged: (val) {
                        setState(() {
                          kantinAktif = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // TENTANG APP
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white.withOpacity(0.9),
                    child: ListTile(
                      leading: const Icon(Icons.info_outline, color: Colors.blue),
                      title: const Text('Tentang App'),
                      subtitle: const Text(
                        'Versi: 1.0.0\nDeveloper: Nadya\nAplikasi untuk manajemen kantin & pesanan.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // HUBUNGI DEVELOPER (langsung buka WA)
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white.withOpacity(0.9),
                    child: ListTile(
                      leading: const Icon(Icons.message, color: Colors.green),
                      title: const Text('Hubungi Developer'),
                      subtitle: const Text('Klik untuk chat WA langsung'),
                      onTap: () async {
                        final waUrl =
                            'https://wa.me/$developerWA'; // nomor tanpa +
                        if (await canLaunchUrl(Uri.parse(waUrl))) {
                          await launchUrl(Uri.parse(waUrl),
                              mode: LaunchMode.externalApplication);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Tidak bisa membuka WhatsApp')),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // RESET DATA
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Colors.white.withOpacity(0.9),
                    child: ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: const Text('Reset Data'),
                      subtitle: const Text('Hapus semua menu & pesanan'),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Konfirmasi'),
                            content: const Text(
                                'Semua data menu dan pesanan akan dihapus.'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Batal')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                onPressed: () {
                                  print('Data menu & pesanan di-reset!');
                                  Navigator.pop(context);
                                },
                                child: const Text('Reset'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Painter untuk background gelombang biru tua → biru muda
class WaveBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    paint.shader = LinearGradient(
      colors: [Colors.blue.shade900, Colors.blue.shade400],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Gelombang atas
    path.moveTo(0, size.height * 0.2);
    path.quadraticBezierTo(
        size.width * 0.25, size.height * 0.1,
        size.width * 0.5, size.height * 0.2);
    path.quadraticBezierTo(
        size.width * 0.75, size.height * 0.3,
        size.width, size.height * 0.2);
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();
    canvas.drawPath(path, paint);

    // Gelombang bawah
    final path2 = Path();
    path2.moveTo(0, size.height);
    path2.quadraticBezierTo(
        size.width * 0.25, size.height * 0.9,
        size.width * 0.5, size.height);
    path2.quadraticBezierTo(
        size.width * 0.75, size.height * 1.1,
        size.width, size.height);
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
