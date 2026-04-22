import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ilac.dart';

/// Kalıcı veri katmanı: **IlacStorage**
///
/// Amaç:
/// - İlaç listesini cihazda saklamak (uygulama kapanıp açılsa bile kalsın)
///
/// Neden SharedPreferences?
/// - Başlangıç için en basit yöntem (key-value)
/// - Küçük/orta ölçekli veriler için yeterli
///
/// Nasıl saklıyoruz?
/// - `List<Ilac>` -> `List<Map>` -> JSON String -> prefs.setString
/// - Okurken tersini yapıyoruz.
class IlacStorage {
  static const _key = 'ilaclar_v1';

  /// Kayıtlı ilaçları yükler.
  /// - Hiç kayıt yoksa boş liste döner.
  static Future<List<Ilac>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Ilac.fromJson)
        .toList();
  }

  /// Verilen listeyi kalıcı olarak kaydeder.
  static Future<void> saveAll(List<Ilac> ilaclar) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(ilaclar.map((i) => i.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}

