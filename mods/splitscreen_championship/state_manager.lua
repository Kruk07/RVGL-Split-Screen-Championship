--@priority 20
--@require config.lua

SSC_State = {
    phase = "IDLE",
    cup_name = "",
    tracks = {},
    race_index = 0,
    laps = 3,
    cpu_enabled = true,
    point_scheme = 1,
    standings = {},
    car_models = {},
    car_controllers = {},
    race_results = {},
    setup_cups = {},
    setup_cup_index = 1,
    setup_track_index = 1,
    setup_custom_mode = false,
    resume_available = false,
}

local function split(value, separator)
    local result = {}
    for item in (value .. separator):gmatch("(.-)" .. separator) do table.insert(result, item) end
    return result
end

local function number_list(text)
    local result = {}
    for _, item in ipairs(split(text or "", "|")) do
        if item ~= "" then table.insert(result, tonumber(item) or 0) end
    end
    return result
end

function SSC_State.clear()
    SSC_State.phase = "IDLE"
    SSC_State.cup_name = ""
    SSC_State.tracks = {}
    SSC_State.race_index = 0
    SSC_State.laps = 3
    SSC_State.cpu_enabled = true
    SSC_State.point_scheme = 1
    SSC_State.standings = {}
    SSC_State.car_models = {}
    SSC_State.car_controllers = {}
    SSC_State.race_results = {}
    SSC_State.resume_available = false
end

function SSC_State.save()
    if SSC_State.phase == "IDLE" then return true end
    local lines = {
        "phase=" .. SSC_State.phase,
        "cup_name=" .. SSC_State.cup_name,
        "race_index=" .. tostring(SSC_State.race_index),
        "laps=" .. tostring(SSC_State.laps),
        "cpu_enabled=" .. tostring(SSC_State.cpu_enabled),
        "point_scheme=" .. tostring(SSC_State.point_scheme),
    }
    local tracks = {}
    for _, id in ipairs(SSC_State.tracks) do table.insert(tracks, tostring(id)) end
    table.insert(lines, "tracks=" .. table.concat(tracks, "|"))

    local models = {}
    local controllers = {}
    for i, model in ipairs(SSC_State.car_models) do
        table.insert(models, tostring(model))
        table.insert(controllers, tostring(SSC_State.car_controllers[i] or 0))
    end
    table.insert(lines, "car_models=" .. table.concat(models, "|"))
    table.insert(lines, "car_controllers=" .. table.concat(controllers, "|"))

    for _, row in ipairs(SSC_State.standings) do
        table.insert(lines, string.format("standing=%d|%s|%d|%d|%d|%d",
            row.car_id, tostring(row.name):gsub("|", "/"), row.points, row.wins, row.last_place, row.controller))
    end
    return ml.write_file(SSC_Config.save_path, table.concat(lines, "\n"), false)
end

function SSC_State.load()
    local text = ml.read_file(SSC_Config.read_path)
    if not text or text == "" then
        SSC_State.resume_available = false
        return false
    end
    local data = {}
    local standings = {}
    for line in text:gmatch("[^\r\n]+") do
        local key, value = line:match("^([^=]+)=?(.*)$")
        if key == "standing" then
            local a = split(value, "|")
            if #a >= 6 then
                table.insert(standings, {car_id=tonumber(a[1]) or 0, name=a[2], points=tonumber(a[3]) or 0,
                    wins=tonumber(a[4]) or 0, last_place=tonumber(a[5]) or 99, controller=tonumber(a[6]) or 0})
            end
        elseif key then data[key] = value end
    end
    if not data.phase then return false end
    SSC_State.phase = data.phase
    SSC_State.cup_name = data.cup_name or ""
    SSC_State.race_index = tonumber(data.race_index) or 0
    SSC_State.laps = tonumber(data.laps) or 3
    SSC_State.cpu_enabled = data.cpu_enabled == "true"
    SSC_State.point_scheme = tonumber(data.point_scheme) or 1
    SSC_State.tracks = number_list(data.tracks)
    SSC_State.car_models = number_list(data.car_models)
    SSC_State.car_controllers = number_list(data.car_controllers)
    SSC_State.standings = standings
    SSC_State.resume_available = data.phase ~= "IDLE" and #SSC_State.tracks > 0
    return SSC_State.resume_available
end

function SSC_State.delete_save()
    ml.write_file(SSC_Config.save_path, "", false)
end
