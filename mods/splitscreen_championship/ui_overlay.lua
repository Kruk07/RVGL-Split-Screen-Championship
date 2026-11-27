--@priority 10
--@require state_manager.lua

SSC_UI = {}

local function box(x, y, w, h)
    ml.draw_rect(x, y, w, h, 12, 18, 28, 220)
    ml.draw_rect(x, y, w, 3, 60, 170, 255, 255)
end

local function track_name(id)
    local name = ml.get_level_name(id)
    return name or ("Tor " .. tostring(id))
end

function SSC_UI.setup()
    local sw, sh = ml.get_screen_size()
    local w, h = 760, 560
    local x, y = (sw - w) / 2, (sh - h) / 2
    box(x, y, w, h)

    ml.draw_game_sprite_text(x + 30, y + 30, "SPLIT-SCREEN CHAMPIONSHIP", 255, 220, 80, 255, 1.1)
    local cup = SSC_State.setup_cups[SSC_State.setup_cup_index]
    ml.draw_game_sprite_text(x + 30, y + 100, "Puchar: " .. (cup and cup.name or "Brak"), 255, 255, 255, 255, 0.9)
    ml.draw_game_sprite_text(x + 30, y + 150, "Okrążenia: " .. tostring(SSC_State.laps), 255, 255, 255, 255, 0.9)
    ml.draw_game_sprite_text(x + 30, y + 200, "CPU: " .. (SSC_State.cpu_enabled and "TAK" or "NIE"), 255, 255, 255, 255, 0.9)
    ml.draw_game_sprite_text(x + 30, y + 250, "Punkty: " .. SSC_Config.point_schemes[SSC_State.point_scheme].name, 255, 255, 255, 255, 0.9)

    ml.draw_game_sprite_text(x + 30, y + 330, "Strzalki: puchar / okrazenia", 170, 210, 255, 255, 0.75)
    ml.draw_game_sprite_text(x + 30, y + 365, "C: CPU  |  P: system punktowy", 170, 210, 255, 255, 0.75)
    ml.draw_game_sprite_text(x + 30, y + 400, "ENTER: start  |  ESC: anuluj", 170, 210, 255, 255, 0.75)

    if cup and cup.tracks and #cup.tracks > 0 then
        ml.draw_game_sprite_text(x + 30, y + 450, "Trasy (" .. #cup.tracks .. "):", 255, 255, 255, 255, 0.75)
        for i, id in ipairs(cup.tracks) do
            if i <= 4 then ml.draw_game_sprite_text(x + 160, y + 445 + i * 26, i .. ". " .. track_name(id), 220, 220, 220, 255, 0.65) end
        end
    end
end

function SSC_UI.standings()
    local sw, sh = ml.get_screen_size()
    local w, h = 900, 620
    local x, y = (sw - w) / 2, (sh - h) / 2
    box(x, y, w, h)

    ml.draw_game_sprite_text(x + 30, y + 25, "SPLIT-SCREEN CHAMPIONSHIP", 255, 220, 80, 255, 1.0)
    ml.draw_game_sprite_text(x + 30, y + 75, "Wynik rundy " .. tostring(SSC_State.race_index), 255, 255, 255, 255, 0.85)

    local sorted = {}
    for _, row in ipairs(SSC_State.standings) do table.insert(sorted, row) end
    table.sort(sorted, function(a, b)
        if a.points ~= b.points then return a.points > b.points end
        if a.wins ~= b.wins then return a.wins > b.wins end
        return a.last_place < b.last_place
    end)

    ml.draw_game_sprite_text(x + 30, y + 125, "Msc   Uczestnik              Punkty  Wygrane  Miejsce", 180, 210, 255, 255, 0.7)
    for i, row in ipairs(sorted) do
        if i <= 12 then
            ml.draw_game_sprite_text(x + 30, y + 160 + (i - 1) * 32,
                string.format("%2d    %-24s %4d     %3d      %3d", i, row.name, row.points, row.wins, row.last_place),
                255, 255, 255, 255, 0.72)
        end
    end

    if SSC_State.phase == "CHAMPIONSHIP_FINISHED" then
        ml.draw_game_sprite_text(x + 30, y + h - 75, "Puchar zakonczony!  ENTER = powrot", 255, 220, 80, 255, 0.85)
    else
        ml.draw_game_sprite_text(x + 30, y + h - 75, "ENTER = kolejny tor", 255, 220, 80, 255, 0.85)
    end
end

function SSC_UI.resume()
    local sw, sh = ml.get_screen_size()
    local w, h = 720, 220
    local x, y = (sw - w) / 2, (sh - h) / 2
    box(x, y, w, h)
    ml.draw_game_sprite_text(x + 30, y + 35, "Znaleziono przerwany puchar", 255, 220, 80, 255, 0.95)
    ml.draw_game_sprite_text(x + 30, y + 90, "ENTER: wznow  |  F8: nowe mistrzostwo", 255, 255, 255, 255, 0.75)
end
