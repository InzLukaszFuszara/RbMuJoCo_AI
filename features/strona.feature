# language: pl
Funkcja: Strona z tutorialami
  Strona działa po otwarciu pliku `tutorials/dist/index.html` z dysku, bez serwera i internetu.

  Szablon scenariusza: Lista tutoriali w języku <język>
    Zakładając, że otwieram stronę w języku "<język>"
    Wtedy na liście jest 20 tutoriali podstawowych, 10 średnio zaawansowanych i 5 eksperckich

    Przykłady:
      | język |
      | PL    |
      | EN    |

  Scenariusz: Zbudowana strona zawiera aktualną treść
    Wtedy każdy tutorial na stronie zgadza się z plikiem źródłowym w obu językach

  Scenariusz: Zmiana języka nie zmienia tutorialu
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "Tarcie na równi pochyłej"
    Gdy zmieniam język na "EN"
    Wtedy widzę tutorial "Friction on a slope"
    Gdy otwieram stronę ponownie
    Wtedy strona jest w języku "en"

  Scenariusz: Kopiowanie kodu
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "Pierwsza symulacja"
    Gdy klikam przycisk "Kopiuj" przy pliku "model.xml"
    Wtedy schowek zawiera kod z pliku "model.xml"

  Scenariusz: Pobranie gotowych plików
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "Robot z gotowych części"
    Wtedy pliki do pobrania są takie same jak przepisane krok po kroku

  Scenariusz: Postęp nauki pozostaje po ponownym otwarciu strony
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "Instalacja i pierwsze uruchomienie"
    Gdy zaznaczam pole "Mam to zrobione"
    I otwieram stronę ponownie
    Wtedy widzę tekst "Ukończone: 1 z 35"
    I widzę tekst "Kontynuuj: Pierwsza symulacja"

  Scenariusz: Przejście przez wszystkie tutoriale przyciskiem "Następny"
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "Instalacja i pierwsze uruchomienie"
    Wtedy przycisk "Następny" prowadzi kolejno przez 35 tutoriali

  Scenariusz: Nieznany adres
    Gdy otwieram adres "#/pl/nie-ma-mnie"
    Wtedy widzę tekst "Nie ma takiego tutorialu."

  Scenariusz: Strona na telefonie
    Zakładając, że ekran ma szerokość 390 punktów
    I otwieram stronę w języku "PL"
    I wybieram tutorial "Czujniki"
    Wtedy strona nie wystaje poza ekran
    Gdy klikam przycisk "Lista tutoriali"
    I wybieram z menu "Energia wahadła"
    Wtedy widzę tutorial "Energia wahadła"
