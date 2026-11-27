-- ################################################################################################################################ --
-- #											Press T to become a Trolley lolz	 											  # --
-- ################################################################################################################################ --

-- SDL Keycodes
local KEY_T = 116  -- Keycode for T
local trolley_gui_active = false

function on_key_pressed(key, action, player_id)
    if not ml.is_in_race() then return end
    
    -- If they press 'T' and our menu isn't already open
    if key == KEY_T and not trolley_gui_active then
        
        -- Start override so the game doesn't process default actions
        ml.start_gui_override()

        -- Replace texts
        ml.set_gui_yes_or_no_text(0, "Do you want to change your boring car with something awesome?")
        ml.set_gui_yes_or_no_text(1, "Yes")
        ml.set_gui_yes_or_no_text(2, "No")

        -- Open the yes/no GUI (id 21)
        ml.open_gui(21)

        trolley_gui_active = true
    end
end

function on_gui_response(gui_id, response)
    if not trolley_gui_active then return end
    if gui_id ~= 21 then return end
    
    -- response: -1 = Escape/back, 0 = Yes, 1 = No
    if response == -1 or response == 1 then
        -- Just close the GUI
        ml.play_2d_sound(29, 100, 44100)
        ml.close_gui()
        ml.stop_gui_override()
        trolley_gui_active = false
        return
    end

    if response == 0 then
        -- Yes: close GUI, change player car to model 28, refresh player car
        ml.play_2d_sound(30, 100, 44100) -- Playe the GUI confirm sound
        ml.close_gui()
        
        ml.set_car_model(0, 28) -- Model 28 is the Trolley!
        ml.refresh_car(0)
        
        ml.stop_gui_override()
        trolley_gui_active = false
        
        ml.show_flashing_message("HAHA! YOU ARE A TROLLEY NOW! ENJOY! LOLZ")
        return
    end
end