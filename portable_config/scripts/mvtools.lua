-- MVTools 补帧：默认关闭；与 open-svpflow 互斥。
local mp = require 'mp'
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
local filter = '@mvtools:vapoursynth=file=~~/vs/60fps-mq.vpy:concurrent-frames=4'
local function enabled()
    for _, f in ipairs(mp.get_property_native('vf', {})) do
        if f.label == 'mvtools' then return true end
    end
    return false
end
local function toggle()
    if not ready then mp.osd_message('MVTools: VapourSynth unavailable', 4); return end
    if not mp.get_property_native('video-params') then mp.osd_message('MVTools: open a video first', 3); return end
    local was = enabled()
    if not was then
        for _, f in ipairs(mp.get_property_native('vf', {})) do
            if f.label == 'open_svp' then mp.commandv('vf', 'remove', '@open_svp'); break end
        end
    end
    local ok, err = pcall(mp.commandv, 'vf', 'toggle', filter)
    if not ok then mp.set_property_native('interpolation', true); mp.msg.error(tostring(err)); mp.osd_message('MVTools switch failed; see console', 4); return end
    mp.set_property_native('interpolation', was)
    mp.osd_message(was and 'Interpolation: mpv' or 'Interpolation: MVTools (target 60 fps)', 4)
end
mp.add_key_binding(nil, 'toggle', toggle)
