# VISUAL

Zasady testowania wizualnego interfejsu GUI.

## Przebieg

1. `rake visual` uruchamia przeglądarkę na osobnym ekranie Xvfb i wykonuje scenariusz z `test/visual/scenario.rb`.
2. Jeden krok to jedna czynność myszki lub klawiatury: kliknięcie, przeciągnięcie, obrót kółka albo klawisz.
3. Po każdym kroku powstaje zrzut okna `test/visual/screens/NN_nazwa_kroku.png`. Numer podaje kolejność.
4. AI ogląda zrzuty po kolei i porównuje każdy z poprzednim.
5. AI zapisuje opis w `test/visual/REPORT.md`: krok, kategoria, co widać, co powinno być widać.

Potrzebne programy: `Xvfb`, `openbox`, `xdotool`, ImageMagick, GTK 4 i sterownik Vulkan (wystarczy programowy lavapipe).

Strona z tutorialami ma własny scenariusz `features/wizualny.feature`. Zrzuty po każdym kroku i raport są
w `features/screens/`. Widok dla Rails ma scenariusz `features/rails_wizualny.feature` i katalog
`features/screens/rails/`. Kategorie i zasady są takie same.

## Kategorie

| Kategoria | Kiedy | Co dalej |
|---|---|---|
| INFO | Obraz zgadza się z oczekiwanym skutkiem kroku | Nic |
| WARNING | Krok działa, ale obraz ma wadę: artefakt, zły kontrast, ucięty tekst, opóźnienie | Opisać i zaplanować poprawkę |
| ERROR | Brak skutku kroku, zły skutek, pusty obraz, awaria | Poprawić przed scaleniem i powtórzyć scenariusz |

## Na co patrzeć

- Czy zmieniło się to, co krok miał zmienić, i czy nie zmieniło się nic innego.
- Czy tekst stanu i etykieta przycisku pasują do obrazu.
- Czy scena jest kompletna: podłoga, bryły, cienie, kolory z modelu.
- Czy tekst jest czytelny i mieści się w oknie.

## Zasady

- Nowa czynność w GUI dostaje nowy krok w scenariuszu.
- Scenariusz sprawdza też czynność, która nie powinna mieć skutku.
- Symulacja jest zatrzymana, gdy krok dotyczy kamery, bo wtedy każda różnica pochodzi od tego kroku.
- Zrzuty i raport zapisuje się w repozytorium razem ze zmianą, której dotyczą.
