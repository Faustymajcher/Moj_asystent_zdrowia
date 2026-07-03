import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../baza/woda_storage.dart';
import '../baza/wizyta_storage.dart';
import '../modele/wizyta.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  Future<List<Map<String, dynamic>>>? _historiaWody;

  @override
  void initState() {
    super.initState();
    _pobierzWszystkieDane();
  }

  Future<void> _pobierzWszystkieDane() async {
    final storage = WizytaStorage();

    setState(() {
<<<<<<< HEAD
      _historiaWody = BazaDanych.instance.pobierzHistorieWody();
      //_historiaLekow = BazaDanych.instance.pobierzHistorieLekow();
=======
      // Pobieranie danych z plików Storage
      _historiaWody = WodaStorage.instance.pobierzHistorieWody();
     // _historiaLekow = LekiStorage.instance.pobierzHistorieLekow();
      _historiaWizyt = WizytaStorage().loadWizyty(); 
>>>>>>> 7f7f7d53a874e6b931c959d79cf65679ad61085f
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF5F8),
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          elevation: 0,
          // Przycisk odświeżenia
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _pobierzWszystkieDane,
            ),
          ],
          title: const Text(
            "Moja Historia",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [Tab(icon: Icon(Icons.water_drop), text: "Woda")],
          ),
        ),
        body: TabBarView(children: [_budujZkladkeWody()]),
      ),
    );
  }

  Widget _budujZkladkeWody() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _historiaWody,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty)
          return const Center(child: Text("Brak zapisanej historii wody."));

        final historia = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: historia.length,
          itemBuilder: (context, index) {
            final wiersz = historia[index];
            return Card(
              elevation: 3,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4FC3F7),
                  child: Icon(Icons.water_drop, color: Colors.white),
                ),
                title: Text(
                  "Data: ${wiersz['data']}",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "${wiersz['suma']} ml",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: const Color(0xFF0288D1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.grey),
                  onPressed: () {
                    _pokazDialogEdycjiWody(
                      wiersz['data'],
                      (wiersz['suma'] as num).toInt(),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _pokazDialogEdycjiWody(String data, int aktualnaSuma) {
    TextEditingController kontroler = TextEditingController(
      text: aktualnaSuma.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edytuj wpis z $data"),
        content: TextField(
          controller: kontroler,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Nowa suma wody (ml)",
            suffixText: "ml",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Anuluj"),
          ),
          ElevatedButton(
            onPressed: () async {
              int nowaSuma = int.tryParse(kontroler.text) ?? aktualnaSuma;
              await WodaStorage.instance.aktualizujWodeZDanegoDnia(
                data,
                nowaSuma,
              );
              Navigator.pop(context);
              _pobierzWszystkieDane();
            },
            child: const Text("Zapisz"),
          ),
        ],
      ),
    );
  }
}
