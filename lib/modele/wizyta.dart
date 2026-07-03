//przepływ danych
//zapis; Wizyta -> Map -> JSON -> SharedPreferences
//odczyt; SharedPreferences -> JSON -> Map -> Wizyta

class Wizyta {
  int? id; //numer, może być null
  DateTime data; //data wizyty
  String lekarz; //lekarz np. dr Kowalski
  String miejsce; //miejsce wizyty
  String notatki; //notatki dla użytkownika/czki

  Wizyta({
    //konstruktor
    this.id,
    required this.data,
    required this.lekarz,
    required this.miejsce,
    required this.notatki,
  });

  Map<String, dynamic> toMap() {
    //funkcja do zamiany obiektu Wizyta na mapę, bo Shared Preferences nie zapisuje obiektów, tylko tekst
    return {
      'id': id,
      'data': data.toIso8601String(),
      'lekarz': lekarz,
      'miejsce': miejsce,
      'notatki': notatki,
    };
  }

  factory Wizyta.fromMap(Map<String, dynamic> map) {
    //zamiana mapy na obiekt Wizyta
    return Wizyta(
      id: map['id'],
      data: DateTime.parse(map['data']),
      lekarz: map['lekarz'],
      miejsce: map['miejsce'],
      notatki: map['notatki'] ?? "",
    );
  }
}
