# rb_mujoco

Bindingi [MuJoCo C API](https://mujoco.readthedocs.io/en/stable/APIreference/index.html) dla języka Ruby.
Gem udostępnia wszystkie 672 funkcje MuJoCo 4.2.0 oraz struktury, stałe i callbacki.

## Zgodność

| | Sprawdzone w CI | Niesprawdzone |
|---|---|---|
| Ruby | 3.1, 3.2, 3.3, 3.4, 4.0 | Nowsze wersje. Starszych niż 3.1 gem nie obsługuje. |
| Linux | Ubuntu 24.04 na x86_64 i ARM64 | Inne dystrybucje |
| macOS | macOS 15 na ARM64 (Apple) | Inne wersje, renderery OpenGL i Filament |
| Windows i Wine | x86_64 | Renderery OpenGL i Filament |

Dla systemów 32-bitowych, komputerów Mac z procesorem Intel i Windows na ARM64 nie ma gotowych bibliotek MuJoCo 4.2.0.

## Instalacja

Gem jest w serwisie [RubyGems](https://rubygems.org/gems/rb_mujoco):

```sh
gem install rb_mujoco
```

Gem korzysta z bibliotek MuJoCo 4.2.0, które instaluje się osobno. Całą instalację krok po kroku, a także budowanie
gemu ze źródeł, opisują:

- [BUILDING_LINUX.md](BUILDING_LINUX.md) dla systemu Linux,
- [BUILDING_WINE.md](BUILDING_WINE.md) dla Ruby w wersji Windows pod Wine.

## Użycie

```ruby
require 'rb_mujoco'

error = +''
model = MuJoCo.mj_load_xml('model.xml', nil, error, 1000) or abort error
data = MuJoCo.mj_make_data(model)

MuJoCo.mj_step(model, data) while data.time < 1

puts data.qpos.to_a.inspect
data.ctrl[0] = 0.5 if model.nu.positive?

MuJoCo.mj_delete_data(data)
MuJoCo.mj_delete_model(model)
```

Wyniki, które C zapisuje do tablicy, trafiają do tablicy Ruby:

```ruby
product = [0.0, 0.0, 0.0]
MuJoCo.mju_cross(product, [1, 0, 0], [0, 1, 0])
product # => [0.0, 0.0, 1.0]
```

Callback jest zwykłym blokiem:

```ruby
MuJoCo.mjcb_control = ->(model, data) { data.ctrl[0] = -data.qvel[0] }
```

## Ruby on Rails

Gem ma opcjonalną wizualizację modeli dla Rails, którą włącza się w projekcie jednym poleceniem:

```sh
bin/rails generate rb_mujoco:install
```

```erb
<%= mujoco_viewer '/models/arm.xml' %>
```

Symulacja działa w przeglądarce użytkownika, więc serwer nie potrzebuje bibliotek MuJoCo. Opis: [RAILS.md](RAILS.md).

## Tutoriale

Strona <https://inzlukaszfuszara.github.io/RbMuJoCo_AI/> zawiera 35 tutoriali po polsku i po angielsku:
20 podstawowych, 10 średnio zaawansowanych i 5 eksperckich. Bez internetu otworzysz ją z pobranego repozytorium,
z pliku [docs/index.html](docs/index.html).

## Przykład z oknem

```sh
bundle exec ruby -Ilib examples/viewer.rb model.xml
```

Lewy przycisk myszki obraca kamerę, prawy ją przesuwa, a kółko przybliża. Spacja zatrzymuje symulację, `R` ją zeruje,
strzałka w prawo wykonuje krok, `Esc` zamyka okno. Przykład rysuje tylko podstawowe bryły.

## Rozwój

```sh
rake test      # testy jednostkowe
rake rubocop   # styl kodu
rake rdoc      # dokumentacja w katalogu doc/
rake coverage  # funkcje C bez testu
rake visual    # zrzuty ekranu przeglądarki
rake web:build # widok dla Rails z katalogu web/ (Node.js 22)
rake tutorials:build        # obrazy i strona z tutorialami (Node.js 22, ImageMagick)
rake tutorials:test         # wykonanie wszystkich tutoriali przez Cucumber (Chrome lub Chromium)
rake tutorials:install_test # instalacja od zera według pierwszego tutorialu
MUJOCO_INCLUDE=/sciezka/do/include rake generate roadmap # po zmianie wersji MuJoCo
```

Zasady projektu opisuje [KNOWLEDGE.md](KNOWLEDGE.md), plan i tabelę nazw [ROADMAP.md](ROADMAP.md),
testy wizualne [VISUAL.md](VISUAL.md),
a zmiany w wersjach [CHANGELOG.md](CHANGELOG.md).

## Licencje

| Część | Licencja |
|---|---|
| Kod: `lib/`, `tools/`, `test/`, `examples/`, `features/`, `tutorials/`, `web/` i pliki konfiguracyjne | [GPL-3.0](LICENSE) |
| Dokumentacja: pliki `*.md`, zrzuty ekranu oraz teksty i obrazy tutoriali | [CC BY-SA 4.0](LICENSE-DOCS) |
| Opisy funkcji i pól w `lib/rb_mujoco/generated/`, przejęte z nagłówków MuJoCo | [Apache-2.0](LICENSES/Apache-2.0.txt), Copyright DeepMind Technologies Limited |

| `mujoco.js` i `mujoco.wasm` w `lib/rb_mujoco/rails/public/`, bez zmian z pakietu [@mujoco/mujoco](https://www.npmjs.com/package/@mujoco/mujoco) | [Apache-2.0](LICENSES/Apache-2.0.txt), Copyright DeepMind Technologies Limited |
| [Three.js](https://threejs.org) wewnątrz `lib/rb_mujoco/rails/public/viewer.js` | [MIT](LICENSES/MIT-three.txt), Copyright Three.js Authors |

Biblioteki MuJoCo dla systemu operacyjnego (licencja Apache-2.0) nie są częścią gemu.
