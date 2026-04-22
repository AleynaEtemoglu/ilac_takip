import 'package:flutter/material.dart';
import 'giris_sayfasi.dart';


/// Uygulamanın giriş noktası.
///
/// Flutter'da `main()` çalışır ve `runApp(...)` ile widget ağacı başlatılır.
void main() {
  runApp(const MyApp());
}

/// Uygulamanın kök widget'ı.
///
/// Neden ayrı `MyApp` sınıfı var?
/// - Testlerde (`widget_test.dart`) uygulamayı kolayca başlatmak için
/// - MaterialApp ayarlarını tek yerde toplamak için
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.blue.shade50,
        body: GirisSayfasi(),
      ),
    );
  }
}
