-- ################################################################################################################################ --
-- This is a test script that just prints some debug messages. You can press 0 at any time during the game to print a debug message --
-- ################################################################################################################################ --

local KEY_0 = 48            -- Keycode for 0

function init()
	--this is called when the Lua script is being loaded in the memory, exactly once when the game starts
	ml.announce("Hello World!") -- this prints a message in the middle of the screen
	ml.log("Hello World! the game just started.") --  this prints a message in the modloade.log file
end

function update(dt)
	-- this is called continuously each frame
end

function on_level_start()
	--this is called when a level becomes active (when a loading screen ends, and the loaded level starts, this includes frontend too)
	-- local message = string.format("Hello World, %s just finishe loading!", ml.get_current_level_name())
	-- ml.show_flashing_message(message)
	-- ml.announce(message)
	-- ml.log(message)
end

function on_race_start()
	-- this is called each time a race starts (including practice mode, time trial, stunt arena and any other gamemode)
	ml.show_flashing_message("Hello World! a race just started")
	ml.announce("Hello World! a race just started")
	ml.log("Hello World! a race just started")
end

function on_car_lap_complete(car_id, new_lap)
	-- this is called each time a car completes a lap (car_id is the car that completed the lap and new_lap is the lap that just started)
	local message = string.format("%s completed a lap, now starting lap %d", ml.get_car_name(car_id), new_lap)
	ml.show_flashing_message(message)
	ml.announce(message)
	ml.log(message)
end

function on_car_track_zone_change(car_id, old_zone, new_zone, valid_zone)
	-- this is called when a car track zone changes
	-- car_id is the car that is transitioning between track zones
	-- old_zone is the previous zone the car has been (even if invalid)
	-- new_zone is the current zone the car is in now (even if invalid)
	-- valid_zone is the latest valid track zone the car has been (which will be equal to new_zone if the car is driving around the track correctly)

	-- some debug messages that can be used to check how this callback works (uncomment if needed):
	-- local message = string.format("%s moved from zone %d, to zone %d, valid zone is %d", ml.get_car_name(car_id), old_zone, new_zone, valid_zone)
	-- ml.announce(message, 5)
end

function on_key_pressed(key, action, player_id)
	-- this is called each time a key on the keyboard is pressed.
	
	-- Some debug messages that can be used to check how this callback works (uncomment if needed):
	--local message = string.format("You pressed: %d", key)
    --ml.show_flashing_message(message)
	--ml.announce(message)
	--ml.log(message)
	
	-- test script that prints a message when pressing 0
	if key == KEY_0 then
		ml.show_flashing_message("Hello World! 0 has been pressed")
		ml.announce("Hello World! 0 has been pressed")
		ml.log("Hello World! 0 has been pressed")	
	end
end

function on_gui_response(gui_id, response)
	-- this is called when the player confirm a choice in a gui, gui_id is the gui in wich the player confirmed a choice and response is the selected choice (response is -1 when escape is pressed)
	
	-- some debug messages that can be used to check how this callback works (uncomment if needed):
	-- local text_str
	-- if response ~= -1 then
		-- if gui_id == 4 then
			-- text_str = ml.get_player_name(0)
		-- else
			-- if ml.get_current_gui_button_string_id(response) then
				-- text_str = ml.read_string(ml.get_current_gui_button_string_id(response))
			-- end
		-- end
	-- end
	-- local message = string.format("GUI resp: id=%d, resp=%d, text=%s", gui_id, response, text_str)
	-- ml.show_flashing_message(message)
	-- ml.announce(message)
    -- ml.log(message)
	
	-- small example scripts that makes the player able to exit the pause menu during a race by pressing escape (something that couldn't be done on the nomral game)
	if gui_id == 1 and response == -1 then
		ml.play_2d_sound(29, 100, 44100)
		ml.close_gui()
	end
end

function on_profile_change(previous_profile, current_profile)
	-- this is called when the profile is changed (including when selecting the profile at the start of the game).
	-- previous_profile is the name of the previous profile
	-- current_profile is the name of the new selected profile
	
	-- some debug messages that can be used to check how this callback works (uncomment if needed):
	-- if previous_profile == nil or previous_profile == "" then previous_profile = "{FF0000}nobody{FFFFFF}" end
	-- if current_profile == nil or current_profile == "" then current_profile = "{FF0000}nobody{FFFFFF}" end
	-- local message = string.format("Profile changed from '%s' to '%s'", previous_profile, current_profile)
    -- ml.announce(message)
end

function on_quit()
    -- this is called when the user attempts to close the game application (e.g., clicking the 'X' button on the window, or pressing Alt+F4)
	ml.log("Goodbye World! the game is about to be closed.")
end

function shutdown()
    -- this called when the Lua script is being unloaded from memory, after the game engine has completely shut down
	ml.log("Goodbye World! the game has been closed.")
end