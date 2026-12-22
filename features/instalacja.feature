# language: pl
@instalacja
Funkcja: Instalacja według pierwszego tutorialu
  Scenariusz pobiera biblioteki MuJoCo z internetu (około 250 MB), dlatego uruchamia go osobne polecenie
  `rake tutorials:install_test`. Polecenia z `sudo` są pomijane, ich programy muszą już być w systemie.

  Szablon scenariusza: Instalacja od zera w pustym katalogu domowym
    Zakładając, że otwieram stronę w języku "<język>"
    I wybieram tutorial "<tytuł>"
    Gdy wykonuję polecenia instalacji w pustym katalogu domowym
    I przepisuję pliki krok po kroku do pustego katalogu
    I uruchamiam program poleceniem z tutorialu
    Wtedy widzę wynik z tutorialu

    Przykłady:
      | język | tytuł                              |
      | PL    | Instalacja i pierwsze uruchomienie |
      | EN    | Installation and first run         |
