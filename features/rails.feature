# language: pl
@rails
Funkcja: Wizualizacja w Ruby on Rails
  Przykładowa aplikacja z `examples/rails` pokazuje modele helperem `mujoco_viewer`.
  Fizykę liczy MuJoCo skompilowane do WebAssembly, w przeglądarce użytkownika.

  Scenariusz: Wersja MuJoCo w przeglądarce jest taka sama jak w gemie
    Zakładając, że otwieram w Rails zatrzymany model "pendulum"
    Wtedy przeglądarka używa wersji MuJoCo z pliku Rakefile

  Scenariusz: Symulacja startuje sama
    Zakładając, że otwieram w Rails model "pendulum"
    Wtedy czas symulacji płynie
    I kulka wahadła opada

  Szablon scenariusza: Przeglądarka liczy to samo co gem dla modelu "<model>"
    Zakładając, że otwieram w Rails zatrzymany model "<model>"
    Wtedy po 100 krokach stan jest taki sam jak w Ruby

    Przykłady:
      | model    |
      | pendulum |
      | shapes   |

  Scenariusz: Model zapisany przez serwer
    Zakładając, że otwieram w Rails model z tekstu z 7 kulkami
    Wtedy model ma 7 ruchomych ciał

  Scenariusz: Błąd w modelu
    Zakładając, że otwieram w Rails model "broken"
    Wtedy zamiast sceny widzę komunikat "invalid keyword: 'cube'"

  Scenariusz: Usunięcie i ponowne dodanie widoku, jak przy nawigacji Turbo
    Zakładając, że otwieram w Rails zatrzymany model "pendulum"
    Gdy strona usuwa widok i dodaje go ponownie
    Wtedy po 100 krokach stan jest taki sam jak w Ruby
