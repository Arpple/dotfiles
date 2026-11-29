-- select subtitle track by title, see script-opts/sub_title.conf
local options = require "mp.options"

local o = { prefer = "", avoid = "" }
options.read_options(o, "sub_title")

local function split(s)
    local t = {}
    for raw in s:gmatch("[^,]+") do
        local item = raw:match("^%s*(.-)%s*$"):lower()
        if item ~= "" then t[#t + 1] = item end
    end
    return t
end

local prefer, avoid = split(o.prefer), split(o.avoid)

local function contains_any(title, list)
    for _, p in ipairs(list) do
        if title:find(p, 1, true) then return true end
    end
    return false
end

mp.register_event("file-loaded", function()
    local subs, current_avoided = {}, false
    for _, t in ipairs(mp.get_property_native("track-list", {})) do
        if t.type == "sub" then
            local title = (t.title or ""):lower()
            if contains_any(title, avoid) then
                current_avoided = current_avoided or t.selected
            else
                subs[#subs + 1] = { id = t.id, title = title }
            end
        end
    end
    for _, p in ipairs(prefer) do
        for _, s in ipairs(subs) do
            if s.title:find(p, 1, true) then
                mp.set_property_number("sid", s.id)
                return
            end
        end
    end
    -- no preferred match: still move off an avoided track mpv picked by default
    if current_avoided and subs[1] then
        mp.set_property_number("sid", subs[1].id)
    end
end)
