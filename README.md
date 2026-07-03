# moj_asystent_zdrowia

# opis 
Aplikacja mobilna została zaprojektowana w Flutterze i służy do wspierania użytkownika w monitorowaniu zdrowia oraz codziennych nawyków. Umożliwia analizę podstawowych danych zdrowotnych oraz ich wykorzystanie do prostych obliczeń.

# główne funkcjonalności
1. rejestr leków
aplikacja umożliwia:
- dodawać nazwę, godzinę przyjęcia i dawkę leku,
- potwierdzenie wzięcia leku

2. monitorowanie nawodnienia
aplikacja umożliwia:
- zapisywanie ilości wypitej wody,
- śledzenie postępów w ciągu dnia

3. zarządzanie wizytami lekarskimi
aplikacja umożliwia:
- dodawanie wizyt lekarskich, 
- edycję zapisanych wizyt, 
- usuwanie wizyt,
- przechowywanie informacji takich jak lekarz, miejsce wizyty, data, notatki

4. kalkulację bmi i zapotrzebowania na wodę
-na podstawie podanego przez użytkownika wagi, wzrostu i wieku

# przechowywanie danych
Dane są zapisywane lokalnie w urządzeniu użytkownika przy użyciu SharedPreferences, co zapewnia szybki dostęp do danych, brak konieczności logowania, działanie offline.

# cel aplikacji
Celem aplikacji jest:
- wspieranie codziennej kontroli zdrowia,
- ułatwienie monitorowania nawyków,
- dostarczanie prostych, automatycznych obliczeń zdrowotnych,
- posiadanie podstawowych danych medycznych w jednym miejscu.

# struktura projektu
lib/
 ├── ekrany/      – ekrany aplikacji
 ├── baza/     – zapis i odczyt danych
 ├── modele/      – modele danych 
 ├── test/      – testy widgetów
 ├── main.dart     – uruchomienie aplikacji

 # uruchomienie aplikacji
 1. sklonuj repozytorium https://github.com/Faustymajcher/moj_asystent_zdrowia.git
 2. wykonaj flutter pub get
 3. uruchom aplikację poleceniem flutter run

 # testy
 Aplikacja zawiera widget test sprawdzający poprawność działania dodawania leków, weryfikuje obecność przycisku dodawania i poprawne wyświetlenia okna dialogowego po jego naciśnięciu

 # technologie
- Flutter
- Dart
- SharedPreferences
- Material Design




 
 