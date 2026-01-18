--!strict

local CombatEnums = {
    Stance = {
        Idle = "Idle",
        LightAttack_Windup = "LightAttack_Windup",
        LightAttack_Active = "LightAttack_Active",
        LightAttack_Recovery = "LightAttack_Recovery",
        HeavyAttack_Windup = "HeavyAttack_Windup",
        HeavyAttack_Active = "HeavyAttack_Active",
        HeavyAttack_Recovery = "HeavyAttack_Recovery",
        Blocking = "Blocking",
        Parried = "Parried",
        Riposte_Active = "Riposte_Active",
        Dodging = "Dodging",
        Stunned = "Stunned"
    },

    AttackType = {
        Light = "Light",
        Heavy = "Heavy",
        Riposte = "Riposte"
    },

    WeaponType = {
        Rapier = "Rapier",
        Broadsword = "Broadsword",
        Greatsword = "Greatsword",
        Katana = "Katana"
    },

    StatusEffectType = {
        Stun = "Stun",
        Slow = "Slow",
        Bleed = "Bleed",
        Poison = "Poison",
        Burning = "Burning"
    }
}

return CombatEnums
