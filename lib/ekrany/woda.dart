import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../baza/woda_storage.dart'; 
import '../baza/profile_storage.dart';
import '../modele/woda_wpis.dart';

class WaterPage extends StatefulWidget {
  const WaterPage({super.key});

  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> {
  // Utworzenie dostępu do nowej bazy (SharedPreferences)
  final storage = WodaStorage();

  //Ustawienie domyslnego celu wody, bez przeliczania z wagi
  int _waterTarget = 2000;
  List<WodaWpis> _todayDrinks = [];

  final Color _blueWaterColor = const Color.fromARGB(255, 49, 132, 199);

//Data
  String get _todayDate {
    DateTime now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

//Pętla zliczająca ilość wody w ciągu dnia
  int get _drunkWater {
    int total = 0;
    for (var drink in _todayDrinks) {
      total += drink.ilosc;
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    _loadSettingsAndData();
  }

//Wczytywanie celu z ekranu głównego
  Future<void> _loadSettingsAndData() async {
    final profileStorage = ProfileStorage();
    double savedGoal = await profileStorage.loadWaterGoal();

    setState(() {
      if (savedGoal > 0) {
        _waterTarget = (savedGoal * 1000).toInt();
      } else {
        _waterTarget = 2000;
      }
    });

    _refreshDrinks();//Ładowanie wpisów/odświeżenie ekranu 
  }

//Pobranie dzisiejszej ilości wody z bazy SQL (Teraz z SharedPreferences)
  Future<void> _refreshDrinks() async {
    final wpisy = await storage.pobierzWpisyWodyZDnia(_todayDate);
    setState(() {
      _todayDrinks = wpisy;
    });
  }

//Nowy wpis z godziną, przesyłanie go do bazy
  Future<void> _addWater(int amount) async {
    DateTime now = DateTime.now();
    String godzina =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final wpis = WodaWpis(data: _todayDate, godzina: godzina, ilosc: amount);

    await storage.dodajWpisWody(wpis);
    _refreshDrinks();//Odświeżenie ekrany po dodaniu
  }

//Usuwanie wpisu, po kliknięciu kosza
  Future<void> _removeDrink(int id) async {
    await storage.usunWpisWody(id);
    _refreshDrinks();
  }

//Dodanie własnej ilości wody
  void _showCustomWaterDialog() {
    TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Dodaj inną ilość",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Ilość wody",
            suffixText: "ml",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Anuluj", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _blueWaterColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              int? amount = int.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                _addWater(amount);
              }
              Navigator.pop(context);
            },
            child: const Text("Dodaj"),
          ),
        ],
      ),
    );
  }

//Interfejs graficzny
  @override
  Widget build(BuildContext context) {
    //Procentowe obliczanie ilości wypitej wody
    double progress = _waterTarget > 0 ? _drunkWater / _waterTarget : 0.0;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F8FF), 
      appBar: AppBar(
        backgroundColor: _blueWaterColor,
        centerTitle: true,
        title: const Text(
          "Nawodnienie",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Spacer(),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 15,
                    backgroundColor: _blueWaterColor.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(_blueWaterColor),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "$_drunkWater ml",
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Cel: $_waterTarget ml",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _addWater(250),
                  icon: const Icon(Icons.local_drink),
                  label: const Text("250 ml"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _blueWaterColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _addWater(500),
                  icon: const Icon(Icons.water_drop),
                  label: const Text("500 ml"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 34, 107, 163),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: _showCustomWaterDialog,
              icon: Icon(Icons.add, color: _blueWaterColor),
              label: Text(
                "Dodaj inną ilość",
                style: TextStyle(
                  color: _blueWaterColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const Spacer(),
            const Divider(height: 30, thickness: 1.5),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Dzisiejsze wpisy:",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _todayDrinks.isEmpty
                  ? Center(
                      child: Text(
                        "Jeszcze nic dzisiaj nie wypiłeś/aś.",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _todayDrinks.length,
                      itemBuilder: (context, index) {
                        final drink = _todayDrinks[index];
                        return Card(
                          elevation: 2,
                          color: Colors.white,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _blueWaterColor.withOpacity(0.15),
                              child: Icon(
                                Icons.water_drop,
                                color: _blueWaterColor,
                              ),
                            ),
                            title: Text(
                              "${drink.ilosc} ml",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text("Dodano o: ${drink.godzina}"),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _removeDrink(drink.id!),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}