import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moj_asystent_zdrowia/baza/profile_storage.dart';

void main() {
  //test do ładowania profilu; czy jeśli nie ma danych to zwraca empty
  test('funkcja loadProfile() zwraca null jeśli nie ma danych', () async {
    //reset SharedPreferences, żeby pamięć była pusta
    SharedPreferences.setMockInitialValues({});

    final storage = ProfileStorage();
    //symulacja załadowania profilu
    final result = await storage.loadProfile();

    expect(result['name'], '');
    expect(result['age'], '');
    expect(result['height'], '');
    expect(result['weight'], '');
    expect(result['blood'], '');
  });
}
