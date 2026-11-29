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
- [RVGL Lua Modloader](https://www.revoltworld.net/dl/rvgl-lua-modloader/) zainstalowany przed modem.
- Tryb Split-Screen.
- Opcjonalnie `-dev` do przeładowania skryptów klawiszem `Ctrl + M`.

## Instalacja

1. Zainstaluj zgodną wersję RVGL.
2. Pobierz i zainstaluj [RVGL Lua Modloader](https://www.revoltworld.net/dl/rvgl-lua-modloader/) zgodnie z instrukcją dostarczoną na stronie projektu. Modloader jest wymagany i musi działać przed instalacją tego moda.
3. Skopiuj plik `main.lua` z `mods/splitscreen_championship/` bezpośrednio do folderu `mods/` gry RVGL.
4. Uruchom RVGL i upewnij się, że Modloader załadował skrypt.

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
mods/splitscreen_championship/
  main.lua
docs/
  INSTALLATION.md
  USAGE.md
```

Kod używa wyłącznie funkcji udostępnianych przez zainstalowany RVGL Lua Modloader; jego pliki i zasoby nie są dołączane do tego repozytorium.

## Ograniczenia

- Tryb sieciowy nie jest obsługiwany.
- Projekt jest zależny od API i pamięci RVGL build `23.1030a1`.
- Błędy mogą występować przy nietypowych ładowaniach poziomów, restartach lub zamknięciu gry w trakcie ładowania.

## Licencja

Brak określonej licencji — przed publicznym udostępnieniem należy ustalić licencję projektu i kodu pochodnego.
