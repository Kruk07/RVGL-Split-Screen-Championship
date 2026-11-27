# RVGL Split-Screen Championship

Modyfikacja Lua dla **RVGL 23.1030a1 (win64)**, która dodaje wieloetapowe mistrzostwa lokalnego trybu Split-Screen. Zastępuje ograniczenia oryginalnego trybu Championship własną logiką turniejową opartą na serii wyścigów Single Race.

## Funkcje

- Wielu graczy Split-Screen (2–4) oraz opcjonalni rywale CPU.
- Własna kolejka torów i predefiniowane puchary RVGL.
- Konfiguracja liczby okrążeń i włączania CPU.
- Klasyczny, rozszerzony i własny schemat punktowy.
- Ekran wyników rundy i klasyfikacji generalnej.
- Finałowe podium miejsc 1–3.
- Zapis postępu mistrzostw i możliwość wznowienia.
- Edycja nazw graczy i wyboru pojazdów w konfiguratorze.
- Nakładka graficzna dopasowana do interfejsu RVGL.

## Wymagania

- Re-Volt / RVGL Build `23.1030a1` w wersji `win64`.
- RVGL Lua Modloader Xarca.
- Tryb Split-Screen.
- Opcjonalnie `-dev` do przeładowania skryptów klawiszem `Ctrl + M`.

## Instalacja

1. Zainstaluj zgodną wersję RVGL i zrób kopię zapasową `SDL2.dll`.
2. Zainstaluj RVGL Lua Modloader zgodnie z plikiem `HOW_TO_INSTALL_MODLOADER.txt`.
3. Skopiuj plik `mods/splitscreen_championship/main.lua` do folderu `mods/` gry RVGL.
4. Skopiuj `custom_gui_utility.lua` oraz folder `images/` do folderu `mods/`.
5. Uruchom RVGL. Modloader powinien wykryć co najmniej jeden skrypt Lua.

Pełne instrukcje znajdują się w [docs/INSTALLATION.md](docs/INSTALLATION.md).

## Uruchomienie mistrzostw

1. Otwórz **Rozpocznij Wyścig**.
2. Wybierz **Gra Wieloosobowa** i **Podzielony ekran**.
3. Ustaw liczbę graczy i przejdź do ekranu **Rodzaj gry**.
4. Wróć strzałką w dół do pozycji **Mistrzostwa** i naciśnij `Enter`.
5. W konfiguratorze ustaw tor, liczbę okrążeń, CPU, punkty, pojazdy i nazwy graczy.
6. Zaznacz **Rozpocznij mistrzostwa** i potwierdź `Enter`.

Instrukcja sterowania i konfiguracji: [docs/USAGE.md](docs/USAGE.md).

## Struktura projektu

```text
mods/
  splitscreen_championship/
    main.lua
  custom_gui_utility.lua
  images/
    spruwire_white.png
mods/documentation/
  modloader_functions_documentation.txt
docs/
  INSTALLATION.md
  USAGE.md
```

## Dokumentacja API

Lista funkcji i callbacków Modloadera znajduje się w `mods/documentation/modloader_functions_documentation.txt`. Plik `instructions.md` opisuje wymagania projektu i architekturę docelową.

## Ograniczenia

- Tryb sieciowy nie jest obsługiwany.
- Projekt jest zależny od API i pamięci RVGL build `23.1030a1`.
- Błędy mogą występować przy nietypowych ładowaniach poziomów, restartach lub zamknięciu gry w trakcie ładowania.

## Licencja

Brak określonej licencji — przed publicznym udostępnieniem należy ustalić licencję projektu i kodu pochodnego.
