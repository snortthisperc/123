KEYBIND = KEYBIND or {}

local Server = {}
local Storage = {}
Storage.Profiles = {}

KEYBIND.Server = Server
KEYBIND.Storage = Storage

util.AddNetworkString("KEYBIND_SelectProfile")
util.AddNetworkString("KEYBIND_SelectedProfile")
util.AddNetworkString("KEYBIND_SaveClientProfile")

hook.Add("PlayerInitialSpawn", "KEYBIND_AutoSelectProfile", function(ply)
    local storedProfile = ply:GetInfo("KEYBIND_LastProfile")
    
    if storedProfile and storedProfile ~= "" then
        net.Start("KEYBIND_SelectedProfile")
        net.WriteString(storedProfile)
        net.Send(ply)
    end
end)

function Server.SavePlayerProfile(ply, profileName)
    if not IsValid(ply) then return end
    
    net.Start("KEYBIND_SaveClientProfile")
    net.WriteString(profileName)
    net.Send(ply)
    
    Server.PlayerProfiles = Server.PlayerProfiles or {}
    Server.PlayerProfiles[ply:SteamID()] = profileName
    
    print("[BindMenu] Saved profile " .. profileName .. " for player " .. ply:Nick())
end

hook.Add("KEYBIND_ProfileSelected", "KEYBIND_SaveSelectedProfile", function(ply, profileName)
    if IsValid(ply) then
        -- Use the function from the local table
        Server.SavePlayerProfile(ply, profileName)
    else
        print("[BindMenu] Error: Invalid player in KEYBIND_ProfileSelected hook")
    end
end)

net.Receive("KEYBIND_SelectProfile", function(len, ply)
    local profileName = net.ReadString()
    
    if IsValid(ply) and profileName and profileName ~= "" then
        hook.Run("KEYBIND_ProfileSelected", ply, profileName)
    end
end)
