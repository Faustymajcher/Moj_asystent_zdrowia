class WodaWpis {
  //zmienne opisujące wpis wody
  final int? id;
  final String data;
  final String godzina;
  final int ilosc;

//KOnstruktor
  WodaWpis({
    this.id,
    required this.data,
    required this.godzina,
    required this.ilosc,
  });

//Funkcja pakująca dane do for Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data': data,
      'godzina': godzina,
      'ilosc': ilosc,
    };
  }

//Funkcja rozpakowująca dane z bazy
  factory WodaWpis.fromMap(Map<String, dynamic> map) {
    return WodaWpis(
      id: map['id'],
      data: map['data'],
      godzina: map['godzina'],
      ilosc: map['ilosc'],
    );
  }
}