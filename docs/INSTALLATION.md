# Instalacja

## Wymagania

- RVGL Build `23.1030a1` — wersja `win64`.
- RVGL Lua Modloader zainstalowany jako podmiana `SDL2.dll`.
- Tryb Split-Screen RVGL.

## Instalacja Modloadera

Postępuj zgodnie z `HOW_TO_INSTALL_MODLOADER.txt`:

1. Zamknij RVGL.
2. Zrób kopię zapasową oryginalnego `SDL2.dll`.
3. Zainstaluj Modloader zgodnie z instrukcją dostarczoną przez autora.
4. Po uruchomieniu RVGL na ekranie powinien pojawić się komunikat braku lub liczby załadowanych skryptów.

## Instalacja moda

Skopiuj pliki projektu do katalogu instalacyjnego RVGL:

```text
mods/splitscreen_championship/main.lua
```

oraz:

```text
mods/custom_gui_utility.lua
mods/images/spruwire_white.png
```

`main.lua` może znajdować się bezpośrednio w folderze `mods/` albo w folderze `mods/splitscreen_championship/` zgodnie z aktualną wersją modu loadera. Najważniejsze jest, aby plik został widoczny przez skaner `.lua` podczas uruchamiania gry.

## Tryb deweloperski

Uruchom RVGL z parametrem `-dev`. Po zmianie skryptów naciśnij `Ctrl + M`, aby przeładować mody bez ponownego uruchamiania gry.

## Aktualizacja

1. Zamknij RVGL.
2. Zastąp plik `main.lua` nową wersją.
3. Zachowaj plik zapisu, jeśli chcesz kontynuować aktywne mistrzostwa.
4. Uruchom RVGL ponownie lub przeładuj skrypty w trybie deweloperskim.
