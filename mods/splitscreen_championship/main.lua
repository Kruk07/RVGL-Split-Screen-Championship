--@priority 0

local function draw_panel(x, y, w, h, r, g, b, a, thickness)
    thickness = thickness or 1
    ml.draw_rect(x, y, w, h, 12, 18, 28, a or 220)
    ml.draw_rect(x, y, w, thickness * 3, r or 60, g or 170, b or 255, a or 255)
    ml.draw_rect(x, y + h - thickness * 3, w, thickness * 3, r or 60, g or 170, b or 255, a or 255)
    ml.draw_rect(x, y, thickness * 3, h, r or 60, g or 170, b or 255, a or 255)
    ml.draw_rect(x + w - thickness * 3, y, thickness * 3, h, r or 60, g or 170, b or 255, a or 255)
end

-- Samodzielne definicje — nie zależą od innych plików Lua.
SSC_Config = {
    key_setup = -1,
    key_enter = 13,
    key_escape = 27,
    save_path = "splitscreen_championship/save_state.txt",
    read_path = "mods/splitscreen_championship/save_state.txt",
    point_schemes = {
        {name="Klasyczny Re-Volt", points={10,6,4,3,2,1,0,0,0,0,0,0}},
        {name="Rozszerzony (12 aut)", points={15,12,10,8,6,5,4,3,2,1,0,0}},
        {name="Własny", points={10,8,6,5,4,3,2,1,0,0,0,0}},
    },
    custom_track_ids = {},
}

SSC_State = {
    phase="IDLE", cup_name="", tracks={}, race_index=0, laps=3,
    cpu_enabled=true, point_scheme=1, standings={}, car_models={},
    car_controllers={}, race_results={}, setup_cups={}, setup_cup_index=1,
    resume_available=false,
}

local function split_text(text, separator)
    local result = {}
    for item in ((text or "") .. separator):gmatch("(.-)" .. separator) do
        if item ~= "" then table.insert(result, item) end
    end
    return result
end

local function number_list(text)
    local result = {}
    for _, item in ipairs(split_text(text, "|")) do
        table.insert(result, tonumber(item) or 0)
    end
    return result
end

function SSC_State.clear()
    SSC_State.phase="IDLE"; SSC_State.cup_name=""; SSC_State.tracks={}
    SSC_State.race_index=0
    SSC_State.standings={}; SSC_State.race_results={}; SSC_State.resume_available=false
end

function SSC_State.save()
    if SSC_State.phase == "IDLE" then return true end
    local lines={
        "phase="..SSC_State.phase,
        "cup_name="..SSC_State.cup_name,
        "race_index="..tostring(SSC_State.race_index),
        "laps="..tostring(SSC_State.laps),
        "cpu_enabled="..tostring(SSC_State.cpu_enabled),
        "point_scheme="..tostring(SSC_State.point_scheme),
    }
    local tracks={}; for _,id in ipairs(SSC_State.tracks) do table.insert(tracks,tostring(id)) end
    table.insert(lines,"tracks="..table.concat(tracks,"|"))
    local models={}; local controllers={}
    for i,model in ipairs(SSC_State.car_models) do
        table.insert(models,tostring(model)); table.insert(controllers,tostring(SSC_State.car_controllers[i] or 0))
    end
    table.insert(lines,"car_models="..table.concat(models,"|")); table.insert(lines,"car_controllers="..table.concat(controllers,"|"))
    for _,row in ipairs(SSC_State.standings) do
        table.insert(lines,string.format("standing=%d|%s|%d|%d|%d|%d",row.car_id,tostring(row.name):gsub("|","/"),row.points,row.wins,row.last_place,row.controller))
    end
    return ml.write_file(SSC_Config.save_path,table.concat(lines,"\n"),false)
end

function SSC_State.load()
    local text=ml.read_file(SSC_Config.read_path)
    if not text or text=="" then SSC_State.resume_available=false; return false end
    local data={}; local standings={}
    for line in text:gmatch("[^\r\n]+") do
        local key,value=line:match("^([^=]+)=?(.*)$")
        if key=="standing" then
            local a=split_text(value,"|")
            if #a>=6 then table.insert(standings,{car_id=tonumber(a[1]) or 0,name=a[2],points=tonumber(a[3]) or 0,wins=tonumber(a[4]) or 0,last_place=tonumber(a[5]) or 99,controller=tonumber(a[6]) or 0}) end
        elseif key then data[key]=value end
    end
    SSC_State.phase=data.phase or "IDLE"; SSC_State.cup_name=data.cup_name or ""
    SSC_State.race_index=tonumber(data.race_index) or 0; SSC_State.laps=tonumber(data.laps) or 3
    SSC_State.cpu_enabled=data.cpu_enabled=="true"; SSC_State.point_scheme=tonumber(data.point_scheme) or 1
    SSC_State.tracks=number_list(data.tracks); SSC_State.car_models=number_list(data.car_models)
    SSC_State.car_controllers=number_list(data.car_controllers); SSC_State.standings=standings
    SSC_State.resume_available=SSC_State.phase~="IDLE" and #SSC_State.tracks>0
    return SSC_State.resume_available
end

function SSC_State.delete_save() ml.write_file(SSC_Config.save_path,"",false) end

local function normalize(text)
    if not text then return "" end
    text=string.lower(text)
    return text:gsub("ą","a"):gsub("ć","c"):gsub("ę","e"):gsub("ł","l"):gsub("ń","n"):gsub("ó","o"):gsub("ś","s"):gsub("ź","z"):gsub("ż","z")
end

function SSC_Config.find_existing_cups()
    local cups={}; local count=ml.get_total_championships_count() or 0
    for i=0,count-1 do
        local name=ml.get_championship_name(i)
        if name then
            local norm=normalize(name); local is_preferred=norm:find("bronze",1,true) or norm:find("silver",1,true) or norm:find("gold",1,true) or norm:find("platinum",1,true)
            if is_preferred then
                local tracks={}; local stages=ml.get_championship_stage_count(i) or 0
                for stage=0,stages-1 do
                    local info=ml.get_championship_stage_info(i,stage)
                    if info and info.level_id then table.insert(tracks,info.level_id) end
                end
                if #tracks>0 then table.insert(cups,{name=name,tracks=tracks}) end
            end
        end
    end
    if #cups==0 then
        for i=0,count-1 do
            local name=ml.get_championship_name(i)
            if name then
                local tracks={}; local stages=ml.get_championship_stage_count(i) or 0
                for stage=0,stages-1 do
                    local info=ml.get_championship_stage_info(i,stage)
                    if info and info.level_id then table.insert(tracks,info.level_id) end
                end
                if #tracks>0 then table.insert(cups,{name=name,tracks=tracks}) end
            end
        end
    end
    table.insert(cups,{name="Własna kolejka",tracks=SSC_Config.custom_track_ids})
    return cups
end

function SSC_Config.find_normal_tracks()
    local tracks={}; local count=ml.get_total_levels_count() or 0
    for i=0,count-1 do
        local kind=ml.get_level_type(i)
        if kind==0 or kind==4 then table.insert(tracks,i) end
    end
    return tracks
end

SSC_UI={}
local setup_visible = false
local setup_field = 0
local setup_player_models = {0, 1, 27, -1}
local setup_player_names = {"Gracz 1", "Gracz 2", "Gracz 3", "Gracz 4"}
local setup_selected_tracks = {}
local normal_track_list = {}
local setup_track_cursor = 0
local trackMode=false

local function model_name(model_id)
    if model_id and model_id >= 0 then
        return ml.get_car_name_from_model(model_id) or ("Samochod " .. tostring(model_id))
    end
    return "Losowy"
end

local function track_name_setup(level_id)
    return ml.get_level_name(level_id) or ("Tor " .. tostring(level_id))
end

local function box(x,y,w,h)
    ml.draw_rect(x,y,w,h,12,18,28,220); ml.draw_rect(x,y,w,3,60,170,255,255)
end

function SSC_UI.setup()
    local sw,sh=ml.get_screen_size(); local w,h=920,700; local x,y=(sw-w)/2,(sh-h)/2
    box(x,y,w,h)

    if not SSC_State.setup_cups or #SSC_State.setup_cups == 0 then SSC_State.setup_cups=SSC_Config.find_existing_cups() end
    if #normal_track_list==0 then normal_track_list=SSC_Config.find_normal_tracks() end
    if #setup_selected_tracks==0 then
        local cup=SSC_State.setup_cups[SSC_State.setup_cup_index]
        if cup and cup.tracks then for _,id in ipairs(cup.tracks) do table.insert(setup_selected_tracks,id) end end
    end

    local cup=SSC_State.setup_cups[SSC_State.setup_cup_index]
    local scheme=SSC_Config.point_schemes[SSC_State.point_scheme] or SSC_Config.point_schemes[1]

    local function draw_line(tx,ty,text,r,g,b,scale)
        ml.draw_text(tx,ty,text,r,g,b,255,scale or 1)
        ml.draw_game_sprite_text(tx,ty,text,r,g,b,255,scale or 0.82)
    end

    draw_line(x+30,y+25,"KONFIGURATOR WLAsNYCH MISTRZOSTW",255,220,80,1.25)

    local lines={
        "Puchar: "..(cup and cup.name or "Brak"),
        "Okrazania: "..tostring(SSC_State.laps),
        "CPU: "..(SSC_State.cpu_enabled and "TAK" or "NIE"),
        "Punkty: "..scheme.name,
    }
    for i,line in ipairs(lines) do
        local r,g,b=255,255,255
        if (i-1)==setup_field then r,g,b=255,220,80 end
        draw_line(x+30,y+75+(i-1)*42,line,r,g,b,0.95)
    end

    local track_y=y+75
    draw_line(x+450,track_y,"WYBOR TRAS",255,220,80,0.95)
    draw_line(x+450,track_y+36,"Lewo/Prawo: dodaj lub usun",255,255,255,0.72)
    if #normal_track_list>0 then
        local current=normal_track_list[setup_track_cursor+1]
        draw_line(x+450,track_y+72,"Kursor: "..track_name_setup(current),255,255,255,0.72)
    end

    draw_line(x+30,y+260,"WYBRANE TRASY:",255,220,80,0.82)
    for i,id in ipairs(setup_selected_tracks) do
        if i<=7 then
            local r,g,b=255,255,255
            if setup_field==4 and i==setup_track_cursor+1 then r,g,b=255,220,80 end
            draw_line(x+30,y+295+(i-1)*30,i..". "..track_name_setup(id),r,g,b,0.72)
        end
    end

    draw_line(x+450,y+260,"POJAZDY:",255,220,80,0.82)
    for i=1,4 do
        local r,g,b=255,255,255
        if setup_field==(i+4) then r,g,b=255,220,80 end
        draw_line(x+450,y+295+(i-1)*34,"P"..i..": "..model_name(setup_player_models[i]),r,g,b,0.72)
    end

    draw_line(x+450,y+440,"NAZWY GRACZY:",255,220,80,0.82)
    for i=1,4 do
        local r,g,b=255,255,255
        if setup_field==(i+8) then r,g,b=255,220,80 end
        draw_line(x+450,y+475+(i-1)*34,"P"..i..": "..setup_player_names[i],r,g,b,0.72)
    end

    local sr,sg,sb=255,255,255
    if setup_field==12 then sr,sg,sb=255,220,80 end
    draw_line(x+450,y+h-55,"Rozpocznij mistrzostwa",sr,sg,sb,0.82)

    draw_line(x+30,y+h-55,"Gora/Dol: pole | Lewo/Prawo: zmiana | Literki: nazwa | Enter: start | Esc: anuluj",170,210,255,0.68)
end

function SSC_UI.standings()
    local sw,sh=ml.get_screen_size(); local w,h=900,620; local x,y=(sw-w)/2,(sh-h)/2
    box(x,y,w,h)
    ml.draw_game_sprite_text(x+30,y+25,"SPLIT-SCREEN CHAMPIONSHIP",255,220,80,255,1.0)
    ml.draw_game_sprite_text(x+30,y+75,"Wynik rundy "..tostring(SSC_State.race_index),255,255,255,255,0.85)
    local sorted={}; for _,row in ipairs(SSC_State.standings) do table.insert(sorted,row) end
    table.sort(sorted,function(a,b)
        if a.points~=b.points then return a.points>b.points end
        if a.wins~=b.wins then return a.wins>b.wins end
        return a.last_place<b.last_place
    end)
    ml.draw_game_sprite_text(x+30,y+125,"Msc   Uczestnik              Punkty  Wygrane  Miejsce",180,210,255,255,0.7)
    for i,row in ipairs(sorted) do
        if i<=12 then ml.draw_game_sprite_text(x+30,y+160+(i-1)*32,string.format("%2d    %-24s %4d     %3d      %3d",i,row.name,row.points,row.wins,row.last_place),255,255,255,255,0.72) end
    end
    if SSC_State.phase=="CHAMPIONSHIP_FINISHED" then
        ml.draw_game_sprite_text(x+30,y+h-75,"Puchar zakonczony! ENTER = powrot",255,220,80,255,0.85)
    else ml.draw_game_sprite_text(x+30,y+h-75,"ENTER = kolejny tor",255,220,80,255,0.85) end
end

function SSC_UI.resume()
    local sw,sh=ml.get_screen_size(); local w,h=720,220; local x,y=(sw-w)/2,(sh-h)/2
    box(x,y,w,h)
    ml.draw_game_sprite_text(x+30,y+35,"Znaleziono przerwany puchar",255,220,80,255,0.95)
    ml.draw_game_sprite_text(x+30,y+90,"ENTER: wznow",255,255,255,255,0.75)
end

local function capture_setup_cars()
    setup_player_models = {}
    setup_player_names = {}
    setup_selected_tracks = {}
    for player_id = 1, 4 do
        local model = ml.get_frontend_selected_carbox(player_id)
        table.insert(setup_player_models, model or -1)
        local name = ml.get_player_name(player_id)
        table.insert(setup_player_names, name and name ~= "" and name or ("Gracz " .. tostring(player_id)))
    end
    local cup = SSC_State.setup_cups[SSC_State.setup_cup_index]
    if cup and cup.tracks then
        for _, id in ipairs(cup.tracks) do table.insert(setup_selected_tracks, id) end
    end
end

local race_processed = false
local race_was_active = false
local resume_prompt = false

local custom_championship_string_id = -1
local custom_championship_button_id = -1
local last_gui_id = -1
local custom_mode_selected = false

local function has_player(controller)
    return controller >= 1 and controller <= 4
end

local function participant_name(car_id, controller)
    if has_player(controller) then
        local name = ml.get_player_name(controller)
        if name and name ~= "" then return name .. " (P" .. controller .. ")" end
    end
    local name = ml.get_car_name(car_id)
    return name or ("Car " .. tostring(car_id))
end

local function ensure_participant(car_id, controller)
    for _, row in ipairs(SSC_State.standings) do
        if row.car_id == car_id then
            row.controller = controller
            row.name = participant_name(car_id, controller)
            return row
        end
    end
    local row = {car_id = car_id, controller = controller, name = participant_name(car_id, controller),
        points = 0, wins = 0, last_place = 99}
    table.insert(SSC_State.standings, row)
    return row
end

local function capture_cars()
    SSC_State.car_models = {}
    SSC_State.car_controllers = {}
    local count = ml.get_car_count() or 0
    for car_id = 0, count - 1 do
        SSC_State.car_models[car_id + 1] = ml.get_car_model(car_id) or -1
        SSC_State.car_controllers[car_id + 1] = ml.get_car_controller(car_id) or 0
    end
end

local function apply_cars()
    local count = ml.get_car_count() or 0
    for car_id = 0, count - 1 do
        local model = SSC_State.car_models[car_id + 1]
        local controller = SSC_State.car_controllers[car_id + 1]
        if model and model >= 0 then ml.set_car_model(car_id, model) end
        if controller and controller > 0 then ml.set_car_controller(car_id, controller) end
        ml.refresh_car(car_id)
    end
end

local function restore_controllers_only()
    local count = ml.get_car_count() or 0
    for car_id = 0, count - 1 do
        local controller = SSC_State.car_controllers[car_id + 1]
        if controller then ml.set_car_controller(car_id, controller) end
    end
end

local function start_track()
    if SSC_State.race_index >= #SSC_State.tracks then
        SSC_State.phase = "CHAMPIONSHIP_FINISHED"
        race_processed = true
        SSC_State.save()
        return
    end

    local level_id = SSC_State.tracks[SSC_State.race_index + 1]
    if not level_id then return end
    SSC_State.phase = "LOADING_RACE"
    SSC_State.save()

    local player_count = ml.get_racing_player_count() or 1
    if player_count < 1 then player_count = 1 end
    if player_count > 4 then player_count = 4 end

    ml.enable_settings_multiplayer_cpu(SSC_State.cpu_enabled)
    ml.enable_settings_pickups(true)
    ml.set_settings_laps(SSC_State.laps)

    local total_cars = SSC_State.cpu_enabled and 12 or player_count
    ml.set_settings_cars(total_cars)

    local options = {
        level_id = level_id,
        game_mode = 15,
        laps = SSC_State.laps,
        cars = total_cars,
        pickups = true,
        car_model_id_list = {},
    }

    for i = 1, player_count do
        table.insert(options.car_model_id_list, setup_player_models[i] or -1)
    end
    if SSC_State.cpu_enabled then
        for i = player_count + 1, total_cars do
            table.insert(options.car_model_id_list, -1)
        end
    end

    ml.start_race(options)
end

local function process_finish()
    if race_processed then return end
    race_processed = true

    local scheme = SSC_Config.point_schemes[SSC_State.point_scheme].points
    local count = ml.get_car_count() or 0
    local human_ids = {}

    for car_id = 0, count - 1 do
        local controller = ml.get_car_controller(car_id) or 0
        if has_player(controller) then table.insert(human_ids, car_id)
        elseif SSC_State.cpu_enabled and controller == 5 then table.insert(human_ids, car_id) end
    end

    for _, car_id in ipairs(human_ids) do
        local controller = ml.get_car_controller(car_id) or 0
        local rank = ml.get_car_ranking_position(car_id)
        if rank then
            local row = ensure_participant(car_id, controller)
            row.last_place = rank
            local pts = scheme[rank] or 0
            row.points = row.points + pts
            if rank == 1 then row.wins = row.wins + 1 end
        end
    end

    SSC_State.race_index = SSC_State.race_index + 1
    SSC_State.race_results = {}
    for _, row in ipairs(SSC_State.standings) do
        table.insert(SSC_State.race_results, {car_id=row.car_id, name=row.name, points=row.points,
            wins=row.wins, last_place=row.last_place})
    end

    if SSC_State.race_index >= #SSC_State.tracks then
        SSC_State.phase = "CHAMPIONSHIP_FINISHED"
    else
        SSC_State.phase = "POST_RACE_STANDINGS"
    end
    SSC_State.save()
end

local function begin_championship()
    local cup = SSC_State.setup_cups[SSC_State.setup_cup_index]
    if not cup then return end

    SSC_State.clear()
    SSC_State.cup_name = cup.name
    SSC_State.tracks = {}
    for _, id in ipairs(setup_selected_tracks) do table.insert(SSC_State.tracks, id) end
    if #SSC_State.tracks == 0 then
        local normal = SSC_Config.custom_track_ids or {}
        SSC_State.tracks = {}
        for _, id in ipairs(normal) do table.insert(SSC_State.tracks, id) end
    end
    if #SSC_State.tracks == 0 then
        local normal = SSC_Config.find_normal_tracks()
        SSC_State.tracks = {normal[1], normal[2], normal[3]}
        for i = #SSC_State.tracks, 1, -1 do if not SSC_State.tracks[i] then table.remove(SSC_State.tracks, i) end end
    end
    if #SSC_State.tracks == 0 then
        ml.announce("Nie znaleziono tras RVGL", 3)
        return
    end

    SSC_State.phase = "LOADING_RACE"
    SSC_State.race_index = 0
    race_processed = false
    setup_visible = false
    resume_prompt = false
    SSC_State.save()
    start_track()
end

function init()
    normal_track_list = SSC_Config.find_normal_tracks()
    capture_setup_cars()
    SSC_State.setup_cups = SSC_Config.find_existing_cups()
    SSC_State.setup_cup_index = 1
    SSC_State.load()
    if SSC_State.resume_available then
        resume_prompt = true
    else
        SSC_State.phase = "IDLE"
    end

    custom_championship_string_id = -1
    ml.log("Split-Screen Championship mod loaded")
end

function on_race_start()
    race_processed = false
    race_was_active = true
    if SSC_State.phase == "LOADING_RACE" or SSC_State.phase == "RACING" then
        SSC_State.phase = "RACING"
        ml.set_timeout(100, function()
            if SSC_State.phase == "RACING" then
                if #SSC_State.car_models == 0 then capture_cars()
                else apply_cars() end
                SSC_State.save()
            end
        end)
        return
    end
    if SSC_State.phase == "SETUP" then return end
end

function on_level_start()
    if SSC_State.phase == "RACING" or SSC_State.phase == "LOADING_RACE" then
        ml.set_timeout(100, function()
            if ml.is_in_race() then
                restore_controllers_only()
                SSC_State.save()
            end
        end)
    end
end

function on_quit()
    if SSC_State.phase ~= "IDLE" then SSC_State.save() end
end

function update(dt)
    if SSC_State.phase == "RACING" and ml.is_in_race() then
        race_was_active = true
        if ml.is_race_finished(true) then process_finish() end
    elseif race_was_active and not ml.is_in_race() then
        race_was_active = false
        if SSC_State.phase == "RACING" then process_finish() end
    end

    if setup_visible then SSC_UI.setup(); return end
    if resume_prompt then SSC_UI.resume(); return end

    local gui_id = ml.get_gui()
    if gui_id ~= last_gui_id then
        last_gui_id = gui_id
        local count = ml.get_current_gui_buttons_count() or 0
        ml.log(string.format("SSC GUI changed: id=%s buttons=%d", tostring(gui_id), count))
    end

    if gui_id == 20 then
        local gx, gy = ml.get_gui_pos()
        local gw, gh = ml.get_gui_size()
        gx = gx or 460
        gy = gy or 220
        gw = gw or 420
        gh = gh or 140
        local y = gy + gh + 55
        if draw_panel then
            if custom_mode_selected then
                draw_panel(gx, y, gw, 58, 230, 194, 0, 230, 1)
            else
                draw_panel(gx, y, gw, 58, 42, 59, 187, 230, 1)
            end
        end
        ml.draw_game_sprite_text(gx + 25, y + 18, "Mistrzostwa", 255, 220, 80, 255, 0.85)
    elseif custom_mode_selected then
        custom_mode_selected = false
    end
end

function on_key_pressed(key, action, player_id)
    ml.log(string.format("SSC key=%d action=%s player=%d", key, tostring(action), player_id))

    if setup_visible then
        if key == SSC_Config.key_escape then
            setup_visible = false
            SSC_State.phase = "IDLE"
            ml.stop_gui_override()
            return
        end
        if key == 1073741906 then
            if setup_field == 4 and SSC_State.setup_cups[SSC_State.setup_cup_index].name == "Własna kolejka" then
                setup_track_cursor = math.max(0, setup_track_cursor - 1)
            else
                setup_field = (setup_field - 1) % 8
            end
            return
        end
        if key == 1073741905 then
            if setup_field == 4 and SSC_State.setup_cups[SSC_State.setup_cup_index].name == "Własna kolejka" then
                setup_track_cursor = math.min(math.max(0, #normal_track_list - 1), setup_track_cursor + 1)
            else
                setup_field = (setup_field + 1) % 8
            end
            return
        end
        if key == 1073741904 or key == 1073741903 then
            if setup_field == 0 then
                local dir = key == 1073741904 and -1 or 1
                SSC_State.setup_cup_index = SSC_State.setup_cup_index + dir
                if SSC_State.setup_cup_index < 1 then SSC_State.setup_cup_index = #SSC_State.setup_cups end
                if SSC_State.setup_cup_index > #SSC_State.setup_cups then SSC_State.setup_cup_index = 1 end
                local cup = SSC_State.setup_cups[SSC_State.setup_cup_index]
                if cup and cup.name == "Własna kolejka" then SSC_Config.custom_track_ids = {} else if cup then SSC_Config.custom_track_ids = cup.tracks or {} end end
            elseif setup_field == 1 then
                SSC_State.laps = math.max(1, SSC_State.laps + (key == 1073741903 and 1 or -1))
            elseif setup_field == 2 then
                SSC_State.cpu_enabled = not SSC_State.cpu_enabled
            elseif setup_field == 3 then
                local dir = key == 1073741903 and 1 or -1
                SSC_State.point_scheme = (SSC_State.point_scheme - 1 + dir) % #SSC_Config.point_schemes + 1
            elseif setup_field == 4 then
                local cup = SSC_State.setup_cups[SSC_State.setup_cup_index]
                if cup and cup.name == "Własna kolejka" then
                    if key == 1073741903 then
                        local id = normal_track_list[setup_track_cursor + 1]
                        if id then table.insert(SSC_Config.custom_track_ids, id) end
                    elseif #SSC_Config.custom_track_ids > 0 then
                        table.remove(SSC_Config.custom_track_ids)
                    end
                end
            elseif setup_field >= 5 then
                local index = setup_field - 4
                local total = ml.get_total_car_models_count() or 1
                local model = setup_player_models[index] or 0
                model = model + (key == 1073741903 and 1 or -1)
                if model >= total then model = 0 elseif model < 0 then model = total - 1 end
                setup_player_models[index] = model
            end
            return
        end
        if key == 67 or key == 99 then SSC_State.cpu_enabled = not SSC_State.cpu_enabled; return end
        if key == SSC_Config.key_enter then
            SSC_State.car_models = {}
            for i=1,#setup_player_models do table.insert(SSC_State.car_models, setup_player_models[i]) end
            begin_championship()
            ml.stop_gui_override()
            return
        end
        return
    end

    if SSC_State.phase == "POST_RACE_STANDINGS" or SSC_State.phase == "CHAMPIONSHIP_FINISHED" then
        if key == SSC_Config.key_enter then
            if SSC_State.phase == "CHAMPIONSHIP_FINISHED" then
                SSC_State.delete_save(); SSC_State.clear()
            else start_track() end
        end
    end

    if not setup_visible and ml.get_gui() == 20 then
        if key == 1073741905 then
            local selected = ml.get_current_gui_selected_response() or 0
            if selected >= 1 then
                custom_mode_selected = true
                ml.set_current_gui_selected_response(-1)
                ml.start_gui_override()
            else
                ml.set_current_gui_selected_response(1)
            end
            return
        elseif key == 1073741906 then
            if custom_mode_selected then
                custom_mode_selected = false
                ml.stop_gui_override()
                ml.set_current_gui_selected_response(1)
                return
            end
        elseif key == SSC_Config.key_enter and custom_mode_selected then
            setup_visible = true
            SSC_State.phase = "SETUP"
            setup_field = 0
            setup_track_cursor = 0
            normal_track_list = SSC_Config.find_normal_tracks()
            SSC_State.setup_cups = SSC_Config.find_existing_cups()
            capture_setup_cars()
            ml.close_gui()
            return
        end
    end
end

-- === Ostateczna wersja Mistrzostw Split-Screen ===
CH = {
    visible=false,
    customSelected=false,
    field=0,
    laps=3,
    cpu=true,
    points=1,
    trackCursor=0,
    tracks={},
    cars={0,1,27,-1},
    names={"Gracz 1","Gracz 2","Gracz 3","Gracz 4"},
    editingName=nil,
    active=false,
    raceIndex=1,
    raceProcessed=false,
    finishPending=false,
    lastLapTimes={},
    postScreen=0,
    raceWasActive=false,
    players={},
    raceResults={},
    trackMode=false,
}
CH_trackList = {}

local CH_pointSchemes = {
    {10,6,4,3,2,1,0,0,0,0,0,0},
    {15,12,10,8,6,5,4,3,2,1,0,0},
    {10,8,6,5,4,3,2,1,0,0,0,0},
}

local function CH_pointsForRank(rank)
    if type(rank) ~= "number" or rank < 1 or rank % 1 ~= 0 then return 0 end
    local scheme = CH_pointSchemes[CH.points] or CH_pointSchemes[1]
    return scheme[rank] or 0
end

local function CH_refreshTrackList()
    CH_trackList = {}
    local count = ml.get_total_levels_count() or 0
    for id = 0, count - 1 do
        local kind = ml.get_level_type(id)
        if kind == 0 or kind == 4 then table.insert(CH_trackList, id) end
    end
end

local function CH_trackName(id)
    return ml.get_level_name(id) or ("Tor " .. tostring(id))
end

local function CH_carName(id)
    if id and id >= 0 then return ml.get_car_name_from_model(id) or ("Samochod " .. tostring(id)) end
    return "Losowy"
end

local function CH_text(x,y,text,r,g,b)
    ml.draw_text(x,y,text,r,g,b,255,1.0)
    ml.draw_game_sprite_text(x,y,text,r,g,b,255,0.82)
end

local function CH_drawOverlay()
    local gx,gy = ml.get_gui_pos()
    local gw,gh = ml.get_gui_size()
    gx=gx or 460; gy=gy or 220; gw=gw or 420; gh=gh or 140
    local x=gx; local y=gy+gh+55
    if draw_panel then draw_panel(x,y,gw,58,CH.customSelected and 230 or 42,CH.customSelected and 194 or 59,CH.customSelected and 0 or 187,230,1) end
    CH_text(x+25,y+18,"Mistrzostwa",255,220,80)
end

local function CH_drawSetup()
    local sw,sh=ml.get_screen_size(); local w,h=920,700; local x,y=(sw-w)/2,(sh-h)/2
    ml.draw_rect(x,y,w,h,12,18,28,235); ml.draw_rect(x,y,w,3,60,170,255,255)
    CH_text(x+30,y+25,"WLASNE MISTRZOSTWA",255,220,80)

    local fields={
        "Okrazenia: "..tostring(CH.laps),
        "CPU: "..(CH.cpu and "TAK" or "NIE"),
        "Punkty: "..({"Klasyczny","Rozszerzony","Wlasny"})[CH.points],
        "Trasy",
    }
    for i,text in ipairs(fields) do
        local r,g,b=255,255,255
        if CH.field==(i-1) then r,g,b=255,220,80 end
        CH_text(x+30,y+80+(i-1)*38,text,r,g,b)
    end

    CH_text(x+450,y+80,"WYBOR TRAS",255,220,80)
    if #CH_trackList>0 then
        CH_text(x+450,y+118,"Kursor: "..CH_trackName(CH_trackList[CH.trackCursor+1]),255,255,255)
        CH_text(x+450,y+150,"Lewo/Prawo: dodaj/usun",255,255,255)
    end
    CH_text(x+450,y+190,"WYBRANE:",255,220,80)
    for i,id in ipairs(CH.tracks) do
        if i<=8 then CH_text(x+450,y+220+(i-1)*30,tostring(i)..". "..CH_trackName(id),255,255,255) end
    end

    CH_text(x+30,y+260,"POJAZDY",255,220,80)
    for i=1,4 do
        local r,g,b=255,255,255
        if CH.field==(i+3) then r,g,b=255,220,80 end
        CH_text(x+30,y+295+(i-1)*34,"P"..i..": "..CH_carName(CH.cars[i]),r,g,b)
    end

    CH_text(x+450,y+460,"NAZWY GRACZY",255,220,80)
    for i=1,4 do
        local r,g,b=255,255,255
        if CH.field==(i+7) then r,g,b=255,220,80 end
        local value=CH.names[i]
        if CH.editingName==i then value=value.."_" end
        CH_text(x+450,y+495+(i-1)*34,"P"..i..": "..value,r,g,b)
    end

    CH_text(x+30,y+h-45,"Gora/Dol: pole | Lewo/Prawo: wartosc | Enter: edytuj/start | Esc: anuluj",170,210,255)
    local sr,sg,sb=255,255,255
    if CH.field==12 then sr,sg,sb=255,220,80 end
    CH_text(x+450,y+h-45,"Rozpocznij mistrzostwa",sr,sg,sb)
end

local function CH_capture()
    CH_refreshTrackList()
    if #CH.tracks==0 then
        CH.tracks={}
        for i=1,math.min(6,#CH_trackList) do table.insert(CH.tracks,CH_trackList[i]) end
    end
    for i=1,4 do
        CH.cars[i]=ml.get_frontend_selected_carbox(i) or CH.cars[i]
        local name=ml.get_player_name(i)
        if name and name~="" then CH.names[i]=name end
    end
end

local function CH_startRace()
    if CH.raceIndex>#CH.tracks then CH.postScreen=3; CH.active=false; return end
    CH.raceProcessed=false
    CH.finishPending=false
    CH.lastLapTimes={}
    local levelId=CH.tracks[CH.raceIndex]
    local playerCount=ml.get_racing_player_count() or 1
    if playerCount<1 then playerCount=1 elseif playerCount>4 then playerCount=4 end
    local carCount=CH.cpu and math.max(12,playerCount) or playerCount

    ml.set_settings_laps(CH.laps)
    ml.enable_settings_multiplayer_cpu(CH.cpu)
    ml.set_settings_cars(carCount)
    for i=1,playerCount do ml.set_player_name(i,CH.names[i]) end

    ml.start_race({level_id=levelId,game_mode=15,laps=CH.laps,cars=carCount,pickups=true,car_model_id_list=CH.cars})
end

local function CH_processFinish()
    if CH.raceProcessed then return end
    CH.raceProcessed=true
    CH.raceResults={}

    local count=ml.get_car_count() or 0
    local finishers={}
    for carId=0,count-1 do
        local crossingTime=CH.lastLapTimes[carId]
        if type(crossingTime)=="number" then
            table.insert(finishers,{carId=carId,time=crossingTime})
        end
    end

    local ranks={}
    local rankSource="ranking_fallback"
    if count>0 and #finishers==count then
        table.sort(finishers,function(a,b)
            if a.time~=b.time then return a.time<b.time end
            local rankA=ml.get_car_ranking_position(a.carId) or count+1
            local rankB=ml.get_car_ranking_position(b.carId) or count+1
            if rankA~=rankB then return rankA<rankB end
            return a.carId<b.carId
        end)
        for rank,finisher in ipairs(finishers) do ranks[finisher.carId]=rank end
        rankSource="lap_crossing_time"
    else
        ml.log(string.format("[CH score] finish callbacks incomplete: captured=%d total=%d; using ranking API",#finishers,count))
        for carId=0,count-1 do ranks[carId]=ml.get_car_ranking_position(carId) end
    end

    for carId=0,count-1 do
        local controller=ml.get_car_controller(carId) or 0
        local human=false
        if controller>=1 and controller<=4 then human=true elseif CH.cpu and controller==5 then human=true end
        if human then
            local rank=ranks[carId]
            if type(rank)=="number" and rank>=1 and rank<=count and rank%1==0 then
                local name
                if controller>=1 and controller<=4 then name=CH.names[controller] else name=ml.get_car_name(carId) or ("CPU "..tostring(carId)) end
                local points=CH_pointsForRank(rank)
                ml.log(string.format("[CH score] car=%d controller=%d rank=%d source=%s scheme=%d award=%d",carId,controller,rank,rankSource,CH.points,points))
                table.insert(CH.raceResults,{name=name,points=points,rank=rank})
            else
                ml.log(string.format("[CH score] ignored invalid rank: car=%d controller=%d rank=%s",carId,controller,tostring(rank)))
            end
        end
    end

    for _,row in ipairs(CH.raceResults) do
        local found=nil
        for _,overall in ipairs(CH.players) do if overall.name==row.name then found=overall; break end end
        if not found then found={name=row.name,points=0,wins=0,lastPlace=99}; table.insert(CH.players,found) end
        found.points=found.points+row.points
        found.lastPlace=row.rank
        if row.rank==1 then found.wins=found.wins+1 end
    end
    CH.postScreen=1
end

local function CH_drawPostRace()
    local sw,sh=ml.get_screen_size()

    if CH.postScreen==3 then
        if key==13 or key==27 then
            CH.postScreen=0
            CH.active=false
        end
        return
    end

    local w,h=900,620
    local x,y=(sw-w)/2,(sh-h)/2
    ml.draw_rect(x,y,w,h,12,18,28,235)
    ml.draw_rect(x,y,w,3,60,170,255,255)

    if CH.postScreen==1 then
        CH_text(x+30,y+25,"WYNIKI WYSCIGU "..tostring(CH.raceIndex),255,220,80)
        CH_text(x+30,y+75,"GRACZ",180,210,255)
        CH_text(x+500,y+75,"PKT. RUNDY",180,210,255)
        CH_text(x+730,y+75,"MIEJSCE",180,210,255)
        table.sort(CH.raceResults,function(a,b) return a.rank<b.rank end)
        for i,row in ipairs(CH.raceResults) do
            if i<=12 then
                CH_text(x+30,y+115+(i-1)*34,row.name,255,255,255)
                CH_text(x+500,y+115+(i-1)*34,tostring(row.points),255,255,255)
                CH_text(x+730,y+115+(i-1)*34,tostring(row.rank),255,255,255)
            end
        end
        CH_text(x+30,y+h-55,"Enter: klasyfikacja generalna",255,220,80)
    else
        CH_text(x+30,y+25,"KLASYFIKACJA GENERALNA",255,220,80)
        CH_text(x+30,y+75,"GRACZ",180,210,255)
        CH_text(x+430,y+75,"SUMA PKT.",180,210,255)
        CH_text(x+590,y+75,"WYGRANE",180,210,255)
        CH_text(x+755,y+75,"OSTATNIE",180,210,255)
        table.sort(CH.players,function(a,b)
            if a.points~=b.points then return a.points>b.points end
            if a.wins~=b.wins then return a.wins>b.wins end
            return a.lastPlace<b.lastPlace
        end)
        for i,row in ipairs(CH.players) do
            if i<=12 then
                CH_text(x+30,y+115+(i-1)*34,row.name,255,255,255)
                CH_text(x+430,y+115+(i-1)*34,tostring(row.points),255,255,255)
                CH_text(x+590,y+115+(i-1)*34,tostring(row.wins),255,255,255)
                CH_text(x+755,y+115+(i-1)*34,tostring(row.lastPlace),255,255,255)
            end
        end
        CH_text(x+30,y+h-55,CH.raceIndex<#CH.tracks and "Enter: następny wyścig" or "Enter: zobacz wyniki końcowe",255,220,80)
    end
end

function init()
    CH_capture()
    CH.active=false
    ml.log("Split-Screen Championship v2 loaded")
end

function on_race_start()
    if CH.active then
        CH.raceProcessed=false
        CH.finishPending=false
        CH.lastLapTimes={}
        CH.postScreen=0
        CH.raceWasActive=true
    end
end

function on_car_lap_complete(carId,newLap)
    if not CH.active or type(newLap)~="number" then return end
    CH.lastLapTimes[carId]=ml.time_now()
    if newLap>=CH.laps then
        ml.log(string.format("[CH lap] car=%d newLap=%d targetLaps=%d crossing=%.3f",carId,newLap,CH.laps,CH.lastLapTimes[carId]))
    end
end

function update(dt)
    if CH.visible then CH_drawSetup(); return end
    if CH.postScreen==1 or CH.postScreen==2 or CH.postScreen==3 then CH_drawPostRace(); return end
    if ml.get_gui()==20 then CH_drawOverlay() end

    if CH.active and ml.is_in_race() then
        CH.raceWasActive=true
        if ml.is_race_finished(true) and not CH.raceProcessed and not CH.finishPending then
            CH.finishPending=true
            ml.set_timeout(500,function()
                if CH.active and not CH.raceProcessed then CH_processFinish() end
                CH.finishPending=false
            end)
        end
    elseif CH.active and CH.raceWasActive and not ml.is_in_race() then
        CH.raceWasActive=false
        if not CH.raceProcessed and not CH.finishPending then
            CH.finishPending=true
            ml.set_timeout(250,function()
                if CH.active and not CH.raceProcessed then CH_processFinish() end
                CH.finishPending=false
            end)
        end
    end
end

function on_key_pressed(key,action,player_id)
    if CH.editingName then
        if key==13 or key==27 then CH.editingName=nil; return end
        if key==8 then CH.names[CH.editingName]=string.sub(CH.names[CH.editingName],1,-2); return end
        if key>=32 and key<=126 then
            local c=string.char(key)
            if string.len(CH.names[CH.editingName])<16 then CH.names[CH.editingName]=CH.names[CH.editingName]..c end
            return
        end
    end

    if CH.postScreen==1 then
        if key==13 then CH.postScreen=2 end
        return
    end
    if CH.postScreen==2 then
        if key==13 then
            if CH.raceIndex<#CH.tracks then
                CH.raceIndex=CH.raceIndex+1
                CH.postScreen=0
                CH_startRace()
            else
                CH.postScreen=3
                CH.active=false
            end
        end
        return
    end

    if CH.visible then
        if key==27 then
            if CH.trackMode then CH.trackMode=false else CH.visible=false; CH.editingName=nil end
            return
        end

        if CH.trackMode then
            if key==1073741906 or key==1073741905 then
                local dir=(key==1073741905 and 1 or -1)
                if #CH_trackList>0 then
                    CH.trackCursor=((CH.trackCursor+dir)%#CH_trackList)
                    if CH.trackCursor<0 then CH.trackCursor=#CH_trackList-1 end
                end
            elseif key==1073741903 then
                if #CH_trackList>0 then table.insert(CH.tracks,CH_trackList[CH.trackCursor+1]) end
            elseif key==1073741904 then
                if #CH.tracks>0 then table.remove(CH.tracks) end
            elseif key==13 then
                CH.trackMode=false
            end
            return
        end

        if key==1073741906 then CH.field=(CH.field-1)%13; return end
        if key==1073741905 then CH.field=(CH.field+1)%13; return end

        if key==1073741904 or key==1073741903 then
            local dir=(key==1073741903 and 1 or -1)
            if CH.field==0 then CH.laps=math.max(1,CH.laps+dir)
            elseif CH.field==1 then CH.cpu=not CH.cpu
            elseif CH.field==2 then CH.points=((CH.points-1+dir)%3)+1
            elseif CH.field>=4 and CH.field<=7 then
                local i=CH.field-3
                local total=ml.get_total_car_models_count() or 1
                local model=(CH.cars[i] or 0)+dir
                if model<0 then model=total-1 elseif model>=total then model=0 end
                CH.cars[i]=model
            end
            return
        end

        if key==13 then
            if CH.field==3 then
                CH.trackMode=true
            elseif CH.field>=8 and CH.field<=11 then
                CH.editingName=CH.field-7
            elseif CH.field==12 then
                if #CH.tracks==0 then CH_capture() end
                CH.visible=false
                CH.active=true
                CH.raceIndex=1
                CH.players={}
                CH.raceResults={}
                CH.postScreen=0
                CH_startRace()
            end
            return
        end
    end

    if ml.get_gui()==20 then
        if key==1073741905 then CH.customSelected=true; return
        elseif key==1073741906 then CH.customSelected=false; return
        elseif key==13 and CH.customSelected then CH_capture(); CH.visible=true; CH.customSelected=false; return end
    end
end