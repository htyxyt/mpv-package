-- 超分模式：只管理本脚本添加的滤镜和着色器。
local mp = require 'mp'
local shader = '~~/shaders/FSRCNNX_x2_16_0_4_1.glsl'
local shader_path = mp.command_native({'expand-path', shader})
local vsr_label = 'rtx_vsr'

local function filter_exists(label)
    for _, f in ipairs(mp.get_property_native('vf', {})) do
        if f.label == label then return true end
    end
    return false
end

local function clear_vsr()
    if filter_exists(vsr_label) then mp.commandv('vf', 'remove', '@' .. vsr_label) end
end

local function clear_shader()
    for _, path in ipairs(mp.get_property_native('glsl-shaders', {})) do
        if path == shader or path == shader_path then
            mp.commandv('change-list', 'glsl-shaders', 'remove', path)
        end
    end
end

local function select_default()
    clear_vsr()
    clear_shader()
    mp.osd_message('Upscaling: mpv default', 3)
end

local function select_fsrcnnx()
    if not mp.get_property_native('video-params') then mp.osd_message('FSRCNNX: open a video first', 3); return end
    if filter_exists(vsr_label) then clear_vsr() end
    clear_shader()
    local ok, err = pcall(mp.commandv, 'change-list', 'glsl-shaders', 'append', shader)
    if not ok then mp.msg.error(tostring(err)); mp.osd_message('FSRCNNX switch failed; see console', 4); return end
    mp.osd_message('Upscaling: FSRCNNX (active when scaling is sufficient)', 4)
end

local function select_vsr()
    local w = mp.get_property_number('video-params/w', 0)
    local h = mp.get_property_number('video-params/h', 0)
    local dw = mp.get_property_number('display-width', 0)
    local dh = mp.get_property_number('display-height', 0)
    if w <= 0 or h <= 0 then mp.osd_message('RTX VSR: open a video first', 3); return end
    if dw <= 0 or dh <= 0 then mp.osd_message('RTX VSR: display size unavailable', 4); return end
    local scale = math.min(2, dw / w, dh / h)
    if scale <= 1.001 then
        clear_vsr()
        clear_shader()
        mp.osd_message('RTX VSR: no display upscaling needed; mpv default', 4)
        return
    end
    clear_vsr()
    clear_shader()
    local vf = string.format('@%s:d3d11vpp=scale=%.5f:scaling-mode=nvidia', vsr_label, scale)
    local ok, err = pcall(mp.commandv, 'vf', 'add', vf)
    if not ok or not filter_exists(vsr_label) then
        mp.msg.error('RTX VSR filter failed: ' .. tostring(err))
        mp.osd_message('RTX VSR filter failed; see console', 4)
        return
    end
    mp.osd_message(string.format('RTX VSR requested (%.2fx); check driver settings', scale), 4)
end

-- 文件变更时重新计算 VSR 倍率，避免把 4K 片源强制放大为 8K。
mp.register_event('file-loaded', function()
    if filter_exists(vsr_label) then
        mp.add_timeout(0.2, function() if filter_exists(vsr_label) then select_vsr() end end)
    end
end)
mp.add_key_binding(nil, 'default', select_default)
mp.add_key_binding(nil, 'vsr', select_vsr)
mp.add_key_binding(nil, 'fsrcnnx', select_fsrcnnx)
