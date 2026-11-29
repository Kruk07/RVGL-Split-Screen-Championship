# Instalacja

## Wymagania

- RVGL Build `23.1030a1` — wersja `win64`.
- [RVGL Lua Modloader](https://www.revoltworld.net/dl/rvgl-lua-modloader/) zainstalowany przed modem.
- Tryb Split-Screen RVGL.

## Wymagany Modloader

Pobierz Modloader ze strony [RVGL Lua Modloader na Re-Volt World](https://www.revoltworld.net/dl/rvgl-lua-modloader/) i zainstaluj go, postępując zgodnie z instrukcją dołączoną do jego pobrania. Modloader jest osobnym wymaganiem. Jego pliki nie są częścią tego repozytorium.

## Instalacja moda

Po zainstalowaniu Modloadera skopiuj skrypt do katalogu instalacyjnego RVGL:

```text
main.lua
```

Źródłowy plik `main.lua` znajduje się w `mods/splitscreen_championship/`. Umieść jego kopię bezpośrednio w folderze `mods/` gry, tak aby skaner Modloadera wykrył skrypt.

## Tryb deweloperski

Uruchom RVGL z parametrem `-dev`. Po zmianie skryptów naciśnij `Ctrl + M`, aby przeładować mody bez ponownego uruchamiania gry.

## Aktualizacja

1. Zamknij RVGL.
2. Zastąp plik `main.lua` nową wersją.
3. Zachowaj plik zapisu, jeśli chcesz kontynuować aktywne mistrzostwa.
4. Uruchom RVGL ponownie lub przeładuj skrypty w trybie deweloperskim.
