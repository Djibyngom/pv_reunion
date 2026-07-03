import 'package:shared_preferences/shared_preferences.dart';

class PrefService {
  static const _kSecretaireDefaut = "secretaire_defaut";
  static const _kAssociationNom = "association_nom";
  static const _kThemeSombre = "theme_sombre";
  static const _kTypeDefaut = "type_defaut";
  static const _kPremiereOuverture = "premiere_ouverture";

  static Future<String?> getSecretaireDefaut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSecretaireDefaut);
  }

  static Future<void> setSecretaireDefaut(String nom) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSecretaireDefaut, nom);
  }

  static Future<String?> getAssociationNom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kAssociationNom);
  }

  static Future<void> setAssociationNom(String nom) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAssociationNom, nom);
  }

  static Future<bool> getThemeSombre() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kThemeSombre) ?? false;
  }

  static Future<void> setThemeSombre(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThemeSombre, value);
  }

  static Future<String?> getTypeDefaut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kTypeDefaut);
  }

  static Future<void> setTypeDefaut(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTypeDefaut, type);
  }

  static Future<bool> getPremiereOuverture() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kPremiereOuverture) ?? true;
  }

  static Future<void> setPremiereOuverture(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPremiereOuverture, value);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
