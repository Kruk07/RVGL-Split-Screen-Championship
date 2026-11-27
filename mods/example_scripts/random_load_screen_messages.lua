-- ################################################################################################################################ --
-- 						This is a test script that just shows some random messages during the loading screens 						--
-- ################################################################################################################################ --

-- create a table of all possible messages to show
local possible_messages = {
    "USELESS INFO: Lua script modloader, made by {FFFF00}Xarc {FFFFFF}Yeyyy!",
    "USELESS INFO: HEY! Look! ... {FF00FF} a purple text{FFFFFF}!",
    "USELESS INFO: Apparently you are playing the best game on earth!",
    "USELESS INFO: Oh WOW, it looks like you are in a loading screen. Have fun!",
    "USELESS INFO: Selecting \"{EF9C42}Pole Poz{FFFFFF}\" is the key to win any race! (trust me)",
	"USELESS INFO: This loading screen has been sponsored by: {C0AD0E}DONNIE{FFFFFF}!"
}

local current_msg = ""

-- when the script first loads, select a default message to always show when the game starts.
function init()
    -- picks the first defined string.
    current_msg = possible_messages[1]
end

-- also randomize it each time a level starts, this way the message will randomly change each time.
function on_level_start()
    current_msg = possible_messages[math.random(1, #possible_messages)]
end

function update(dt)
	if ml.is_in_loading_screen() and current_msg ~= "" then
		local msg = current_msg
		local tw, th = ml.measure_game_sprite_text(msg, 0.85)
		local sw, sh = ml.get_screen_size()

		-- centers the text horizontally, and places it near the bottom
		local tx = (sw / 2) - (tw / 2)
		local ty = sh - 250

		-- how many pixels of black border we want around the text
		local padding = 10

		-- move the box left and up by "padding" so the text isn't pressed against the edge.
		local box_x = tx - padding
		local box_y = ty - padding

		-- add padding * 2 to the width and height (to cover both the left/right and top/bottom edges)
		local box_w = tw + (padding * 2)
		local box_h = th + (padding * 2)

		-- draw the background box first so it renders behind the text
		ml.draw_rect(box_x, box_y, box_w, box_h, 0, 0, 0, 150)

		-- draw the text inside the box
		ml.draw_game_sprite_text(tx, ty, msg, 255, 255, 255, 255, 0.85)
	end
end