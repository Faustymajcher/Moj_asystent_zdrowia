import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modele/woda_wpis.dart';

class WodaStorage {
  //Jedna wspolna instancja dla całej apki
  static final WodaStorage instance = WodaStorage._init();
  WodaStorage._init();
  factory WodaStorage() => instance;

//Klucz do danych w pamięci telefonu
  static const String _key = 'woda_wpisy_lista';


//Otwieranie oamięci i dekodowanie danych z tekstu na obiekty WodaWpis
  Future<List<WodaWpis>> _loadWpisy() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_key);

    if (jsonList == null) {
      return [];
    }
    return jsonList.map((str) => WodaWpis.fromMap(jsonDecode(str))).toList();
  }

//Zmiana obiektów OdaWpis na zwykły tekst i zapis w pamięci
  Future<void> _saveWpisy(List<WodaWpis> wpisy) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = wpisy.map((w) => jsonEncode(w.toMap())).toList();
    await prefs.setStringList(_key, jsonList);
  }

//filtrowanie po dacie
  Future<List<WodaWpis>> pobierzWpisyWodyZDnia(String data) async {
    final wszystkie = await _loadWpisy();
    final wybrane = wszystkie.where((w) => w.data == data).toList();
    wybrane.sort((a, b) => b.id!.compareTo(a.id!));
    return wybrane;
  }

//Generacja noweo wpisu z jego id i zapisanie na liscie
  Future<void> dodajWpisWody(WodaWpis wpis) async {
    final wszystkie = await _loadWpisy();
    final nowyWpis = WodaWpis(
      id: DateTime.now().millisecondsSinceEpoch,
      data: wpis.data,
      godzina: wpis.godzina,
      ilosc: wpis.ilosc,
    );
    wszystkie.add(nowyWpis);
    await _saveWpisy(wszystkie);
  }


//Usuwanie z listy po id
  Future<void> usunWpisWody(int id) async {
    final wszystkie = await _loadWpisy();
    wszystkie.removeWhere((w) => w.id == id);
    await _saveWpisy(wszystkie);
  }

//Wstawienie do tabeli 'wpda_wpisy' nowej ilości płynów
  Future<int> dodajWode(int iloscMl) async {
    DateTime now = DateTime.now();
    String dzisiaj = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    String godzina = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final wpis = WodaWpis(
      id: DateTime.now().millisecondsSinceEpoch, 
      data: dzisiaj, 
      godzina: godzina, 
      ilosc: iloscMl
    );
    
    await dodajWpisWody(wpis);
    return 1;
  }

//Zliczanie sumy wody na dzien dzisiejszy
  Future<int> pobierzDzisiejszaWode() async {
    DateTime now = DateTime.now();
    String dzisiaj = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    
    final wpisyZDnia = await pobierzWpisyWodyZDnia(dzisiaj);
    int suma = 0;
    for (var w in wpisyZDnia) {
      suma += w.ilosc;
    }
    return suma;
  }

//Kasowanie wpisów z dzisiejsza datą
  Future<void> wyczyscDzisiejszaWode() async {
    DateTime now = DateTime.now();
    String dzisiaj = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    
    final wszystkie = await _loadWpisy();
    wszystkie.removeWhere((w) => w.data == dzisiaj);
    await _saveWpisy(wszystkie);
  }

//Przerzucenie danych do historii
  Future<List<Map<String, dynamic>>> pobierzHistorieWody() async {
    final wszystkie = await _loadWpisy();
    
    Map<String, int> sumyPoDatach = {};
    for (var w in wszystkie) {
      if (sumyPoDatach.containsKey(w.data)) {
        sumyPoDatach[w.data] = sumyPoDatach[w.data]! + w.ilosc;
      } else {
        sumyPoDatach[w.data] = w.ilosc;
      }
    }


//Zsumowane dni w zakłdce Historia
    List<Map<String, dynamic>> wynik = [];
    sumyPoDatach.forEach((data, suma) {
      wynik.add({'data': data, 'suma': suma});
    });

    wynik.sort((a, b) => b['data'].compareTo(a['data']));

    return wynik;
  }


//Zmiana ilości wody dla konkretnego dnia w przesżłości 
  Future<void> aktualizujWodeZDanegoDnia(String data, int nowaSuma) async {
    final wszystkie = await _loadWpisy();
    
    wszystkie.removeWhere((w) => w.data == data);
    
    final nowyWpis = WodaWpis(
      id: DateTime.now().millisecondsSinceEpoch,
      data: data,
      godzina: '00:00',
      ilosc: nowaSuma,
    );
    wszystkie.add(nowyWpis);
    
    await _saveWpisy(wszystkie);
  }
}