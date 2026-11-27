-- ################################################################################################################################ --
-- 									Utility script that adds functions to draw custom GUIs 											--
-- ################################################################################################################################ --

--@priority 1	--since this is an utility script, it makes sense to make it load befor most scripts.

---------------------------------------------------------------------------------------------------------------------------------------
-- how to include these utilities in your lua script, copy the following on top of your lua script and uncomment it:
-- --@require custom_gui_utility.lua
-- local draw_frame 			= ml.get_shared_function("custom_gui_utility::draw_frame")
-- local draw_frame_text_box 	= ml.get_shared_function("custom_gui_utility::draw_frame_text_box")
-- local draw_panel			= ml.get_shared_function("custom_gui_utility::draw_panel")
-- local draw_carbox_by_model	= ml.get_shared_function("custom_gui_utility::draw_carbox_by_model")
---------------------------------------------------------------------------------------------------------------------------------------


---------------------------------------------------------------------------------------------------------------------------------------
-- Draws a GUI frame using the original game sprite sheet, in the specified xy position and with the specified width and height.
-- Thickness is used to change the thickness of the frame borders, 1.0 will look like most of the original GUIs in the game.
-- You can also use custom color for it, but if you want to replicate the original colors here are the values:
-- blue 	42, 59, 187
-- yellow 	230, 194, 0
-- red		177, 55, 61
function draw_frame(x, y, w, h, r, g, b, a, thickness)
    r = r or 42
    g = g or 59
    b = b or 187
    a = a or 255
	thickness = thickness or 1
    
    -- Get actual image dimensions and calculate cell size
	local FRAME_SHEET = "mods/images/spruwire_white.png"
    local img_w, img_h = ml.measure_image(FRAME_SHEET)
    if not img_w or img_w == 0 then return end
    
    local cx = img_w / 8  -- cell width (e.g. 256/8 = 32)
    local cy = img_h / 8  -- cell height
	
	border = (img_w / 8) * thickness
    
    -- Source rectangles (pixel coords in sprite sheet)
    local tl_sx, tl_sy = 0 * cx, 0 * cy			-- row 1, col 1
    local te_sx, te_sy = 1 * cx, 0 * cy			-- row 1, col 2
    local tr_sx, tr_sy = (2 * cx)+1, 0 * cy		-- row 1, col 3
    local le_sx, le_sy = 0 * cx, 2 * cy			-- row 3, col 1
    local re_sx, re_sy = (2 * cx)+1, 2 * cy		-- row 3, col 3
    local bl_sx, bl_sy = 0 * cx, 3 * cy			-- row 4, col 1
    local be_sx, be_sy = 1 * cx, 3 * cy			-- row 4, col 2
    local br_sx, br_sy = (2 * cx)+1, 3 * cy		-- row 4, col 3
    
    local b2 = border
	w = w - b2
	h = h - b2
	x = x + b2/2
	y = y + b2/2
    
    -- Four corners
    ml.draw_image_part(FRAME_SHEET, x - b2, y - b2, b2, b2, tl_sx, tl_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y - b2, b2, b2, tr_sx, tr_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x - b2, y + h, b2, b2, bl_sx, bl_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y + h, b2, b2, br_sx, br_sy, cx, cy, r, g, b, a)
    
    -- Four edges
    ml.draw_image_part(FRAME_SHEET, x, y - b2, w, b2, te_sx, te_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x, y + h, w, b2, be_sx, be_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x - b2, y, b2, h, le_sx, le_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y, b2, h, re_sx, re_sy, cx, cy, r, g, b, a)
end

---------------------------------------------------------------------------------------------------------------------------------------
-- Draws a GUI panel using the original game sprite sheet, in the specified xy position and with the specified width and height.
-- Same arguments as draw_frame ... the only difference between panel and frame is that the panel has solid color background.
function draw_panel(x, y, w, h, r, g, b, a, thickness)
    r = r or 42
    g = g or 59
    b = b or 187
    a = a or 255
	thickness = thickness or 1
    
    -- Get actual image dimensions and calculate cell size
	local FRAME_SHEET = "mods/images/spruwire_white.png"
    local img_w, img_h = ml.measure_image(FRAME_SHEET)
    if not img_w or img_w == 0 then return end
    
    local cx = img_w / 8  -- cell width (e.g. 256/8 = 32)
    local cy = img_h / 8  -- cell height
	
	border = (img_w / 8) * thickness
    
    -- Source rectangles (pixel coords in sprite sheet)
    local tl_sx, tl_sy = 3 * cx, 0 * cy		-- row 1, col 4
    local te_sx, te_sy = 4 * cx, 0 * cy		-- row 1, col 5
    local tr_sx, tr_sy = 5 * cx, 0 * cy		-- row 1, col 6
    local le_sx, le_sy = 3 * cx, 1 * cy		-- row 2, col 4
	local fill_sx, fill_sy = 4 * cx, 1 * cy	-- row 2, col 5
    local re_sx, re_sy = 5 * cx, 1 * cy		-- row 2, col 6
    local bl_sx, bl_sy = 3 * cx, 2 * cy		-- row 3, col 4
    local be_sx, be_sy = 4 * cx, 2 * cy		-- row 3, col 5
    local br_sx, br_sy = 5 * cx, 2 * cy		-- row 3, col 6
    
    local b2 = border
	w = w - b2
	h = h - b2
	x = x + b2/2
	y = y + b2/2
    
	-- Fill (center)
    ml.draw_image_part(FRAME_SHEET, x, y, w, h, fill_sx, fill_sy, cx, cy, r, g, b, a)
	
    -- Four corners
    ml.draw_image_part(FRAME_SHEET, x - b2, y - b2, b2, b2, tl_sx, tl_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y - b2, b2, b2, tr_sx, tr_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x - b2, y + h, b2, b2, bl_sx, bl_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y + h, b2, b2, br_sx, br_sy, cx, cy, r, g, b, a)
    
    -- Four edges
    ml.draw_image_part(FRAME_SHEET, x, y - b2, w, b2, te_sx, te_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x, y + h, w, b2, be_sx, be_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x - b2, y, b2, h, le_sx, le_sy, cx, cy, r, g, b, a)
    ml.draw_image_part(FRAME_SHEET, x + w, y, b2, h, re_sx, re_sy, cx, cy, r, g, b, a)
end

---------------------------------------------------------------------------------------------------------------------------------------
-- This is an extended version of draw_frame that on top of drawing the frame also draws the semi transparent background in it and writes text in it.
-- In this case the width and height are calculated automatically depending on the text written in the frame.
-- You can use pad_x and pad_y to change the distance between the text and the edges of the frame.
function draw_frame_text_box(text, x, y, pad_x, pad_y, r, g, b, a, font_size)
	pad_x = pad_x or 40
	pad_y = pad_y or 40
	r = r or 42
    g = g or 59
    b = b or 187
    a = a or 255
	font_size = font_size or 0.9
	local tw, th = ml.measure_game_sprite_text(text, font_size)

	local box_x = x - pad_x
	local box_y = y - pad_y
	local box_w = tw + pad_x * 2
	local box_h = th + pad_y * 2
	
	local pad_x = pad_x - 7
	local pad_y = pad_y - 7
	local frame_x = x - pad_x
	local frame_y = y - pad_y
	local frame_w = tw + pad_x * 2
	local frame_h = th + pad_y * 2
	
	-- Background
	ml.draw_rect(box_x, box_y, box_w, box_h, 24, 24, 24, 150)
	
	-- Frame
	local df = ml.get_shared_function("custom_gui_utility::draw_frame")
    if df then df(frame_x, frame_y, frame_w, frame_h, r, g, b, a) end
	
	-- Text
	ml.draw_game_sprite_text(x, y, text, 255, 255, 255, 255, font_size)
end

---------------------------------------------------------------------------------------------------------------------------------------
-- Draws a carbox by car model_id, handling both sprite sheets (for stock cars) and single images (for custom cars),
function draw_carbox_by_model(model_id, x, y, w, h, r, g, b, a)
	r = r or 255
    g = g or 255
    b = b or 255
    a = a or 255
    -- Default to Fallback (frontendg.bmp - Row 3, Column 1)
    local path = "levels/frontend/frontendg.bmp"
    local is_part = true
    local grid_index = 6

    if model_id then
        if model_id >= 0 and model_id <= 8 then
            path = "cars/misc/carbox1.bmp"
            grid_index = model_id

        elseif model_id >= 9 and model_id <= 17 then
            path = "cars/misc/carbox2.bmp"
            grid_index = model_id - 9

        elseif model_id >= 18 and model_id <= 26 then
            path = "cars/misc/carbox3.bmp"
            grid_index = model_id - 18

        elseif model_id == 27 then
            path = "levels/frontend/frontende.bmp"
            grid_index = 5

        else
            local folder = ml.get_car_folder_from_model(model_id)
            local box_name = ml.get_car_model_carbox_name(model_id)
            
            if folder and box_name then
                local custom_path = "cars/" .. folder .. "/" .. box_name
                local test_w, test_h = ml.measure_image(custom_path)
                if test_w and test_h then
                    path = custom_path
                    is_part = false
                end
            end
        end
    end

    local img_w, img_h = ml.measure_image(path)
    if not img_w or not img_h then return end

    if is_part then
        local cell_w = img_w / 3
        local cell_h = img_h / 3
        local src_x = (grid_index % 3) * cell_w
        local src_y = math.floor(grid_index / 3) * cell_h

        if model_id == 27 then
            src_y = src_y - 10
        end

        ml.draw_image_part(path, x, y, w, h, src_x, src_y, cell_w, cell_h, r, g, b, a)
    else
        ml.draw_image(path, x, y, w, h, r, g, b, a)
    end
end

---------------------------------------------------------------------------------------------------------------------------------------
-- SHARE THE FUNCTIONS GLOBALLY:
function init()
	ml.set_shared_function("custom_gui_utility::draw_frame", draw_frame)
	ml.set_shared_function("custom_gui_utility::draw_frame_text_box", draw_frame_text_box)
	ml.set_shared_function("custom_gui_utility::draw_panel", draw_panel)
	ml.set_shared_function("custom_gui_utility::draw_carbox_by_model", draw_carbox_by_model)
end

function shutdown()
	ml.set_shared_function("custom_gui_utility::draw_frame", nil)
	ml.set_shared_function("custom_gui_utility::draw_frame_text_box", nil)
	ml.set_shared_function("custom_gui_utility::draw_panel", nil)
	ml.set_shared_function("custom_gui_utility::draw_carbox_by_model", nil)
end