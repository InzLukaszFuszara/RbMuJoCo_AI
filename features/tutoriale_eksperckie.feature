# language: pl
Funkcja: Tutoriale eksperckie
  Użytkownik czyta tutorial na stronie, przepisuje pliki i uruchamia program.
  Wynik ma być taki sam jak na stronie, także po wykonaniu ćwiczenia.

  Szablon scenariusza: Wykonanie tutorialu "<tytuł>"
    Zakładając, że otwieram stronę w języku "<język>"
    I wybieram tutorial "<tytuł>"
    Gdy przepisuję pliki krok po kroku do pustego katalogu
    I uruchamiam program poleceniem z tutorialu
    Wtedy widzę wynik z tutorialu
    Gdy wprowadzam zmianę z rozwiązania ćwiczenia
    I uruchamiam program poleceniem z tutorialu
    Wtedy widzę wynik z rozwiązania ćwiczenia

    Przykłady: Po polsku
      | język | tytuł                               |
      | PL    | Optymalny regulator LQR             |
      | PL    | Tysiące symulacji równolegle        |
      | PL    | Plugin z własną siłą                |
      | PL    | Sterowanie predykcyjne              |
      | PL    | Identyfikacja parametrów z pomiarów |

    Przykłady: Po angielsku
      | język | tytuł                                    |
      | EN    | Optimal LQR controller                   |
      | EN    | Thousands of simulations in parallel     |
      | EN    | A plugin with your own force             |
      | EN    | Predictive control                       |
      | EN    | Identifying parameters from measurements |
