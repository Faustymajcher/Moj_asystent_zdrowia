import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../modele/wizyta.dart';
import '../baza/wizyta_storage.dart';

//ekran wizyt lekarskich
//ładuje dane z pamięci telefonu, zapisuje i wyświetla wizyty

class WizytyPage extends StatefulWidget {
  const WizytyPage({super.key}); //konstruktor

  @override
  State<WizytyPage> createState() => _WizytyPageState(); //utworzenie stanu trzymającego dane
}

class _WizytyPageState extends State<WizytyPage> {
  //utworzenie dostępu do bazy(SharedPreferences)
  final storage = WizytaStorage();
  //lista wizyty obiektów Wizyta
  List<Wizyta> wizyty = [];

  @override
  void initState() {
    super.initState();
    //wywołanie przykładowej wizyty
    initDefaultVisit();
  }

  Future load() async {
    //funkcja do wczytania wizyt z pamięci
    wizyty = await storage.loadWizyty();
    setState(() {});
  }

  Future save() async {
    //funkcja do zapisu wizyt w pamięci
    await storage.saveWizyty(wizyty);
  }

  Future initDefaultVisit() async {
    //funkcja do wyświetlenia przykładowej wizyty, jeśli nie ma żadnej w pamięci
    final loaded = await storage.loadWizyty();

    if (loaded.isEmpty) {
      final defaultVisit = Wizyta(
        id: DateTime.now().millisecondsSinceEpoch, //unikalne id
        lekarz: "Dr Anna Kowalska",
        miejsce: "Klinika Zdrowie, Kraków",
        data: DateTime.now(),
        notatki: "poprosić o receptę",
      );

      wizyty = [defaultVisit];
      await save();
    } else {
      wizyty = loaded;
    }
    //odświeżenie ekranu, ze względu na zmiany
    setState(() {});
  }

  void addVisit() {
    //funkcja dodawania wizyty z oknem dialogowym

    //zmienne do kontroli wpisanego tekstu w oknie dialogowym
    final lekarz = TextEditingController();
    final miejsce = TextEditingController();
    final notatki = TextEditingController();
    //data wizyty
    DateTime? data;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Dodaj wizytę"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: lekarz,
                  decoration: const InputDecoration(labelText: "Lekarz"),
                ),
                TextField(
                  controller: miejsce,
                  decoration: const InputDecoration(labelText: "Miejsce"),
                ),
                TextField(
                  controller: notatki,
                  decoration: const InputDecoration(labelText: "Notatki"),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  //przycisk do wyboru daty wizyty z kalendarza
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: DateTime.now(),
                    );

                    if (picked != null) {
                      setStateDialog(() => data = picked);
                    }
                  },
                  child: const Text("Wybierz datę"),
                ),

                Text(
                  //pokazanie 'Brak daty', jeśli nie wybrana albo wybraną datę
                  data == null ? "Brak daty" : data.toString().split(" ")[0],
                ),
              ],
            ),
            actions: [
              TextButton(
                //przycisk do zamykania okna dialogowego bez zapisu danych
                onPressed: () => Navigator.pop(context),
                child: const Text("Anuluj"),
              ),
              ElevatedButton(
                //przycisk do dodania wizyty
                onPressed: () async {
                  //nie można dodać wizyty bez daty
                  if (data == null) return;

                  setState(() {
                    wizyty.add(
                      //tworzenie nowej wizyty i dodanie jej do listy
                      Wizyta(
                        id: DateTime.now().millisecondsSinceEpoch,
                        lekarz: lekarz.text,
                        miejsce: miejsce.text,
                        data: data!,
                        notatki: notatki.text,
                      ),
                    );
                  });

                  await save(); //zapisanie wizyty
                  Navigator.pop(context);
                },
                child: const Text("Dodaj"),
              ),
            ],
          );
        },
      ),
    );
  }

  void editVisit(Wizyta wizyta) {
    //funkcja do edytowania wizyty

    //zmienne do kontroli wpisanego tekstu w oknie dialogowym
    final lekarz = TextEditingController(text: wizyta.lekarz);
    final miejsce = TextEditingController(text: wizyta.miejsce);
    final notatki = TextEditingController(text: wizyta.notatki);

    //data wizyty
    DateTime? data = wizyta.data;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edytuj wizytę"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: lekarz,
                  decoration: const InputDecoration(labelText: "Lekarz"),
                ),
                TextField(
                  controller: miejsce,
                  decoration: const InputDecoration(labelText: "Miejsce"),
                ),
                TextField(
                  controller: notatki,
                  decoration: const InputDecoration(labelText: "Notatki"),
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: data ?? DateTime.now(),
                    );

                    if (picked != null) {
                      setStateDialog(() => data = picked);
                    }
                  },
                  child: const Text("Zmień datę"),
                ),

                Text(
                  data == null ? "Brak daty" : data.toString().split(" ")[0],
                ),
              ],
            ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Anuluj"),
              ),

              ElevatedButton(
                onPressed: () async {
                  if (data == null) return;

                  setState(() {
                    //znalezienie id wizyty
                    final index = wizyty.indexWhere((e) => e.id == wizyta.id);

                    if (index != -1) {
                      //zamiana starej wersji na edytowaną
                      wizyty[index] = Wizyta(
                        id: wizyta.id,
                        lekarz: lekarz.text,
                        miejsce: miejsce.text,
                        data: data!,
                        notatki: notatki.text,
                      );
                    }
                  });

                  await save();
                  Navigator.pop(context);
                },
                child: const Text("Zapisz"),
              ),
            ],
          );
        },
      ),
    );
  }

  Future delete(int id) async {
    //funkcja do usuwania wizyty po id
    wizyty.removeWhere((w) => w.id == id);
    await save();
    setState(() {});
  }

  //funkcja, która zwraca format daty np. 2026-01-03
  String format(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE91E63),
        centerTitle: true,
        title: const Text(
          "Wizyty lekarskie",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        //przycisk do dodawania wizyty
        backgroundColor: const Color(0xFFE91E63),
        onPressed: addVisit,
        child: const Icon(Icons.add),
      ),

      body: wizyty.isEmpty
          ? const Center(child: Text("Brak wizyt"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wizyty.length, //tyle kard ile elementów w liście
              itemBuilder: (context, i) {
                //dla każdej wizyty w liście
                final w = wizyty[i];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    color: Colors.white,
                    elevation: 10,
                    shadowColor: Colors.pink.withOpacity(0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //wiersz z ikonką, wypisanym lekarzem, możliwością edycji i usunięcia wpisu
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFFE91E63),
                                child: const Icon(
                                  Icons.medical_services,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  w.lekarz,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Colors.blue,
                                ),
                                onPressed: () => editVisit(w),
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => delete(w.id!),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          //wiersz z ikonką, miejscem
                          Row(
                            children: [
                              const Icon(
                                Icons.local_hospital,
                                size: 18,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                w.miejsce,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          //wiersz z datą
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.pink.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Color(0xFFE91E63),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  format(w.data),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFE91E63),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          //wiersz z ikonką, notatkami
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.notes,
                                size: 18,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  w.notatki.isEmpty
                                      ? "Brak notatek"
                                      : w.notatki,
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[800],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
