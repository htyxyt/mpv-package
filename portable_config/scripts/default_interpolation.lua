-- 恢复 mpv 默认插值，不影响其他视频滤镜。
local mp = require 'mp'
local function select_default()
    for _, f in ipairs(mp.get_property_native('vf', {})) do
        if f.label == 'open_svp' or f.label == 'mvtools' then
            mp.commandv('vf', 'remove', '@' .. f.label)
        end
    end
    mp.set_property_native('interpolation', true)
    mp.osd_message('Interpolation: mpv', 3)
end
mp.add_key_binding(nil, 'select', select_default)
