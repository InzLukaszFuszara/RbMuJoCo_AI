# Zmiany

## 1.1.0

- Opcjonalna wizualizacja w Ruby on Rails. `bin/rails generate rb_mujoco:install` dodaje helper `mujoco_viewer`,
  który uruchamia model w przeglądarce użytkownika przez WebAssembly. Opis: [RAILS.md](RAILS.md).
- Bez Rails gem działa tak samo jak w wersji 1.0.0 i nie ma nowych zależności.

## 1.0.0

Pierwsze wydanie. Gem udostępnia 100% funkcji MuJoCo 4.2.0 C API i niczego do nich nie dodaje.

- 672 funkcje, struktury, stałe, zmienne globalne i callbacki pod nazwami z [ROADMAP.md](ROADMAP.md).
- Ruby 3.1, 3.2, 3.3, 3.4 i 4.0 na Ubuntu 24.04 (x86_64 i ARM64), macOS 15 (ARM64), Windows i Wine (x86_64).
- 35 tutoriali po polsku i po angielsku: <https://inzlukaszfuszara.github.io/RbMuJoCo_AI/>.
- Instrukcje dla [Linuksa](BUILDING_LINUX.md) i [Wine](BUILDING_WINE.md).

Ograniczenia:

- Biblioteki MuJoCo 4.2.0 instaluje się osobno.
- Renderer Filament (`mjrf_*`) i renderer OpenGL (`mjr_*`, `mjui_*`) są sprawdzone tylko na Linuksie.
