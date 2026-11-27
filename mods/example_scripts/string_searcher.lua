-- ################################################################################################################################ --
-- 												Utility script to search for string_ids	 											--
-- ################################################################################################################################ --

-- You can replace this string with any target string you want to search for:
local TARGET_STRING = "really quit?"

-- Maximum number of string IDs to check
local MAX_STRING_IDS = 5000  

-- SDL Keycodes
local KEY_T = 116             -- Keycode for T
local KEY_LCTRL = 1073742048  -- Left Control

function on_key_pressed(key, action, player_id)
    -- We only care if the key just pressed was 'T'
    if key == KEY_T then
        
        -- Check if Left Ctrl is held down
        if ml.is_key_down(KEY_LCTRL) then
            
            ml.log("--- Starting String Search for: '" .. TARGET_STRING .. "' ---")
            local found = false
            local target_lower = string.lower(TARGET_STRING)
            
            for i = 0, MAX_STRING_IDS do
                local s = ml.read_string(i)
                
                if s and s ~= "" then
				
                    -- Convert to lowercase for case-insensitive search
                    local s_lower = string.lower(s)
                    if string.find(s_lower, target_lower, 1, true) then
                        
                        -- Announce success to the screen
                        ml.announce(string.format("{00FF00}Found string at ID %d!{FFFFFF} Check log.", i), 3.0)
                        
                        -- Log the exact ID and the full text that was found
                        ml.log(string.format("MATCH FOUND! ID: %d | Text: '%s'", i, s))
                        
                        found = true
                        break -- Stop searching after the first match
                    end
                end
            end
            
            if not found then
                ml.announce("{FF0000}String not found!", 2.0)
                ml.log("Search finished: No matches found.")
            end
            
        end
    end
end