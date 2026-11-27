# Split-Screen Championship Mod dla RVGL (Lua)

## 1. Cel projektu
Celem modyfikacji jest umożliwienie rozgrywania wieloetapowych mistrzostw (pucharów) w lokalnym trybie **Split-Screen** w grze *Re-Volt* (silnik **RVGL**). Ponieważ oryginalny tryb *Championship* jest w kodzie gry ograniczony wyłącznie do trybu jednego gracza (Single Player), mod realizuje własną logikę turniejową jako nakładkę na serię pojedynczych wyścigów (*Single Race* na podzielonym ekranie).

---

## 2. Wymagania i środowisko docelowe
* **Silnik gry:** RVGL w wersji **Build 23.1030a1 (win64)** (jedyna wersja wspierana przez modloader).
* **Modloader:** RVGL Lua Modloader (autorstwa Xarca) zainstalowany poprzez podmianę biblioteki `SDL2.dll`.
* **Tryb gry:** Split-Screen (2–4 graczy lokalnie) z opcjonalnym udziałem botów (`Multiplayer CPU` włączone w ustawieniach gry).
* **Tryb deweloperski:** Zalecane uruchamianie gry z parametrem `-dev` w celu przeładowywania skryptów w locie (`Ctrl + M`).

---

## 3. Główne funkcjonalności moda

### 3.1. Konfigurator pucharu (Frontend / Menu)
* **Wybór zestawu tras:** Możliwość wyboru predefiniowanego pucharu (np. *Bronze Cup*, *Silver Cup*, *Gold Cup*, *Platinum Cup*) lub zdefiniowania własnej kolejki tras (w tym tras niestandardowych z folderu `levels/`).
* **Ustawienia wyścigów:** Konfiguracja liczby okrążeń na wyścig oraz włączenie/wyłączenie zliczania punktów dla botów (CPU).
* **System punktacji:** Wybór schematu przyznawania punktów za miejsca na mecie:
  * *Klasyczny Re-Volt:* `10, 6, 4, 3, 2, 1`
  * *Rozszerzony (do 12 aut):* `15, 12, 10, 8, 6, 5, 4, 3, 2, 1, 0, 0`
  * *Własny:* definiowany w pliku konfiguracyjnym.

### 3.2. Zarządzanie przebiegiem mistrzostw (Core Loop)
* **Automatyczna kolejka tras:** Po zakończeniu pojedynczego wyścigu na split-screenie mod przechwytuje moment zakończenia rundy i ładuje kolejną trasę z listy bez konieczności ręcznego powrotu do menu głównego i ponownego wybierania samochodów.
* **Zachowanie wyboru pojazdów:** Utrzymanie przypisanych samochodów graczy oraz botów przez cały czas trwania turnieju.
* **Obsługa powtórek wyścigu (Restart):** Jeśli gracze zdecydują się zrestartować bieżący wyścig w trakcie jego trwania, mod nie nalicza punktów za przerwany przejazd i pozwala powtórzyć rundę.

### 3.3. Zliczanie punktów i klasyfikacja
* **Odczyt pozycji na mecie:** Po przekroczeniu linii mety przez wszystkich graczy skrypt odczytuje z pamięci gry ostateczną kolejność ukończenia wyścigu (dla każdego gracza oraz opcjonalnie dla botów).
* **Obsługa remisów:** W przypadku równej liczby punktów na koniec pucharu decyduje większa liczba wygranych wyścigów (1. miejsc), a w dalszej kolejności lepszy wynik w ostatnim wyścigu.
* **Ekran podsumowania (Overlay HUD):** Po każdym wyścigu mod renderuje na ekranie nakładkę z:
  * wynikami ostatniego wyścigu i przyznanymi punktami,
  * aktualną tabelą generalną mistrzostw,
  * informacją o kolejnym torze i przyciskiem przejścia dalej.

### 3.4. Zapis stanu i odporność na błędy (Persistence)
* **Auto-zapis po każdej rundzie:** Po zakończeniu każdego wyścigu aktualny stan mistrzostw (numer rundy, lista tras, wybrane auta, tabela punktów) jest zapisywany do pliku lokalnego (np. `mods/splitscreen_championship/save_state.json` lub `.txt`).
* **Wznawianie przerwanego pucharu:** W przypadku błędu gry (*crash*) lub zamknięcia aplikacji, mod po ponownym uruchomieniu wykrywa aktywny zapis i pozwala kontynuować mistrzostwa od następnej nieukończonej trasy.

---

## 4. Architektura i struktura plików moda

```text
RVGL/
└── mods/
    └── splitscreen_championship/
        ├── main.lua             # Punkt wejścia, główna pętla klatki (OnFrame/Update)
        ├── config.lua           # Definicje pucharów, systemy punktacji, mapowanie klawiszy
        ├── state_manager.lua    # Zarządzanie stanem turnieju, zapis i odczyt z dysku
        ├── memory_bridge.lua    # Wrapper na funkcje API modloadera (odczyt pozycji, ładowanie tras)
        ├── ui_overlay.lua       # Rysowanie menu wyboru pucharu i tabeli wyników (HUD)
        └── save_state.json      # Generowany automatycznie plik zapisu postępu
```

---

## 5. Maszyna stanów (State Machine)

Mod działa w oparciu o ściśle zdefiniowane stany:
1. **`IDLE`** – Mod nieaktywny (gracze korzystają ze standardowego menu RVGL).
2. **`SETUP`** – Wybór pucharu, tras i zasad przed startem 1. wyścigu.
3. **`LOADING_RACE`** – Wymuszanie załadowania kolejnego toru z kolejki w trybie Split-Screen.
4. **`RACING`** – Aktywny wyścig; skrypt monitoruje status wyścigu i czeka na przekroczenie mety przez graczy.
5. **`POST_RACE_STANDINGS`** – Wyścig zakończony; naliczenie punktów, zapis stanu na dysku, wyświetlenie tabeli wyników i oczekiwanie na potwierdzenie od graczy (np. klawisz `Enter` / przycisk `Start` na padzie).
6. **`CHAMPIONSHIP_FINISHED`** – Rozegrano ostatni tor; wyświetlenie podium finałowego pucharu, podsumowania statystyk i powrót do stanu `IDLE`.

---

## 6. Znane ograniczenia i ryzyka techniczne
* **Brak wsparcia dla sieciowego Multiplayer:** Modloader blokuje tryb sieciowy, dlatego mod działa wyłącznie lokalnie przy jednym komputerze.
* **Zależność od adresów pamięci:** Funkcje odpowiedzialne za wymuszanie ładowania kolejnej mapy oraz odczyt tabeli końcowej muszą zostać precyzyjnie zmapowane pod kompilację `23.1030a1` zgodnie z dokumentacją `modloader_functions_documentation.txt`.
* **Przeładowywanie poziomów:** Wymuszenie zmiany mapy z poziomu skryptu powinno następować dopiero po pełnym zakończeniu procedury mety, aby uniknąć wycieków pamięci lub zawieszenia silnika RVGL.

---

## 7. Plan wdrożenia (Milestones)
1. **Faza 1 (MVP – Rdzeń):** Odczyt pozycji graczy na mecie w trybie Split-Screen, zliczanie punktów w pamięci i wyświetlanie surowej tabeli tekstowej po wyścigu.
2. **Faza 2 (Automatyzacja):** Dodanie automatycznego ładowania kolejnej trasy z zdefiniowanej na sztywno tablicy w kodzie.
3. **Faza 3 (Zapis stanu):** Implementacja zapisu i odczytu pliku `save_state` na wypadek zamknięcia gry.
4. **Faza 4 (Interfejs użytkownika):** Stworzenie menu konfiguracji pucharu w Frontendzie gry (z wykorzystaniem *Custom Gui Utility*) oraz dopracowanie oprawy graficznej tabeli wyników.
