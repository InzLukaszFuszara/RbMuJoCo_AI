# Raport z testu wizualnego strony z tutorialami

Scenariusz: `features/wizualny.feature`. Zasady i kategorie: [VISUAL.md](../../VISUAL.md). Data: 2026-12-22.

| Nr | Krok | Kategoria | Co widać |
|---|---|---|---|
| 01 | Otwarcie strony po polsku | INFO | Nagłówek, przycisk „Zacznij od instalacji”, lista kart z numerami i obrazami, aktywny przycisk PL |
| 02 | Kliknięcie EN | INFO | Wszystkie teksty po angielsku, układ bez zmian, aktywny przycisk EN |
| 03 | Kliknięcie PL | INFO | Obraz taki sam jak w kroku 01 |
| 04 | Kliknięcie tutorialu „Zapis wyników i wykres” | INFO | Menu z zaznaczoną pozycją 20, tytuł, krok 1 z plikiem `model.xml` |
| 05 | Kliknięcie „Kopiuj” | INFO | Zmienia się tylko napis przycisku na „Skopiowano” |
| 06 | Kliknięcie „Pokaż rozwiązanie” | INFO | Pod ćwiczeniem pojawia się zamiana kodu, nad nim widać wykres |
| 07 | Kliknięcie „Ukryj rozwiązanie” | INFO | Rozwiązanie znika, przycisk wraca do „Pokaż rozwiązanie” |
| 08 | Zaznaczenie „Mam to zrobione” | INFO | Pole jest zaznaczone, a w menu numer 20 zmienia się w znak ✓ |
| 09 | Kliknięcie „Następny” | INFO | Tutorial „Własny regulator w Ruby”, strona przewinięta na początek |
| 10 | Klawisze Tab, Tab, Tab, Enter | INFO | Tutorial „Lidar”, wybrany z menu samą klawiaturą |
| 11 | Klawisz `x`, który nic nie robi | INFO | Obraz taki sam jak w kroku 10 |
| 12 | Kółko myszki w dół | INFO | Treść przewinięta, nagłówek i menu pozostają na miejscu |
| 13 | Szerokość telefonu | INFO | Jedna kolumna, długie wiersze kodu przewijają się wewnątrz ramki |
| 14 | Kliknięcie „Lista tutoriali” | INFO | Lista rozwija się pod przyciskiem, ukończony tutorial ma znak ✓ |

## Poprawione przed tym raportem

| Kategoria | Wada | Poprawka |
|---|---|---|
| ERROR | Po przejściu do tutorialu strona była pusta, bo nowy Chrome zwraca wynik z `scrollTo` | Efekt w `App.jsx` nie zwraca już tej wartości |
| WARNING | Niezaznaczone pole „Mam to zrobione” było prawie niewidoczne | Ciemniejsza ramka pola |
| WARNING | Napis „Kopiuj” miał za mały kontrast | Kolor zwykłego tekstu |
