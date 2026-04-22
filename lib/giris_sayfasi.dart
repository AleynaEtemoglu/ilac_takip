import 'dart:async'; // Otomatik geçiş için eklendi
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'ilaclarim_sayfasi.dart';

/// Giriş / Onboarding ekranı
///
/// Bu sayfa uygulamaya ilk girişte görünen tanıtım ekranı.
/// Burada özellikle 3 kavramı öğreniyoruz:
/// - `PageView`: birden fazla içeriği yatay kaydırarak göstermek
/// - `Timer.periodic`: belli aralıklarla çalışıp otomatik geçiş yaptırmak
/// - `Navigator.pushReplacement`: giriş ekranından ana ekrana geçmek (geri tuşuyla dönmemek için)
class GirisSayfasi extends StatefulWidget {
  const GirisSayfasi({super.key});

  @override
  State<GirisSayfasi> createState() => _GirisSayfasiState();
}

class _GirisSayfasiState extends State<GirisSayfasi> {
  final _controller = PageController();
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Otomatik geçiş zamanlayıcısı:
    // Her 3 saniyede bir sayfa index'ini değiştirip PageController ile animasyon yapıyoruz.
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < 2) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _controller.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    // Ekran kapanırken kaynakları serbest bırakmak önemli:
    // Timer iptal edilmezse arka planda çalışmaya devam edebilir.
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: SafeArea( // Ekran taşmalarını önlemek için
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            children: [
              const Spacer(flex: 2), // Üstten esnek boşluk

              // Başlık Bölümü
              const Text(
                "İlaç\nZamanım",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF448AFF),
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  height: 1.1, // Satır arası daraltıldı
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Sağlığınız bizim için değerli",
                style: TextStyle(color: Colors.blueGrey, fontSize: 16),
              ),

              const Spacer(flex: 1),

              // Senin Lottie Dosyan (Resim yerine kalacak)
              Lottie.asset(
                'assets/animations/pickups.json',
                width: 250,
                height: 250,
                fit: BoxFit.contain,
              ),

              const Spacer(flex: 1),

              // Metin Geçiş Alanı
              SizedBox(
                height: 80,
                child: PageView(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  children: [
                    _buildText("İlaçlarınızı bir daha asla\nunutmayın."),
                    _buildText("Sağlığınızı takip etmek\nşimdi çok daha kolay."),
                    _buildText("Size özel hatırlatıcılarla\nzamanında doz alımı."),
                  ],
                ),
              ),

              // İndikatör
              SmoothPageIndicator(
                controller: _controller,
                count: 3,
                effect: const ExpandingDotsEffect(
                  activeDotColor: Color(0xFF2196F3),
                  dotColor: Color(0xFFBBDEFB),
                  dotHeight: 6,
                  dotWidth: 6,
                  expansionFactor: 4,
                ),
              ),

              const Spacer(flex: 2),

              // Buton (Tam Genişlikte ve Yuvarlak)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // pushReplacement: bu sayfayı stack'ten çıkarır,
                    // böylece kullanıcı geri tuşuyla giriş ekranına dönmez.
                    Navigator.pushReplacement(context,MaterialPageRoute(builder: (context)=>Ilaclarim()),);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF448AFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text("Başlayalım ",
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40), // Alttan sabit boşluk
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildText(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 18,
        color: Colors.blueGrey,
        height: 1.4,
      ),
    );
  }
}