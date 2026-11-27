--@priority 30

SSC_Config = {
    key_setup = 1073741889, -- F8
    key_enter = 13,
    key_escape = 27,
    key_up = 1073741906,
    key_down = 1073741905,
    key_left = 1073741904,
    key_right = 1073741903,
    save_path = "splitscreen_championship/save_state.txt",
    read_path = "mods/splitscreen_championship/save_state.txt",
    -- Opcjonalna kolejka dla pucharu „Własna kolejka”; wpisz identyfikatory level_id.
    custom_track_ids = {},

    point_schemes = {
        { name = "Klasyczny Re-Volt", points = {10, 6, 4, 3, 2, 1, 0, 0, 0, 0, 0, 0} },
        { name = "Rozszerzony (12 aut)", points = {15, 12, 10, 8, 6, 5, 4, 3, 2, 1, 0, 0} },
        { name = "Własny (10,8,6,5,4,3,2,1)", points = {10, 8, 6, 5, 4, 3, 2, 1, 0, 0, 0, 0} },
    },
}

function SSC_Config.normalize(text)
    if not text then return "" end
    text = string.lower(text)
    text = text:gsub("ą", "a"):gsub("ć", "c"):gsub("ę", "e"):gsub("ł", "l")
    text = text:gsub("ń", "n"):gsub("ó", "o"):gsub("ś", "s"):gsub("ź", "z"):gsub("ż", "z")
    return text
end

function SSC_Config.find_existing_cups()
    local cups = {}
    local preferred = {"bronze", "silver", "gold", "platinum"}
    local count = ml.get_total_championships_count() or 0
    for i = 0, count - 1 do
        local name = ml.get_championship_name(i)
        if name then
            local norm = SSC_Config.normalize(name)
            for _, wanted in ipairs(preferred) do
                if string.find(norm, wanted, 1, true) then
                    local stages = ml.get_championship_stage_count(i) or 0
                    local tracks = {}
                    for stage = 0, stages - 1 do
                        local info = ml.get_championship_stage_info(i, stage)
                        if info and info.level_id then table.insert(tracks, info.level_id) end
                    end
                    if #tracks > 0 then table.insert(cups, {name = name, tracks = tracks}) end
                end
            end
        end
    end
    if #cups == 0 then
        for i = 0, count - 1 do
            local name = ml.get_championship_name(i)
            if name then
                local stages = ml.get_championship_stage_count(i) or 0
                local tracks = {}
                for stage = 0, stages - 1 do
                    local info = ml.get_championship_stage_info(i, stage)
                    if info and info.level_id then table.insert(tracks, info.level_id) end
                end
                if #tracks > 0 then table.insert(cups, {name = name, tracks = tracks}) end
            end
        end
    end
    if #cups == 0 then
        table.insert(cups, {name = "Własna kolejka", tracks = {}})
    end
    return cups
end

function SSC_Config.find_normal_tracks()
    local tracks = {}
    local count = ml.get_total_levels_count() or 0
    for i = 0, count - 1 do
        local kind = ml.get_level_type(i)
        if kind == 0 or kind == 4 then
            table.insert(tracks, i)
        end
    end
    return tracks
end
