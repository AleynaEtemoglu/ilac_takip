/// Uygulamadaki temel veri modeli: **Ilac**
///
/// Flutter projelerinde ekranlar (UI) genellikle "veri" ile beslenir.
/// Bu veri yapısına *model* denir.
///
/// Neden model kullanıyoruz?
/// - İlaç bilgilerini tek bir yapıda toplamak
/// - Kaydetme/yükleme (JSON) işlemlerini kolaylaştırmak
/// - UI tarafında (liste, kartlar) aynı alanları tutarlı kullanmak
class Ilac {
  final String id;
  final String isim;
  final String saat; // "08:00"
  final int gunlukAdet;
  final String miktar; // "1"
  final String birim; // "Tablet", "ml"...
  final String not; // opsiyonel
  bool alindi;

  /// `required`: bu alanlar nesne oluştururken zorunludur.
  ///
  /// `alindi` bool alanı **değişebilir** (kullanıcı "aldım" işaretleyebilir),
  /// bu yüzden `final` değil.
  Ilac({
    required this.id,
    required this.isim,
    required this.saat,
    this.gunlukAdet = 1,
    required this.miktar,
    required this.birim,
    this.not = '',
    this.alindi = false,
  });

  /// JSON -> Ilac dönüşümü
  ///
  /// SharedPreferences'ta bir listeyi string olarak saklayacağız.
  /// O string JSON olacak. Yüklerken JSON'u tekrar modele çevirmek için kullanıyoruz.
  factory Ilac.fromJson(Map<String, dynamic> json) {
    return Ilac(
      id: json['id'] as String,
      isim: json['isim'] as String,
      saat: json['saat'] as String,
      gunlukAdet: json['gunlukAdet'] as int? ?? 1,
      miktar: json['miktar'] as String,
      birim: json['birim'] as String,
      not: json['not'] as String? ?? '',
      alindi: json['alindi'] as bool? ?? false,
    );
  }

  /// Ilac -> JSON dönüşümü
  ///
  /// Modeli "saklanabilir" hale getirir.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'isim': isim,
      'saat': saat,
      'gunlukAdet': gunlukAdet,
      'miktar': miktar,
      'birim': birim,
      'not': not,
      'alindi': alindi,
    };
  }

  /// copyWith: mevcut nesneden "kopya" üretir.
  ///
  /// Flutter'da UI güncellemelerinde sık kullanılan bir desendir.
  /// Burada sadece `alindi` alanını değiştirmek için kullanıyoruz.
  Ilac copyWith({bool? alindi}) {
    return Ilac(
      id: id,
      isim: isim,
      saat: saat,
      gunlukAdet: gunlukAdet,
      miktar: miktar,
      birim: birim,
      not: not,
      alindi: alindi ?? this.alindi,
    );
  }
}
