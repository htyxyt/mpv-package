-- open-svpflow 开关：通过 input.conf 或 Oxbow 自定义工具调用。
local mp = require 'mp'
local utils = require 'mp.utils'
local ffi_ok, ffi = pcall(require, 'ffi')
local ready = false
if ffi_ok then
    ffi.cdef[[int MultiByteToWideChar(unsigned int, unsigned long, const char*, int, wchar_t*, int); void* LoadLibraryW(const wchar_t*);]]
    local path = mp.command_native({'expand-path', '~~/../vs-runtime/Lib/site-packages/vapoursynth/vsscript.dll'})
    local n = ffi.C.MultiByteToWideChar(65001, 0, path, -1, nil, 0)
    if n > 0 then
        local wide = ffi.new('wchar_t[?]', n)
        ffi.C.MultiByteToWideChar(65001, 0, path, -1, wide, n)
        ready = ffi.C.LoadLibraryW(wide) ~= nil
    end
end
local filter = '@open_svp:vapoursynth=file=~~/vs/open-svpflow-mq.vpy:concurrent-frames=4'
local function enabled()
    for _, f in ipairs(mp.get_property_native('vf', {})) do
        if f.label == 'open_svp' then return true end
    end
    return false
end
local function toggle()
    if not ready then mp.osd_message('SVPFlow: VapourSynth unavailable', 4); return end
    if not mp.get_property_native('video-params') then mp.osd_message('SVPFlow: open a video first', 3); return end
    local gamma = mp.get_property('video-params/gamma', '')
    if not enabled() and (gamma == 'pq' or gamma == 'hlg') then
        mp.osd_message('SVPFlow disabled for HDR: filter uses 8-bit output', 5)
        return
    end
    local was = enabled()
    if not was then
        for _, f in ipairs(mp.get_property_native('vf', {})) do
            if f.label == 'mvtools' then mp.commandv('vf', 'remove', '@mvtools'); break end
        end
    end
    local ok, err = pcall(mp.commandv, 'vf', 'toggle', filter)
    if not ok then mp.set_property_native('interpolation', true); mp.msg.error(tostring(err)); mp.osd_message('SVPFlow switch failed; see console', 4); return end
    mp.set_property_native('interpolation', was)
    if was then mp.osd_message('Interpolation: mpv', 3)
    else mp.osd_message('Interpolation: SVPFlow (60 fps; 8-bit output)', 4) end
end
mp.observe_property('video-params/gamma', 'string', function(_, gamma)
    if (gamma == 'pq' or gamma == 'hlg') and enabled() then
        mp.commandv('vf', 'remove', '@open_svp')
        mp.set_property_native('interpolation', true)
        mp.osd_message('SVPFlow: OFF for HDR; mpv interpolation restored', 5)
    end
end)
mp.add_key_binding(nil, 'toggle', toggle)
local initialized = false
mp.register_script_message('oxbow-version', function()
    if initialized then return end
    initialized = true
    mp.commandv('script-message-to', 'oxbow', 'script-action', 'create', mp.get_script_name(), 'svpflow', utils.format_json({command='script-binding svpflow/toggle', icon='motion_photos_on', tooltip='Switch SVPFlow interpolation'}))
end)
mp.commandv('script-message-to', 'oxbow', 'get-version', mp.get_script_name())
