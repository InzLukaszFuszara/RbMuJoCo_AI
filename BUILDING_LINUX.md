# Budowanie i instalacja w systemie Linux

Instrukcja działa na Ubuntu 24.04 (x86_64 i ARM64) z Ruby 3.1 lub nowszym. Polecenia z kroków 1–5 zostały sprawdzone.
Wykonuj je po kolei w jednym terminalu. Możesz zacząć w dowolnym katalogu.

## 1. Programy

```sh
sudo apt-get update
sudo apt-get install -y ruby ruby-dev build-essential python3-pip unzip
```

Python służy tylko do pobrania bibliotek.

## 2. Biblioteki MuJoCo

Gotowe biblioteki MuJoCo 4.2.0 i nagłówki C są w paczkach `mujoco-core` i `mujoco-studio` w serwisie PyPI.
Paczki `*.whl` to archiwa ZIP.

```sh
export MUJOCO_HOME="$HOME/mujoco-4.2.0"
mkdir -p "$MUJOCO_HOME/pobrane"
pip download mujoco-core==4.2.0 mujoco-studio==4.2.0 --no-deps --only-binary=:all: \
  --platform "manylinux_2_28_$(uname -m)" --python-version 313 -d "$MUJOCO_HOME/pobrane"
for paczka in "$MUJOCO_HOME"/pobrane/*.whl; do unzip -qo "$paczka" -d "$MUJOCO_HOME"; done
```

`uname -m` wybiera paczki dla procesora: `x86_64` lub `aarch64` (ARM64).

## 3. Zmienne środowiskowe

```sh
export MUJOCO_LIB="$MUJOCO_HOME/mujoco/libmujoco.so.4.2.0"
export MUJOCO_FILAMENT_LIB="$MUJOCO_HOME/mujoco/libmujoco_filament.so"
export MUJOCO_INCLUDE="$MUJOCO_HOME/mujoco/include"
export MUJOCO_PLUGIN_LIB="$MUJOCO_HOME/mujoco/plugin/libactuator.so"
export MUJOCO_SDF_LIB="$MUJOCO_HOME/mujoco/plugin/libsdf_plugin.so"
```

Gem potrzebuje tylko `MUJOCO_LIB`, a funkcje `mjrf_*` także `MUJOCO_FILAMENT_LIB`. Pozostałe zmienne służą
do generowania kodu i testów. Aby ustawić je na stałe, dopisz te wiersze razem z `MUJOCO_HOME` do `~/.profile`.

`libmujoco_filament.so` musi leżeć obok katalogu `assets`, w którym są jej materiały.

## 4. Instalacja gemu

Gem jest w serwisie [RubyGems](https://rubygems.org/gems/rb_mujoco).

```sh
gem install --user-install rb_mujoco
```

`gem install` pobiera też zależność `ffi`. Sam gem jest napisany w Ruby i niczego nie kompiluje.

## 5. Sprawdzenie

```sh
ruby -e 'require "rb_mujoco"; puts MuJoCo.mj_version_string'
```

Wynik: `4.2.0`.

## Budowanie gemu ze źródeł

Ten krok zastępuje krok 4. Jest potrzebny do pracy nad gemem, testów i przykładu.
Pobierz repozytorium i wejdź do jego katalogu, bo `gem build` szuka pliku `rb_mujoco.gemspec` w bieżącym katalogu.
Jeśli masz już repozytorium, zamiast `git clone` wejdź do jego katalogu i wykonaj `git pull`.

```sh
sudo apt-get install -y git
git clone https://github.com/InzLukaszFuszara/RbMuJoCo_AI.git "$HOME/RbMuJoCo_AI"
cd "$HOME/RbMuJoCo_AI"
gem build rb_mujoco.gemspec -o rb_mujoco.gem
gem install --user-install rb_mujoco.gem
```

## Testy i przykład

Te polecenia wykonaj w katalogu repozytorium.

```sh
sudo apt-get install -y libgtk-4-dev libgirepository1.0-dev mesa-vulkan-drivers libosmesa6 libegl1 \
  xvfb openbox xdotool imagemagick
bundle install
bundle exec rake test
bundle exec ruby -Ilib examples/viewer.rb
```

Na komputerze bez karty graficznej ustaw przed przykładem `MUJOCO_SOFTWARE_RENDERING=1`.

## Budowanie MuJoCo ze źródeł

Ten krok zastępuje krok 2. Pochodzi z dokumentacji MuJoCo i nie był tu sprawdzany.

```sh
sudo apt-get install -y git cmake g++
git clone --branch 4.2.0 https://github.com/google-deepmind/mujoco.git
cmake -S mujoco -B mujoco/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOME/mujoco-4.2.0"
cmake --build mujoco/build --parallel
cmake --install mujoco/build
```

CMake pobiera zależności z internetu. Bibliotekę Filament włącza opcja `-DMUJOCO_USE_FILAMENT=ON`.
Po instalacji ustaw `MUJOCO_LIB` na plik `libmujoco.so.4.2.0` z katalogu docelowego.

## Problemy

| Komunikat | Rozwiązanie |
|---|---|
| `git: command not found` | Wykonaj `sudo apt-get install -y git` i powtórz polecenia od `git clone` |
| `Couldn't find a gemspec file matching 'rb_mujoco.gemspec'` | Terminal nie jest w katalogu repozytorium. Wykonaj `cd "$HOME/RbMuJoCo_AI"` i powtórz polecenie |
| `cannot open ..., set MUJOCO_LIB` | Zmienna nie wskazuje istniejącego pliku biblioteki |
| `Failed to read filament asset` | Katalog `assets` nie leży obok `libmujoco_filament.so` |
| `Vulkan is not available` | Zainstaluj `mesa-vulkan-drivers` i ustaw `MUJOCO_SOFTWARE_RENDERING=1` |
