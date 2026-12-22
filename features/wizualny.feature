# language: pl
@wizualny
Funkcja: Zrzuty ekranu po każdej czynności
  Po każdym kroku powstaje zrzut w katalogu features/screens. Zasady i kategorie opisuje VISUAL.md,
  a opis zrzutów jest w pliku features/screens/REPORT.md.

  Scenariusz: Droga użytkownika przez stronę
    Zakładając, że otwieram stronę w języku "PL"
    Gdy zmieniam język na "EN"
    I zmieniam język na "PL"
    I wybieram tutorial "Zapis wyników i wykres"
    I klikam przycisk "Kopiuj" przy pliku "model.xml"
    I klikam przycisk "Pokaż rozwiązanie"
    I klikam przycisk "Ukryj rozwiązanie"
    I zaznaczam pole "Mam to zrobione"
    I klikam odnośnik "Następny"
    I naciskam klawisze "Tab, Tab, Tab, Enter"
    I naciskam klawisze "x"
    I przewijam kółkiem myszki w dół
    I ekran ma szerokość 390 punktów
    I klikam przycisk "Lista tutoriali"
