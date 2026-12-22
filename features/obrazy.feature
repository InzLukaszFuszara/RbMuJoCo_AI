# language: pl
Funkcja: Obrazy tworzone przez tutoriale
  Obraz zapisany przez program użytkownika jest taki sam jak obraz pokazany na stronie.

  Szablon scenariusza: Obraz z tutorialu "<tytuł>"
    Zakładając, że otwieram stronę w języku "PL"
    I wybieram tutorial "<tytuł>"
    Gdy przepisuję pliki krok po kroku do pustego katalogu
    I uruchamiam program poleceniem z tutorialu
    Wtedy powstaje obraz pokazany w tutorialu

    Przykłady:
      | tytuł                  |
      | Zapis wyników i wykres |

    @filament
    Przykłady: Rysowanie przez Vulkan
      | tytuł                   |
      | Obraz sceny w pliku PNG |
