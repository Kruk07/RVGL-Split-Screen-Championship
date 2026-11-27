-- ################################################################################################################################ --
-- 								Example script showing the usage of custom_gui_utility.lua functions		 						--
-- ################################################################################################################################ --

---------------------------------------------------------------------------------------------------------------------------------------
--@require custom_gui_utility.lua
--the line above is not just a comment, it tells the modloader that this script can only be loaded if custom_gui_utility.lua is loaded first.
--If you want your script to work even without custom_gui_utility.lua you can do that by not using that line and always check if the custom_gui_utility.lua functions you
--are going to use are defined before calling them. Example:

-- instead of doing:
-- draw_panel(580, 400, 600, 250, 255, 0, 255, 255, 1.8)

-- you can do this instead:
-- if draw_panel then draw_panel(580, 400, 600, 250, 255, 0, 255, 255, 1.8) end
-- this way the script will work even without custom_gui_utility.lua, it just won't draw the panel as a fallback.

-- these are the functions defined by custom_gui_utility.lua, we need to retreive them to define them here too
-- check custom_gui_utility.lua for documentation on each of these functions.
local draw_frame 			= ml.get_shared_function("custom_gui_utility::draw_frame")
local draw_frame_text_box 	= ml.get_shared_function("custom_gui_utility::draw_frame_text_box")
local draw_panel			= ml.get_shared_function("custom_gui_utility::draw_panel")
local draw_carbox_by_model	= ml.get_shared_function("custom_gui_utility::draw_carbox_by_model")
---------------------------------------------------------------------------------------------------------------------------------------

-- these are the 3 original frame color used by RVGL if you want to replicate them:
local frame_colors = {
	[0] = {42, 59, 187},	--blue
	[1] = {177, 55, 61},	--red
	[2] = {230, 194, 0}		--yellow
}

function update(dt)
	--a bunch of examples that showcases most of the functionality of custom_gui_utility.lua
	draw_frame(200, 50, 250, 250, frame_colors[0][1], frame_colors[0][2], frame_colors[0][3], 255, 1)
	draw_frame(520, 50, 500, 150, frame_colors[1][1], frame_colors[1][2], frame_colors[1][3], 255, 1.2)
	draw_frame(1120, 50, 240, 450, frame_colors[2][1], frame_colors[2][2], frame_colors[2][3], 255, 1.2)
	draw_panel(200, 400, 250, 250, frame_colors[2][1], frame_colors[2][2], frame_colors[2][3], 255, 1)
	draw_panel(520, 280, 530, 250, 255, 0, 255, 255, 1.8)
	draw_panel(1290, 730, 70, 200, 255, 255, 255, 100, 1)
	draw_carbox_by_model(0, 500, 580, 100, 100)
	draw_carbox_by_model(19, 640, 580, 100, 100)
	draw_carbox_by_model(25, 780, 580, 100, 100)
	draw_carbox_by_model(ml.get_car_model(0), 920, 580, 100, 100)
	draw_frame_text_box("HELLO WORLD!", 200, 750, 15, 15, frame_colors[0][1], frame_colors[0][2], frame_colors[0][3], 255, 0.9)
	draw_frame_text_box("HELLO WORLD!", 215, 880, 30, 30, frame_colors[0][1], frame_colors[0][2], frame_colors[0][3], 255, 0.9)
	draw_frame_text_box("Text formatting is soo fun!\nthis is a new line!\nalso, this is {FF0000}RED{FFFFFF} and this is {0000FF}BLUE{FFFFFF}!\nalso cool {00FF00}green frame{FFFFFF} heh?", 520, 750, 35, 35, 0, 255, 0, 255, 1.0)
	draw_frame_text_box("      HELLO!\nI'M A GHOST FRAME!", 1070, 600, 15, 15, frame_colors[0][1], frame_colors[0][2], frame_colors[0][3], 0, 0.8)
end