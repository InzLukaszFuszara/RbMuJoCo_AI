# Wizualizacja w Ruby on Rails

Gem `rb_mujoco` od wersji 1.1.0 ma opcjonalny widok, który pokazuje model MuJoCo na stronie i uruchamia jego symulację.
Fizykę liczy oficjalne MuJoCo 4.2.0 skompilowane do WebAssembly, a obraz rysuje Three.js. Obie rzeczy dzieją się
w przeglądarce użytkownika, więc serwer nie potrzebuje bibliotek MuJoCo. Kod Ruby działa tylko na serwerze.

## Instalacja

```sh
bundle add rb_mujoco
bin/rails generate rb_mujoco:install
```

Generator dodaje plik `config/initializers/rb_mujoco.rb` i jeden wiersz w `config/routes.rb`. Pliki widoku pozostają
w gemie, więc nie trzeba niczego kopiować ani instalować z npm. Usunięcie: `bin/rails destroy rb_mujoco:install`.

## Użycie

Model z katalogu `public/models` razem z plikami, które wymienia (siatki, tekstury, `include`):

```erb
<%= mujoco_viewer '/models/arm.xml' %>
```

Model przygotowany przez serwer:

```erb
<%= mujoco_viewer xml: @xml, autoplay: false, class: 'arm', style: 'height: 480px' %>
```

| Opcja | Znaczenie |
|---|---|
| `xml:` | Tekst modelu zamiast adresu |
| `base:` | Adres, względem którego szukane są pliki wymienione w `xml:` |
| `autoplay:` | Czy symulacja startuje sama, domyślnie `true` |
| `controls:` | Czy widać przyciski i czas, domyślnie `true` |
| Inne | Atrybuty HTML, na przykład `class:`, `style:`, `id:` |

Lewy przycisk myszki obraca kamerę, prawy ją przesuwa, a kółko przybliża. Gdy widok jest zaznaczony, spacja zatrzymuje
symulację, `R` ją zeruje, a strzałka w prawo wykonuje krok. Napisy są po polsku, gdy strona ma `<html lang="pl">`,
a w innych językach po angielsku.

## Sterowanie z JavaScript

Widok jest elementem `<mujoco-viewer>`. Po zdarzeniu `mujoco:ready` udostępnia moduł, model i stan:

```js
document.addEventListener('mujoco:ready', ({ target: viewer }) => {
  viewer.data.ctrl[0] = 0.5;
  viewer.pause(); // oraz play(), reset() i step()
  viewer.mujoco.mj_forward(viewer.model, viewer.data);
});
```

Zdarzenie `mujoco:error` oznacza, że modelu nie udało się pokazać. Powód widać w miejscu sceny.

## Ograniczenia

- Autorzy MuJoCo oznaczają wersję dla przeglądarek jako wciąż rozwijaną.
- Przeglądarka pobiera przy pierwszym otwarciu około 2 MB, a potem trzyma pliki w pamięci podręcznej.
- Widok nie rysuje obiektów miękkich (`flex`, `skin`), odbić ani mgły.
- MuJoCo dla przeglądarek tworzy funkcje z tekstu. Jeśli aplikacja ma Content Security Policy, dodaj
  `policy.script_src :self, :unsafe_eval`.
- Model z siatkami lub teksturami trzymaj w `public/`. Asset pipeline zmienia nazwy plików, więc model by ich nie znalazł.

## Przykład

Aplikacja w katalogu [examples/rails](examples/rails) działa bez instalacji:

```sh
bundle exec puma examples/rails/config.ru
```

Otwórz <http://localhost:9292>.
