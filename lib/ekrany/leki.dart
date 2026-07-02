import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MedicinesPage extends StatefulWidget {
  final List<Map<String, dynamic>> medicines;
  final Future<void> Function() saveMedicines;

  const MedicinesPage({
    super.key,
    required this.medicines,
    required this.saveMedicines,
  });

  @override
  State<MedicinesPage> createState() => _MedicinesPageState();
}

class _MedicinesPageState extends State<MedicinesPage> {
  void addMedicine() {
    TextEditingController nameController = TextEditingController();
    TextEditingController hourController = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Dodaj lek"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nazwa leku"),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );

                if (picked != null) {
                  selectedTime = picked;
                  hourController.text =
                      "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
                }
              },
              child: const Text("Wybierz godzinę"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Anuluj"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                widget.medicines.add({
                  "name": nameController.text,
                  "hour": hourController.text,
                  "taken": false,
                });
              });
              widget.saveMedicines();
              Navigator.pop(context);
            },
            child: const Text("Dodaj"),
          ),
        ],
      ),
    );
  }

  void editMedicine(Map<String, dynamic> medicine) {
    TextEditingController nameController = TextEditingController(
      text: medicine["name"],
    );
    TextEditingController hourController = TextEditingController(
      text: medicine["hour"],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edytuj lek"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nazwa leku"),
            ),
            TextField(
              controller: hourController,
              decoration: const InputDecoration(labelText: "Godzina"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Anuluj"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                medicine["name"] = nameController.text;
                medicine["hour"] = hourController.text;
              });
              widget.saveMedicines();
              Navigator.pop(context);
            },
            child: const Text("Zapisz"),
          ),
        ],
      ),
    );
  }

  String getMedicineStatus(Map<String, dynamic> medicine) {
    if (medicine["taken"] == true) {
      return "Przyjęto";
    }

    final now = TimeOfDay.now();
    final parts = medicine["hour"].split(":");
    final medicineHour = int.parse(parts[0]);
    final medicineMinute = int.parse(parts[1]);

    final currentMinutes = now.hour * 60 + now.minute;
    final medicineMinutes = medicineHour * 60 + medicineMinute;

    if (currentMinutes >= medicineMinutes) {
      return "Do przyjęcia";
    }

    return "Oczekuje";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE91E63),
        centerTitle: true,
        title: const Text(
          "Moje leki",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        onPressed: addMedicine,
        child: const Icon(Icons.add),
      ),
      body: widget.medicines.isEmpty
          ? const Center(child: Text("Brak leków"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.medicines.length,
              itemBuilder: (context, index) {
                final medicine = widget.medicines[index];
                final status = getMedicineStatus(medicine);

                return medicineCard(
                  icon: Icons.medication,
                  name: medicine["name"],
                  hour: medicine["hour"],
                  color: status == "Przyjęto"
                      ? Colors.green
                      : status == "Do przyjęcia"
                      ? Colors.red
                      : Colors.orange,
                );
              },
            ),
    );
  }

  Widget medicineCard({
    required IconData icon,
    required String name,
    required String hour,
    required Color color,
  }) {
    final medicine = widget.medicines.firstWhere(
      (m) => m["name"] == name && m["hour"] == hour,
    );

    final status = getMedicineStatus(medicine);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Card(
        elevation: 10,
        shadowColor: Colors.pink.withOpacity(0.2),
        color: Colors.white, 
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), 
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 16, 
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 20,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hour,
                          style: GoogleFonts.poppins(
                            color: Colors.grey[700],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            status == "Przyjęto"
                                ? Icons.check_circle
                                : status == "Do przyjęcia"
                                    ? Icons.warning
                                    : Icons.schedule,
                            size: 14,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                        onPressed: () {
                          editMedicine(medicine);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            widget.medicines.remove(medicine);
                          });
                          widget.saveMedicines();
                        },
                      ),
                    ],
                  ),
                  if (!medicine["taken"])
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () async {
                        setState(() {
                          medicine["taken"] = true;
                        });
                        widget.saveMedicines();
                      },
                      child: const Text("Potwierdź",
                          style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}