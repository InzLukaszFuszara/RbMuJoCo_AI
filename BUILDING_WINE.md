# Budowanie i instalacja w Wine

Instrukcja uruchamia gem w Ruby dla Windows pod Wine 9.0 na Ubuntu 24.04 (x86_64). Polecenia zostały sprawdzone.
Wykonuj je po kolei w jednym terminalu. Możesz zacząć w dowolnym katalogu. Kompilacja Ruby trwa kilka minut.

Gotowy RubyInstaller 3.3 kończy pracę w Wine 9.0 komunikatem `unexpected ucrtbase.dll`, bo Ruby wymaga oryginalnej
biblioteki `ucrtbase.dll` z Windows. Dlatego kroki 2 i 3 budują Ruby, które korzysta z `msvcrt.dll`.

## Co działa

| Część | Stan w Wine |
|---|---|
| Symulacja, matematyka, `mjSpec`, pluginy, symulacja wsadowa, callbacki | Testy przechodzą |
| Funkcje `mjr_*` i `mjui_*` | Niesprawdzone, testy wymagają OSMesa i są pomijane |
| Funkcje `mjrf_*` (Filament) | Nie działają: biblioteka dla Windows z PyPI nie zawiera Vulkan, a OpenGL kończy się awarią |
| Przeglądarka z `examples/` | Nie działa, bo korzysta z Vulkan |

## 1. Programy

```sh
sudo apt-get update
sudo apt-get install -y wine wine64 gcc-mingw-w64-x86-64-posix g++-mingw-w64-x86-64-posix \
  build-essential ruby ruby-dev python3-pip unzip curl xz-utils
```

## 2. Ruby dla Windows

Ruby na Linuksie z kroku 1 pomaga zbudować Ruby dla Windows.

```sh
export WINE_HOME="$HOME/mujoco-wine"
export HOST=x86_64-w64-mingw32
mkdir -p "$WINE_HOME/zrodla" "$WINE_HOME/ruby-build"
curl -fL http://archive.ubuntu.com/ubuntu/pool/main/r/ruby3.2/ruby3.2_3.2.3.orig.tar.xz | tar xJ -C "$WINE_HOME/zrodla"
(cd "$WINE_HOME/ruby-build" &&
  ../zrodla/ruby-3.2.3/configure --host=$HOST --build=x86_64-linux-gnu --prefix=/ --enable-shared \
    --disable-install-doc --with-baseruby="$(command -v ruby)" CC=$HOST-gcc-posix CXX=$HOST-g++-posix &&
  make -j"$(nproc)" && make install DESTDIR="$WINE_HOME/ruby")
for plik in libwinpthread-1.dll libgcc_s_seh-1.dll libssp-0.dll; do
  cp "$($HOST-gcc-posix -print-file-name=$plik)" "$WINE_HOME/ruby/bin/"
done
```

## 3. Gem ffi dla Windows

Gem `ffi` ma część w C, więc trzeba ją skompilować dla tego Ruby. Najpierw powstaje `libffi`, potem `ffi_c.so`,
a na końcu gotowy gem.

```sh
(cd "$WINE_HOME/zrodla" && gem fetch ffi -v 1.17.4 --platform ruby && gem unpack ffi-1.17.4.gem)
export FFI="$WINE_HOME/zrodla/ffi-1.17.4"
mkdir -p "$WINE_HOME/libffi-build" "$WINE_HOME/ffi-build"
(cd "$WINE_HOME/libffi-build" &&
  sh "$FFI/ext/ffi_c/libffi/configure" --host=$HOST CC=$HOST-gcc-posix --disable-dependency-tracking \
    --disable-shared --disable-docs --prefix="$WINE_HOME/libffi" && make -j"$(nproc)" install)
(cd "$WINE_HOME/ffi-build" &&
  ruby --disable=gems -r"$WINE_HOME/ruby-build/x64-mingw32-fake.rb" "$FFI/ext/ffi_c/extconf.rb" \
    --enable-system-libffi --with-opt-dir="$WINE_HOME/libffi" &&
  make -j"$(nproc)" TARGET_SO_DIR= ffi_c.so && $HOST-strip -o "$FFI/lib/ffi_c.so" ffi_c.so)
(cd "$FFI" && ruby -rrubygems/package -e '
  spec = Gem::Package.new("../ffi-1.17.4.gem").spec
  spec.extensions = []
  spec.platform = "x64-mingw32"
  spec.files = Dir["lib/**/*", "LICENSE*", "COPYING"].select { |file| File.file?(file) }
  Gem::Package.build(spec)')
```

## 4. Biblioteki MuJoCo dla Windows

```sh
mkdir -p "$WINE_HOME/pobrane"
pip download mujoco-core==4.2.0 --no-deps --only-binary=:all: --platform win_amd64 --python-version 313 \
  -d "$WINE_HOME/pobrane"
unzip -qo "$WINE_HOME"/pobrane/mujoco_core-*.whl -d "$WINE_HOME/mujoco"
```

## 5. Instalacja gemu

Gem jest w serwisie [RubyGems](https://rubygems.org/gems/rb_mujoco).
Ruby na Linuksie pobiera go i instaluje razem z `ffi` w Ruby dla Windows.

```sh
(cd "$WINE_HOME/zrodla" && gem fetch rb_mujoco)
gem install --local --force --ignore-dependencies --no-document --platform x64-mingw32 \
  --install-dir "$WINE_HOME/ruby/lib/ruby/gems/3.2.0" "$FFI/ffi-1.17.4-x64-mingw32.gem" \
  "$WINE_HOME"/zrodla/rb_mujoco-*.gem
```

## 6. Uruchomienie

```sh
export WINEPREFIX="$WINE_HOME/prefix" WINEARCH=win64 WINEDEBUG=-all
export WINEPATH="$(winepath -w "$WINE_HOME/ruby/bin")"
export MUJOCO_LIB="$(winepath -w "$WINE_HOME/mujoco/mujoco/mujoco.dll")"
wine ruby.exe -e 'require "rb_mujoco"; puts MuJoCo.mj_version_string'
```

Pierwsze wywołanie tworzy katalog Wine i trwa dłużej. Wynik: `4.2.0`.

## Budowanie gemu ze źródeł

Ten krok zastępuje krok 5. Jest potrzebny do pracy nad gemem i do testów.
Pobierz repozytorium i wejdź do jego katalogu, bo `gem build` szuka pliku `rb_mujoco.gemspec` w bieżącym katalogu.
Jeśli masz już repozytorium, zamiast `git clone` wejdź do jego katalogu i wykonaj `git pull`.

```sh
sudo apt-get install -y git
git clone https://github.com/InzLukaszFuszara/RbMuJoCo_AI.git "$HOME/RbMuJoCo_AI"
cd "$HOME/RbMuJoCo_AI"
gem build rb_mujoco.gemspec -o rb_mujoco.gem
gem install --local --force --ignore-dependencies --no-document --platform x64-mingw32 \
  --install-dir "$WINE_HOME/ruby/lib/ruby/gems/3.2.0" "$FFI/ffi-1.17.4-x64-mingw32.gem" rb_mujoco.gem
```

## Testy

Te polecenia wykonaj w katalogu repozytorium.

```sh
export MUJOCO_PLUGIN_LIB="$(winepath -w "$WINE_HOME/mujoco/mujoco/plugin/actuator.dll")"
export MUJOCO_SDF_LIB="$(winepath -w "$WINE_HOME/mujoco/mujoco/plugin/sdf_plugin.dll")"
for test in test/test_*.rb; do wine ruby.exe -Itest "$test"; done
```

Testy `test_opengl.rb` i `test_filament.rb` są pomijane.

## Problemy

| Komunikat | Rozwiązanie |
|---|---|
| `git: command not found` | Wykonaj `sudo apt-get install -y git` i powtórz polecenia od `git clone` |
| `Couldn't find a gemspec file matching 'rb_mujoco.gemspec'` | Terminal nie jest w katalogu repozytorium. Wykonaj `cd "$HOME/RbMuJoCo_AI"` i powtórz polecenie |
| `free(): invalid pointer` zaraz po starcie Wine | Brakuje katalogu `/run/user/<UID>`. Utwórz go: `sudo install -d -m 700 -o "$USER" "/run/user/$(id -u)"` |
| `it looks like wine32 is missing` | Ostrzeżenie bez znaczenia, gem jest 64-bitowy |
| `unexpected ucrtbase.dll` | Uruchomiono RubyInstaller zamiast Ruby z kroku 2 |
| Ruby kończy się bez komunikatu, kod 53 | Brakuje jednej z bibliotek DLL z końca kroku 2 |
