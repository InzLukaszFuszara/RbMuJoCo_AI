# Raport testu wizualnego

Przeglądarka `examples/viewer.rb`, MuJoCo 4.2.0, Filament na Vulkan (programowy sterownik lavapipe), GTK 4.14.
Zrzuty ocenił Claude 22 grudnia 2026 według zasad z [VISUAL.md](../../VISUAL.md).

Wynik: 11 × INFO, 1 × WARNING, 0 × ERROR.

| Krok | Czynność | Kategoria | Opis |
|---|---|---|---|
| [01](screens/01_start.png) | Start | WARNING | Widać podłogę, słupek, wahadło i klocek w kolorach z modelu, stan „Running”. Cienie są zupełnie czarne, bo scena nie ma światła otoczenia. |
| [02](screens/02_click_pause.png) | Kliknięcie „Pause” | INFO | Stan „Paused”, przycisk zmienił się na „Run”, kamera bez zmian. |
| [03](screens/03_left_drag_rotates.png) | Przeciągnięcie lewym przyciskiem | INFO | Kamera obróciła się wokół sceny, czas stoi. |
| [04](screens/04_right_drag_moves.png) | Przeciągnięcie prawym przyciskiem | INFO | Widok przesunął się bez zmiany kierunku patrzenia, czas stoi. |
| [05](screens/05_wheel_up_zooms_in.png) | Kółko w górę, 3 razy | INFO | Kamera jest bliżej, bryły są większe. |
| [06](screens/06_wheel_down_zooms_out.png) | Kółko w dół, 6 razy | INFO | Kamera jest dalej niż przed przybliżeniem. |
| [07](screens/07_key_right_single_steps.png) | Strzałka w prawo, 5 razy | INFO | Czas wzrósł o 0,17 s, stan nadal „Paused”. |
| [08](screens/08_click_reset.png) | Kliknięcie „Reset” | INFO | Czas 0,00 s, wahadło i klocek wróciły do położenia początkowego, kamera bez zmian. |
| [09](screens/09_key_space_runs.png) | Spacja | INFO | Stan „Running”, klocek spadł na podłogę, wahadło się kołysze. |
| [10](screens/10_key_space_pauses.png) | Spacja | INFO | Stan „Paused”, przycisk „Run”. |
| [11](screens/11_key_r_resets.png) | Klawisz R | INFO | Czas 0,00 s, położenie początkowe. |
| [12](screens/12_unknown_key_is_ignored.png) | Klawisz X, bez przypisanej funkcji | INFO | Obraz taki sam jak w kroku 11. |

W pierwszym przebiegu bok klocka i brzegi kuli były prześwietlone na biało. Pomogły materiały PBR
(`metallic = 0`, `roughness = 0.7`) i przebieg został powtórzony.
