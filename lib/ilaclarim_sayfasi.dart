import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'ayarlar.dart';
import 'ilac_kayit.dart';
import 'istatistikler.dart';
import 'models/ilac.dart';
import 'storage/ilac_storage.dart';
import 'takvim.dart';

/// Uygulamanın ana sayfası (bottom navigation ile 4 sekme)
///
/// Bu dosyada 2 farklı widget var:
/// - `Ilaclarim`: Alt menüyü ve sayfa geçişlerini yönetir
/// - `AnaIlacListesi`: Dashboard içeriğini (ilaç listesi + kartlar) yönetir
///
/// Öğrenilecek ana kavramlar:
/// - `StatefulWidget`: kullanıcı etkileşimine göre UI değişir
/// - `setState`: state değişince ekranı yeniden çizdirir
/// - Kalıcı kayıt: `IlacStorage` (SharedPreferences + JSON)
/// - Sayfalar arası veri: `Navigator.push` ile form açıp `Ilac` sonucunu geri almak
class Ilaclarim extends StatefulWidget {
  const Ilaclarim({super.key});

  @override
  State<Ilaclarim> createState() => _Ilaclarim(); // İsimlendirme standardına uyum sağlandı
}

class _Ilaclarim extends State<Ilaclarim>{

  @override
  void initState() {
    super.initState();
    // ÖNEMLİ: Türkçe tarih verilerini burada başlatıyoruz
    initializeDateFormatting('tr_TR', null);

    // Bottom navigation'daki 4 sekmenin içeriği.
    pagecontent = [     //sayfalar
      const AnaIlacListesi(),
      const Istatistikler(),
      const Ayarlar(),
      const Takvim()


    ];
  }

  //buttommenü için
  int activepage = 0;// Hangi sayfanın aktif olduğunu tutan değişken
  List<Widget>? pagecontent;// Gösterilecek sayfaların listesi

  void _onItemTapped(int index) {
    setState(() {
      activepage = index; // Tıklanan indeksi aktif sayfa yap
    });
  }



  @override
  Widget build(BuildContext context) {
    // Tarih formatını değişkene alıyoruz
    String formattedDate = DateFormat('d MMMM EEEE', 'tr_TR').format(DateTime.now());

    return Scaffold(
      appBar:AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              // Sayfa indeksine göre başlığı değiştiriyoruz
              activepage == 0 ? "İlaçlarım" :
              activepage == 1 ? "İstatistikler" :
              activepage == 2 ? "Ayarlar" : "Takvim",
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold
              ),
            ),
            // Tarihi sadece 'İlaçlarım' sayfasındayken (index 0) gösteriyoruz
            if (activepage == 0)
              Text(
                "Bugün, $formattedDate",
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.green),
            onPressed: () {
              // Profil sayfasına gitmek için burayı kullanabilirsin
            },
          ),
        ],
      ),
      body:  pagecontent?[activepage],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // 4 öğe olduğu için fixed kullanmak daha iyidir
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'İlaçlar'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_chart),
            label: 'İstatistikler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.date_range),
            label: 'Takvim',
          ),
        ],
        currentIndex: activepage,
        selectedItemColor: Colors.green,
        onTap: _onItemTapped,
      ),
    );
  }
}

class AnaIlacListesi extends StatefulWidget {
  const AnaIlacListesi({super.key});

  @override
  State<AnaIlacListesi> createState() => _AnaIlacListesiState();
}

class _AnaIlacListesiState extends State<AnaIlacListesi> {
  /// Dashboard'ın tuttuğu ilaç listesi.
  ///
  /// Neden burada tutuluyor?
  /// - Bu ekranda listeye ekleme/silme/işaretleme yapıyoruz
  /// - Bu işlemler UI'ı anında değiştirdiği için state içinde tutmak gerekiyor
  List<Ilac> _ilaclar = [];

  @override
  void initState() {
    super.initState();
    // Uygulama açılır açılmaz kalıcı kayıttan ilaçları çekiyoruz.
    _load();
  }

  Future<void> _load() async {
    // Storage'dan (SharedPreferences) veriyi oku
    final loaded = await IlacStorage.loadAll();
    if (!mounted) return;

    setState(() {
      // Eğer kayıt yoksa, tasarımın boş kalmaması için örnek data gösteriyoruz.
      _ilaclar = loaded.isNotEmpty
          ? loaded
          : [
              Ilac(id: '1', isim: 'Parol Plus', saat: '08:00', miktar: '1', birim: 'Tablet', not: 'Tok Karnına', alindi: true),
              Ilac(id: '2', isim: 'B12 Vitamini', saat: '13:30', miktar: '5', birim: 'ml', not: 'Öğle Yemeği', alindi: false),
              Ilac(id: '3', isim: 'Augmentin', saat: '20:00', miktar: '1', birim: 'Tablet', not: 'Akşam', alindi: false),
            ];
    });
  }

  Future<void> _save() => IlacStorage.saveAll(_ilaclar);

  void _ilacAlindiToggla(Ilac ilac) {
    // "Aldım" durumunu değiştir -> UI güncelle -> kalıcı kaydet
    setState(() {
      final index = _ilaclar.indexWhere((i) => i.id == ilac.id);
      if (index != -1) _ilaclar[index] = ilac.copyWith(alindi: !ilac.alindi);
    });
    _save();
  }

  Future<void> _ilacSil(Ilac ilac) async {
    // Silme işlemi geri alınamaz olabileceği için kullanıcıdan onay istiyoruz.
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İlacı sil?'),
        content: Text('"${ilac.isim}" listeden kaldırılacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (onay != true || !mounted) return;

    setState(() {
      _ilaclar.removeWhere((i) => i.id == ilac.id);
    });
    await _save();
  }

  Future<void> _yeniIlacEkle() async {
    // Navigator: form sayfasına git, dönerken "result" olarak Ilac al
    final result = await Navigator.push<Ilac>(
      context,
      MaterialPageRoute(builder: (context) => const IlacKayitSayfasi()),
    );
    if (result != null && mounted) {
      setState(() => _ilaclar.add(result));
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tamamlanan = _ilaclar.where((i) => i.alindi).length;
    final toplam = _ilaclar.length;
    final yuzde = toplam == 0 ? 0 : (tamamlanan / toplam * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKart(
            baslik: 'Günlük İlerleme',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$tamamlanan/$toplam Tamamlandı', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('$yuzde%', style: const TextStyle(color: Color(0xFF26A69A), fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: toplam == 0 ? 0 : tamamlanan / toplam,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF26A69A)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(child: _buildKucukKart(baslik: 'Unutulanlar', deger: '2 Gün', ikon: Icons.calendar_today)),
              const SizedBox(width: 12),
              Expanded(child: _buildKucukKart(baslik: 'İstatistik', deger: '%94 Başarı', ikon: Icons.show_chart)),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Bugünkü Program', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          ..._ilaclar.map((ilac) => _buildIlacKarti(ilac)),
          const SizedBox(height: 12),

          _buildEklePromptKarti(onTap: _yeniIlacEkle),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _yeniIlacEkle,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('İlaç Ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26A69A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKart({required String baslik, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildKucukKart({required String baslik, required String deger, required IconData ikon}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 20, color: const Color(0xFF26A69A)),
              const SizedBox(width: 6),
              Text(baslik, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          Text(deger, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildIlacKarti(Ilac ilac) {
    final durum = ilac.alindi ? 'ALINDI' : 'AL';
    final durumRengi = ilac.alindi ? const Color(0xFF26A69A) : const Color(0xFF448AFF);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: InkWell(
        onTap: () => _ilacAlindiToggla(ilac),
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ilac.alindi ? durumRengi.withValues(alpha: 0.18) : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ilac.alindi ? Icons.check : Icons.medication_outlined,
                color: ilac.alindi ? durumRengi : Colors.grey,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ilac.isim, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    '${ilac.saat} • ${ilac.miktar} ${ilac.birim}${ilac.not.isEmpty ? '' : ' • ${ilac.not}'}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: durumRengi.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(durum, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: durumRengi)),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Sil',
              onPressed: () => _ilacSil(ilac),
              icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEklePromptKarti({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF26A69A).withValues(alpha: 0.5), width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 28, color: Colors.grey.shade600),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Listeye başka bir ilaç eklemek ister misiniz?',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}