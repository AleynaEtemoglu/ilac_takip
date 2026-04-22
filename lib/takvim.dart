import 'package:flutter/material.dart';

class Takvim extends StatefulWidget {
  const Takvim({super.key});

  @override
  State<Takvim> createState() => _TakvimState();
}

class _TakvimState extends State<Takvim> {


  // Örnek veri listesi


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: const [
          Padding(padding: EdgeInsets.all(16.0)),
        ],
      ),
    );
  }

// Kategoriye göre renk döndüren yardımcı fonksiyon

}