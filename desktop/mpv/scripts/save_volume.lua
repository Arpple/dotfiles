-- persist volume and mute across sessions
local utils = require "mp.utils"

local path = mp.command_native({ "expand-path", "~~state/volume" })

local function from_cli(opt)
    return mp.get_property_native("option-info/" .. opt .. "/set-from-commandline")
end

local f = io.open(path, "r")
if f then
    local vol, mute = f:read("*n", "*l")
    f:close()
    if vol and not from_cli("volume") then mp.set_property_number("volume", vol) end
    if mute and not from_cli("mute") then mp.set_property("mute", mute:match("yes") and "yes" or "no") end
end

mp.register_event("shutdown", function()
    local dir = utils.split_path(path)
    mp.command_native({ name = "subprocess", args = { "mkdir", "-p", dir }, playback_only = false })
    local out = io.open(path, "w")
    if out then
        out:write(string.format("%g %s\n", mp.get_property_number("volume", 100), mp.get_property("mute", "no")))
        out:close()
    end
end)
