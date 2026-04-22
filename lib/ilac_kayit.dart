import 'package:flutter/material.dart';
import 'models/ilac.dart';

/// Yeni İlaç Ekleme sayfası
///
/// Bu sayfa tasarımdaki formu içerir:
/// - İlaç ismi
/// - Saat (time picker)
/// - Günde kaç kez (dropdown)
/// - Dozaj (miktar + birim)
/// Kaydet'e basınca Ilac nesnesi oluşturup Navigator.pop ile geri döner
///
/// Öğrenilecek ana kavramlar:
/// - `Form` + `GlobalKey<FormState>`: doğrulama (validate)
/// - `TextEditingController`: input verisini okumak
/// - `showTimePicker`: saat seçimi
/// - `Navigator.pop(context, result)`: önceki sayfaya veri döndürmek
class IlacKayitSayfasi extends StatefulWidget {
  const IlacKayitSayfasi({super.key});

  @override
  State<IlacKayitSayfasi> createState() => _IlacKayitSayfasiState();
}

class _IlacKayitSayfasiState extends State<IlacKayitSayfasi> {
  // Formu validate edebilmek için key
  final _formKey = GlobalKey<FormState>();

  // TextField'lardan girilen değeri okumak için controller'lar
  final _isimController = TextEditingController();
  final _miktarController = TextEditingController();

  // Ekrandaki seçim alanlarının state'i (UI bu değişkenlere göre çizilir)
  String _saat = '--:--';
  String _gunlukAdet = 'Günde 1 kez';
  String _birim = 'Tablet';
  String _not = 'Tok Karnına';

  @override
  void dispose() {
    _isimController.dispose();
    _miktarController.dispose();
    super.dispose();
  }

  Future<void> _saatSec() async {
    // Material time picker açılır; kullanıcı saat seçerse TimeOfDay döner.
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null && mounted) {
      setState(() {
        _saat = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  void _kaydet() {
    // 1) Form alanları doğru mu?
    // 2) Saat seçildi mi?
    if (_formKey.currentState!.validate() && _saat != '--:--') {
      final gunlukSayi = _gunlukAdet.contains('1') ? 1 : (_gunlukAdet.contains('2') ? 2 : 3);

      // Formdan gelen verilerle model oluşturuyoruz.
      final ilac = Ilac(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        isim: _isimController.text.trim(),
        saat: _saat,
        gunlukAdet: gunlukSayi,
        miktar: _miktarController.text.trim(),
        birim: _birim,
        not: _not,
      );

      // Önemli: oluşturduğumuz ilacı geri döndürüyoruz.
      // Ana sayfa bu result'ı yakalayıp listeye ekler ve kaydeder.
      Navigator.pop(context, ilac);
    } else if (_saat == '--:--') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen saat seçin')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Yeni İlaç Ekle',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              // İlaç ikonu placeholder
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20)],
                ),
                child: Icon(Icons.medication, size: 60, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 32),

              // İlaç İsmi
              TextFormField(
                controller: _isimController,
                decoration: InputDecoration(
                  labelText: 'İlaç İsmi',
                  hintText: 'Örn: Aspirin',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'İlaç ismi girin' : null,
              ),
              const SizedBox(height: 16),

              // Saat
              InkWell(
                onTap: _saatSec,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Saat',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: const Icon(Icons.access_time),
                  ),
                  child: Text(_saat, style: TextStyle(color: _saat == '--:--' ? Colors.grey : Colors.black)),
                ),
              ),
              const SizedBox(height: 16),

              // Günde Kaç Defa
              DropdownButtonFormField<String>(
                value: _gunlukAdet,
                decoration: InputDecoration(
                  labelText: 'Günde Kaç Defa',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['Günde 1 kez', 'Günde 2 kez', 'Günde 3 kez'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _gunlukAdet = v ?? _gunlukAdet),
              ),
              const SizedBox(height: 16),

              // Kullanım Notu (Tok/Aç vb.)
              DropdownButtonFormField<String>(
                value: _not,
                decoration: InputDecoration(
                  labelText: 'Not',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: const [
                  DropdownMenuItem(value: 'Tok Karnına', child: Text('Tok Karnına')),
                  DropdownMenuItem(value: 'Aç Karnına', child: Text('Aç Karnına')),
                  DropdownMenuItem(value: 'Öğle Yemeği', child: Text('Öğle Yemeği')),
                  DropdownMenuItem(value: 'Akşam', child: Text('Akşam')),
                ],
                onChanged: (v) => setState(() => _not = v ?? _not),
              ),
              const SizedBox(height: 16),

              // Dozaj - Miktar ve Birim
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _miktarController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Miktar',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Miktar girin' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _birim,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: ['Tablet', 'ml', 'mg', 'damla'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _birim = v ?? _birim),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _kaydet,
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text('Kaydet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
