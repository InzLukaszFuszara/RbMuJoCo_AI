# language: pl
Funkcja: Tutoriale średnio zaawansowane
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
      | język | tytuł                              |
      | PL    | Własny regulator w Ruby            |
      | PL    | Dynamika odwrotna                  |
      | PL    | Kinematyka odwrotna                |
      | PL    | Lidar, czyli pomiar promieniami    |
      | PL    | Model budowany w Ruby              |
      | PL    | Robot z gotowych części            |
      | PL    | Zapis stanu i warianty przyszłości |
      | PL    | Lina i krążek                      |
      | PL    | Ciało prowadzone z programu        |

    Przykłady: Po angielsku
      | język | tytuł                                |
      | EN    | Your own controller in Ruby          |
      | EN    | Inverse dynamics                     |
      | EN    | Inverse kinematics                   |
      | EN    | Lidar, or measuring with rays        |
      | EN    | A model built in Ruby                |
      | EN    | A robot from ready-made parts        |
      | EN    | Saved state and alternative futures  |
      | EN    | Rope and pulley                      |
      | EN    | A body guided by the program         |

    @filament
    Przykłady: Rysowanie przez Vulkan
      | język | tytuł                                |
      | PL    | Obraz sceny w pliku PNG              |
      | EN    | A picture of the scene in a PNG file |
