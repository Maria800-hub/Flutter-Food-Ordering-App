import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class EncryptionService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _emailKey = 'saved_email';
  static const _passKey = 'saved_password';
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _cardsKey = 'saved_cards';

  // ── Credentials ────────────────────────────────────────────────────────
  static Future<void> saveCredentials(String email, String password) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _passKey, value: _hashPassword(password));
  }

  static Future<Map<String, String?>> loadCredentials() async => {
        'email': await _storage.read(key: _emailKey),
        'password': await _storage.read(key: _passKey),
      };

  static Future<void> clearCredentials() async {
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _passKey);
  }

  // ── Auth Token ─────────────────────────────────────────────────────────
  static Future<void> saveAuthToken(String token, String userId) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userIdKey, value: userId);
  }

  static Future<String?> getAuthToken() => _storage.read(key: _tokenKey);
  static Future<String?> getSavedUserId() => _storage.read(key: _userIdKey);

  static Future<void> clearAuthToken() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
  }

  // ── Card Encryption ────────────────────────────────────────────────────
  static Future<void> saveCard(Map<String, String> cardData) async {
    final existing = await loadCards();
    final masked = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'last4': cardData['number']?.substring(cardData['number']!.length - 4) ??
          '****',
      'brand': _detectCardBrand(cardData['number'] ?? ''),
      'expiry': cardData['expiry'] ?? '',
      'holderName': cardData['holderName'] ?? '',
      // Never store full card number — only masked
      'token': _maskCard(cardData['number'] ?? ''),
    };
    existing.add(masked);
    await _storage.write(key: _cardsKey, value: jsonEncode(existing));
  }

  static Future<List<Map<String, dynamic>>> loadCards() async {
    final raw = await _storage.read(key: _cardsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> deleteCard(String cardId) async {
    final cards = await loadCards();
    cards.removeWhere((c) => c['id'] == cardId);
    await _storage.write(key: _cardsKey, value: jsonEncode(cards));
  }

  static Future<void> clearAll() async => await _storage.deleteAll();

  // ── Helpers ────────────────────────────────────────────────────────────
  static String _hashPassword(String password) {
    final bytes = utf8.encode('${password}foodrush_salt_2024');
    return sha256.convert(bytes).toString();
  }

  static String _maskCard(String number) {
    final clean = number.replaceAll(' ', '');
    if (clean.length < 4) return '****';
    return '*' * (clean.length - 4) + clean.substring(clean.length - 4);
  }

  static String _detectCardBrand(String number) {
    final n = number.replaceAll(' ', '');
    if (n.startsWith('4')) return 'Visa';
    if (n.startsWith('5')) return 'Mastercard';
    if (n.startsWith('3')) return 'Amex';
    return 'Card';
  }
}
