# rb_mujoco

Bindingi [MuJoCo C API](https://mujoco.readthedocs.io/en/stable/APIreference/index.html) dla języka Ruby.
Gem udostępnia wszystkie 672 funkcje MuJoCo 4.2.0 oraz struktury, stałe i callbacki.

## Instalacja

Gem korzysta z biblioteki MuJoCo 4.2.0, którą trzeba pobrać osobno
z [wydań MuJoCo](https://github.com/google-deepmind/mujoco/releases).

```sh
bundle install
export MUJOCO_LIB=/sciezka/do/libmujoco.so.4.2.0
export MUJOCO_FILAMENT_LIB=/sciezka/do/libmujoco_filament.so # tylko dla funkcji mjrf_*
```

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
MUJOCO_INCLUDE=/sciezka/do/include rake generate roadmap # po zmianie wersji MuJoCo
```

Zasady projektu opisuje [KNOWLEDGE.md](KNOWLEDGE.md), plan i tabelę nazw [ROADMAP.md](ROADMAP.md),
a testy wizualne [VISUAL.md](VISUAL.md).

Licencja: Apache-2.0, taka jak MuJoCo.
