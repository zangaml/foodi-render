import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Jeton dans le stockage chiffré ; adresses et URL dans les préférences.
class LocalStore {
  static const _secure = FlutterSecureStorage();

  Future<String?> token() => _secure.read(key: 'token');
  Future<void> saveToken(String? value) => value == null
      ? _secure.delete(key: 'token')
      : _secure.write(key: 'token', value: value);

  Future<String?> baseUrl() async =>
      (await SharedPreferences.getInstance()).getString('baseUrl');
  Future<void> saveBaseUrl(String value) async =>
      (await SharedPreferences.getInstance()).setString('baseUrl', value);

  // L'API n'a pas de carnet d'adresses : il reste sur le téléphone, par compte.
  Future<List<String>> addresses(int userId) async =>
      (await SharedPreferences.getInstance()).getStringList('addresses_$userId') ?? [];
  Future<void> saveAddresses(int userId, List<String> values) async =>
      (await SharedPreferences.getInstance()).setStringList('addresses_$userId', values);
}
