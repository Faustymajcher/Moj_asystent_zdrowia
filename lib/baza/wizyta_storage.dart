import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modele/wizyta.dart';

class WizytaStorage {
  //funkcja do zapisywania wizyt
  Future saveWizyty(List<Wizyta> wizyty) async {
    //pobranie dostępu do pamięci
    final prefs = await SharedPreferences.getInstance();

    //zamiana listy wizyt na map, a potem map na JSON, bo nie zapisuje się obiektów
    final List<String> encoded = wizyty
        .map((w) => jsonEncode(w.toMap()))
        .toList();
    //zapisanie listy wizyt pod kluczem 'wizyty'
    await prefs.setStringList('wizyty', encoded);
  }

  //funkcja zwracająca listę wizyt
  Future<List<Wizyta>> loadWizyty() async {
    final prefs = await SharedPreferences.getInstance();
    //pobranie listy 'wizyty'
    final List<String> data = prefs.getStringList('wizyty') ?? [];
    //zwrócenie listy obiektów Wizyta
    return data.map((e) => Wizyta.fromMap(jsonDecode(e))).toList();
  }

  Future clearWizyty() async {
    final prefs = await SharedPreferences.getInstance();
    //usunięcie listy 'wizyty' z zapisanych w pamięci
    await prefs.remove('wizyty');
  }
}
