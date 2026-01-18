--!strict

local WeaponInventory = {}

-- Store weapons per player: playerId -> weaponId -> Weapon
local inventories = {}

function WeaponInventory.getWeapons(playerId)
    if not inventories[playerId] then
        inventories[playerId] = {}
    end
    return inventories[playerId]
end

function WeaponInventory.addWeapon(playerId, weapon)
    local playerWeapons = WeaponInventory.getWeapons(playerId)
    playerWeapons[weapon.weaponId] = weapon
end

function WeaponInventory.removeWeapon(playerId, weaponId)
    local playerWeapons = WeaponInventory.getWeapons(playerId)
    playerWeapons[weaponId] = nil
end

function WeaponInventory.getWeapon(playerId, weaponId)
    local playerWeapons = WeaponInventory.getWeapons(playerId)
    return playerWeapons[weaponId]
end

return WeaponInventory