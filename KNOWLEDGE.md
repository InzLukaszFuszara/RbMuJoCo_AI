# KNOWLEDGE

Zasady projektu `rb_mujoco`. Obowiązują ludzi i AI.

## Zakres

- Gem udostępnia MuJoCo C API w Ruby i nie rozszerza jego funkcjonalności. Jedna funkcja C to jedna metoda Ruby.
- Wersja 1.0 obejmuje 100% funkcji. Listę funkcji, wersje, milestones i tabelę nazw zawiera [ROADMAP.md](ROADMAP.md).
- Gem jest zgodny z MuJoCo 4.2.0 w podwójnej precyzji. Inna wersja MuJoCo wymaga ponownego `rake generate`.
- Wygoda, której nie ma w C (na przykład przeglądarka modeli), trafia do `examples/`, nie do `lib/`.
- Wyjątkiem jest opcjonalny widok dla Ruby on Rails, który na prośbę właściciela jest częścią gemu.
  `require 'rb_mujoco'` go nie ładuje, a Rails nie jest zależnością gemu.

## Budowa

| Miejsce | Rola |
|---|---|
| `tools/` | Generator: czyta nagłówki C i zapisuje pliki Ruby oraz tabele w ROADMAP.md |
| `lib/rb_mujoco/generated/` | Stałe, struktury, funkcje i zmienne globalne. Nie edytować ręcznie |
| `lib/rb_mujoco/type.rb` | Krótki zapis typów C, na przykład `const double*3?` |
| `lib/rb_mujoco/native.rb` | Wywołanie funkcji C, zmienne globalne, wyniki |
| `lib/rb_mujoco/arguments.rb`, `callback.rb` | Zamiana argumentów i bloków Ruby na C |
| `lib/rb_mujoco/struct.rb`, `array_view.rb` | Pola struktur i tablice w pamięci C |
| `lib/rb_mujoco/rails.rb`, `lib/rb_mujoco/rails/`, `lib/generators/` | Opcjonalny widok dla Rails: helper, pliki dla przeglądarki, generator |
| `web/` | Źródła widoku w JavaScript |
| `examples/rails/` | Aplikacja Rails w jednym katalogu, używana też przez testy |
| `examples/viewer.rb` | Przykład w GTK 4, który rysuje przez Vulkan |

`rake generate` po zapisaniu plików sprawdza kompilatorem C rozmiar i położenie każdego pola struktur.

## Licencje i instalacja

- Kod jest na licencji GPL-3.0, a dokumentacja na CC BY-SA 4.0. Opisy z nagłówków MuJoCo pozostają na Apache-2.0.
- Budowanie i instalację opisują [BUILDING_LINUX.md](BUILDING_LINUX.md) i [BUILDING_WINE.md](BUILDING_WINE.md).
  Po zmianie instrukcji trzeba wykonać jej polecenia w pustym katalogu.

## Nazwy

- Funkcje: prefiks z C i dalej `snake_case`, `mj_loadXML` to `MuJoCo.mj_load_xml`. Wyjątki są w `tools/naming.rb`.
- Stałe: wielkie litery, `mjGEOM_BOX` to `MuJoCo::MJGEOM_BOX`.
- Struktury: `mjModel` to `MuJoCo::MjModel`. Pola zachowują nazwy z C, na przykład `data.qpos` i `data.efc_J`.

## Zachowanie, o którym trzeba pamiętać

- Tablica Ruby podana jako wynik musi mieć tyle elementów, ile zapisze funkcja C. Gem sprawdza rozmiar tylko wtedy,
  gdy podaje go nagłówek (na przykład `res[3]`). Za krótka tablica w innych funkcjach uszkodzi pamięć.
- Pamięć zwalnia się jak w C: `mj_delete_data`, `mj_delete_model`, `mj_delete_spec`. Po zwolnieniu nie wolno czytać pól.
- `mju_error` kończy cały proces Ruby, tak jak w C.
- `MjData` nie zna rozmiarów swoich tablic. Obiekt z `mj_make_data` pamięta model, a dla obiektu utworzonego
  z samego adresu trzeba ustawić `data.model = model`.
- Wyjątek w callbacku Ruby pojawia się dopiero po powrocie z funkcji C.
- Pluginy, dostawcy zasobów i callbacki pozostają w pamięci do końca procesu, bo MuJoCo zachowuje ich adresy.
- Biblioteka Filament szuka plików z materiałami w katalogu `assets` obok siebie.

## Kod Ruby

- `rubocop` nie zgłasza uwag. Pliki generowane są z niego wyłączone.
- Kod ma być czytelny i zwięzły: krótkie metody, nazwy, które mówią, co robią, komentarz tylko tam, gdzie wyjaśnia powód.
- Klasy i metody publiczne mają opis rdoc po angielsku. Dokumenty projektu są po polsku.
- Nowy kod ma testy jednostkowe w Minitest.

## Testy

- Testy jednostkowe uruchamia się raz dla nowego kodu. Po błędzie powtarza się tylko test, który nie przeszedł.
- `rake coverage` pokazuje funkcje C, których nie wywołał żaden test. Brak braków jest warunkiem wydania.
- Testy, dla których brakuje bibliotek (OSMesa, Filament, pluginy), są pomijane z podaniem powodu.
- Test wizualny interfejsu opisuje [VISUAL.md](VISUAL.md): jak robić sekwencje zrzutów ekranu po każdym kroku myszki
  i klawiatury oraz jak AI opisuje je w kategoriach INFO, WARNING i ERROR. Obowiązuje przy każdej zmianie w GUI.

## CI

`.github/workflows/ci.yml` uruchamia testy jednostkowe i Cucumber dla Ruby 3.1, 3.2, 3.3, 3.4 i 4.0 w pull requestach
i po zmianach na `main`.

| Środowisko | Ruby, w którym działa gem | Pominięte |
|---|---|---|
| Ubuntu 24.04, x86_64 i ARM64 | Z `ruby/setup-ruby` | Instalacja z pierwszego tutorialu |
| macOS 15, ARM64 | Z `ruby/setup-ruby` | Jak wyżej oraz Filament i OSMesa |
| Windows | Zbudowany przez MSVC | Jak w macOS |
| Wine na Ubuntu 24.04 | Ten sam plik co w Windows | Jak w Windows |

- Windows na ARM64 i Mac z procesorem Intel nie są testowane, bo nie ma dla nich gotowych bibliotek MuJoCo 4.2.0.
- Gotowe wersje MSVC istnieją od Ruby 3.4. Starsze CI kompiluje ze źródeł i trzyma w pamięci podręcznej,
  więc pierwsze uruchomienie trwa dłużej. Po zmianie sposobu kompilacji trzeba zwiększyć numer na końcu `key`.
- W Windows i Wine Cucumber i przeglądarka działają w zwykłym Ruby, a programy z tutoriali w Ruby z MSVC.
  Jego katalog wskazuje zmienna `TUTORIAL_RUBY_DIR`.
- Po zmianie wersji Ruby lub systemów w CI trzeba poprawić opis w `rb_mujoco.gemspec` i tabelę „Zgodność” w `README.md`.
- Kod gemu, testów i tutoriali musi działać w Ruby 3.1. Generator w `tools/` wymaga 3.2.

## Wydanie

1. Numer w `lib/rb_mujoco/version.rb` i opis zmian w [CHANGELOG.md](CHANGELOG.md).
2. `rake coverage` bez braków i zielone CI na `main`.
3. Tag `v<wersja>` i wydanie w GitHub z plikiem gemu.
4. Publikacja: `gem build rb_mujoco.gemspec` i `gem push rb_mujoco-<wersja>.gem`. Wymaga konta na RubyGems z MFA,
   więc robi to właściciel. Opublikowanej wersji nie można podmienić.

## Tutoriale

- Źródłem jest `tutorials/content/<poziom>-<numer>-<nazwa>.yml`: teksty `pl` i `en`, wspólny kod i oczekiwany wynik.
  Kolejne fragmenty tego samego pliku strona dopisuje na końcu, a `exercise` zawiera zamianę `from` na `to`.
- Strona w React i Bootstrap jest w `tutorials/site/`, a zbudowana w `docs/`. Katalog `docs` jest w repozytorium,
  bo publikuje go GitHub Pages i strona ma się otwierać z dysku. Budowanie usuwa z niego wszystkie inne pliki.
  Po każdej zmianie treści lub strony trzeba wykonać `rake tutorials:build`.
- `features/` sprawdza tutoriale przez Cucumber. Test czyta kod ze zbudowanej strony w przeglądarce, zapisuje pliki
  w pustym katalogu, uruchamia podane polecenie i porównuje wynik, a potem powtarza to po zmianie z ćwiczenia.
- Nowy tutorial trzeba dopisać do tabel z przykładami w `features/tutoriale_*.feature`.
- Wyniki w tutorialach nie mogą zależeć od szybkości komputera ani liczby rdzeni. Liczby losowe mają stałe ziarno.

## Renderowanie

- Okna i kontrolki powstają w GTK 4.
- Obraz 3D rysuje Filament (`mjrf_*`) przez Vulkan. Klasyczny renderer `mjr_*` wymaga OpenGL i jest objęty bindingami,
  ale przykłady z niego nie korzystają.

## Widok dla Ruby on Rails

- Opis dla użytkownika jest w [RAILS.md](RAILS.md).
- Po zmianie w `web/` trzeba wykonać `rake web:build`. Zbudowane pliki w `lib/rb_mujoco/rails/public/` są w repozytorium,
  bo trafiają do gemu. `mujoco.js` i `mujoco.wasm` to niezmienione pliki z oficjalnego pakietu npm.
- Wersja `@mujoco/mujoco` w `web/package.json` musi być taka jak `MUJOCO_VERSION` w `Rakefile`. Sprawdza to Cucumber.
- MuJoCo (`mjv_updateScene`) decyduje, co widać, a Three.js to rysuje. Wzorem obrazu jest renderer `mjr_*`.
- Adresy plików zawierają wersję gemu, a przeglądarki trzymają je na stałe. Zmiana plików wymaga nowej wersji gemu.
- Testy: `test/test_rails.rb`, `features/rails.feature` i zrzuty z `features/rails_wizualny.feature`.

## Oszczędzanie tokenów Claude

- Nie czytać plików z `lib/rb_mujoco/generated/` w całości, wyszukiwać w nich pojedyncze nazwy.
- Zmiany wspólne dla wielu funkcji robić w generatorze.
- Ograniczać wyjście poleceń, na przykład `rubocop -f emacs` i `rake test | tail`.
- Zrzuty ekranu oglądać jako jeden montaż, a pojedynczo tylko te, które budzą wątpliwości.
