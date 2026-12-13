import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/user.dart';

class AuthStorage {
  static const String _keyUserId = 'cached_user_id';
  static const String _keyUserData = 'cached_user_data';

  // In-memory fallback (SharedPreferences çalışmazsa)
  static String? _inMemoryUserId;
  static AuthUser? _inMemoryUser;

  // SharedPreferences'ın çalışıp çalışmadığını kontrol etmek için flag
  static bool _sharedPrefsDisabled = false;
  static SharedPreferences? _cachedInstance;

  /// SharedPreferences instance'ını güvenli bir şekilde al
  /// İlk hatada devre dışı bırakılır, sadece in-memory kullanılır
  static Future<SharedPreferences?> _getSafeInstance() async {
    // Eğer daha önce devre dışı bırakıldıysa, bir daha deneme
    if (_sharedPrefsDisabled) {
      return null;
    }

    // Eğer daha önce başarılı bir şekilde alındıysa, cache'den dön
    if (_cachedInstance != null) {
      return _cachedInstance;
    }

    try {
      // Timeout ile sarmala (1 saniye - daha kısa)
      final future = SharedPreferences.getInstance();
      try {
        final instance = await future.timeout(const Duration(seconds: 1));
        _cachedInstance = instance; // Başarılıysa cache'le
        return instance;
      } on TimeoutException {
        debugPrint(
          'AuthStorage: SharedPreferences.getInstance timeout - devre dışı bırakılıyor',
        );
        _sharedPrefsDisabled = true;
        return null;
      }
    } catch (e) {
      debugPrint('AuthStorage: SharedPreferences.getInstance exception - $e');
      debugPrint(
        'AuthStorage: SharedPreferences devre dışı bırakılıyor, sadece in-memory kullanılacak',
      );
      _sharedPrefsDisabled = true;
      return null;
    }
  }

  /// Kullanıcı ID'sini cache'e kaydet (sadece ID, daha güvenli ve basit)
  static Future<void> saveUserId(String userId) async {
    // In-memory'e kaydet (her zaman çalışır)
    _inMemoryUserId = userId;

    try {
      final prefs = await _getSafeInstance();
      if (prefs != null) {
        await prefs.setString(_keyUserId, userId);
      } else {
        debugPrint(
          'AuthStorage: saveUserId - SharedPreferences kullanılamadı, sadece in-memory kaydedildi',
        );
      }
    } catch (e) {
      debugPrint('AuthStorage: saveUserId hatası - $e');
      // In-memory'de zaten kayıtlı, sorun yok
    }
  }

  /// Cache'den kullanıcı ID'sini getir (SharedPreferences veya in-memory'den)
  static Future<String?> getUserId() async {
    // Önce in-memory'den kontrol et
    if (_inMemoryUserId != null) {
      return _inMemoryUserId;
    }

    try {
      final prefs = await _getSafeInstance();
      if (prefs == null) {
        return null;
      }

      final userId = prefs.getString(_keyUserId);
      // In-memory'e de kaydet
      if (userId != null) {
        _inMemoryUserId = userId;
      }
      return userId;
    } catch (e) {
      debugPrint('AuthStorage: getUserId hatası - $e');
      return null;
    }
  }

  /// Cache'de kullanıcı ID'si var mı kontrol et
  static Future<bool> hasCachedUserId() async {
    // Önce in-memory'den kontrol et
    if (_inMemoryUserId != null && _inMemoryUserId!.isNotEmpty) {
      return true;
    }

    try {
      final prefs = await _getSafeInstance();
      if (prefs == null) {
        return false;
      }

      final hasKey = prefs.containsKey(_keyUserId);
      if (hasKey) {
        // In-memory'e de kaydet
        final userId = prefs.getString(_keyUserId);
        if (userId != null) {
          _inMemoryUserId = userId;
        }
      }
      return hasKey;
    } catch (e) {
      debugPrint('AuthStorage: hasCachedUserId hatası - $e');
      return false;
    }
  }

  /// Kullanıcı bilgilerini cache'e kaydet
  static Future<void> saveUserData(AuthUser user) async {
    // In-memory'e kaydet
    _inMemoryUser = user;

    try {
      final prefs = await _getSafeInstance();
      if (prefs != null) {
        await prefs.setString(
          _keyUserData,
          json.encode({
            'id': user.id,
            'name': user.name,
            'surname': user.surname,
            'email': user.email,
            'username': user.username,
            'photo': user.photo,
            'gender': user.gender,
            'birth_date': user.birthDate,
          }),
        );
      }
    } catch (e) {
      debugPrint('AuthStorage: saveUserData hatası - $e');
    }
  }

  /// Cache'den kullanıcı bilgilerini getir
  static Future<AuthUser?> getUserData() async {
    // Önce in-memory'den kontrol et
    if (_inMemoryUser != null) {
      return _inMemoryUser;
    }

    try {
      final prefs = await _getSafeInstance();
      if (prefs == null) {
        return null;
      }

      final userJson = prefs.getString(_keyUserData);
      if (userJson == null) return null;

      try {
        final userMap = json.decode(userJson) as Map<String, dynamic>;
        final user = AuthUser.fromMap(userMap);
        _inMemoryUser = user; // In-memory'e kaydet
        return user;
      } catch (e) {
        debugPrint('AuthStorage: getUserData JSON decode hatası - $e');
        return null;
      }
    } catch (e) {
      debugPrint('AuthStorage: getUserData hatası - $e');
      return null;
    }
  }

  /// Tüm cache'i temizle (logout için)
  static Future<void> clearCache() async {
    // In-memory'i temizle
    _inMemoryUserId = null;
    _inMemoryUser = null;

    try {
      final prefs = await _getSafeInstance();
      if (prefs != null) {
        await prefs.remove(_keyUserId);
        await prefs.remove(_keyUserData);
      }
    } catch (e) {
      debugPrint('AuthStorage: clearCache hatası - $e');
    }
  }
}
