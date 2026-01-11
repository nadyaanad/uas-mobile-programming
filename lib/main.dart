import 'package:flutter/material.dart';
import 'package:kantin/pages/splash_screen_page.dart';
import 'db_helper.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hapus DB lama supaya default user dibuat ulang
  String path = join(await getDatabasesPath(), 'kantin.db');
  await deleteDatabase(path);

  // Pastikan DB dibuat sebelum runApp
  await DBHelper.db;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // SplashScreen tetap
    );
  }
}
