# Raport z testu wizualnego widoku dla Rails

Scenariusz: `features/rails_wizualny.feature`. Zasady i kategorie: [VISUAL.md](../../../VISUAL.md). Data: 2026-12-23.

| Nr | Krok | Kategoria | Co widać |
|---|---|---|---|
| 01 | Otwarcie zatrzymanego modelu `shapes` | INFO | Podłoga w kratę, wzgórze, elipsoida, sześcian, ostrosłup, walec, kapsuła i ścięgno, cienie, czas 0.000 s |
| 02 | Przeciągnięcie lewym przyciskiem | INFO | Kamera obrócona, widać niebo, czas bez zmian |
| 03 | Przeciągnięcie prawym przyciskiem | INFO | Scena przesunięta w prawo i w górę, kąt bez zmian |
| 04 | Kółko w górę | INFO | Scena bliżej |
| 05 | Kółko w dół | INFO | Scena dalej, obraz jak w kroku 03 |
| 06 | Kliknięcie „Start” | INFO | Bryły opadły, czas płynie, przycisk ma napis „Pauza” |
| 07 | Kliknięcie „Pauza” | INFO | Czas stoi, przycisk ma napis „Start” |
| 08 | Kliknięcie „Zeruj” | INFO | Bryły na początkowych miejscach, czas 0.000 s, kamera bez zmian |
| 09 | Strzałka w prawo | INFO | Jeden krok, czas 0.002 s, ramka pokazuje zaznaczony widok |
| 10 | Spacja | INFO | Symulacja działa, napis „Pauza” |
| 11 | Spacja | INFO | Symulacja stoi, napis „Start” |
| 12 | Klawisz `r` | INFO | Stan początkowy, czas 0.000 s |
| 13 | Klawisz `x`, który nic nie robi | INFO | Obraz taki sam jak w kroku 12 |
| 14 | Szerokość telefonu | INFO | Widok zwęża się z zachowaniem proporcji, przyciski mieszczą się w nim |
| 15 | Model z błędem | INFO | Zamiast sceny komunikat MuJoCo z nazwą elementu i numerem wiersza |

## Poprawione przed tym raportem

Obraz porównano z rendererem OpenGL z MuJoCo dla tego samego modelu i trzech ustawień kamery.

| Kategoria | Wada | Poprawka |
|---|---|---|
| ERROR | Tekstury sześcienne nie pojawiały się na bryłach | Poprawny odczyt tablicy tekstur materiału |
| WARNING | Krata, tekstury i niebo były odwrócone lub w innej skali | Współrzędne liczone tak jak w MuJoCo |
| WARNING | Za silne odblaski i wygładzone krawędzie siatek | Jasność odblasków i normalne jak w MuJoCo |
| WARNING | Czas z dwoma miejscami nie pokazywał pojedynczego kroku | Trzy miejsca po przecinku |
