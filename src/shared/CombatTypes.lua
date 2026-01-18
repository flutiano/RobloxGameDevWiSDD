--!strict

export type CombatState = {
    stance: string,
    comboChain: {string},
    comboTimer: number,
    lastHitTime: number,
    statusEffects: {any},
    isInvulnerable: boolean,
    canParry: boolean,
    isAttacking: boolean,
    isBlocking: boolean,
    isDodging: boolean
}

export type Weapon = {
    weaponId: string,
    name: string,
    weaponType: string,
    damage: number,
    attackRange: number,
    attackSpeed: number,
    currentDurability: number,
    maxDurability: number,
    comboMultiplier: number,
    degradationRate: number,
    isBroken: boolean,
    finisherBonus: number,
    comboCapabilities: {string}
}

export type CombatEntity = {
    playerId: number,
    name: string,
    health: number,
    maxHealth: number,
    stamina: number,
    maxStamina: number,
    combatState: CombatState,
    equippedWeapon: Weapon?,
    isDead: boolean,
    teamId: number,
    canAct: boolean
}

export type AttackHit = {
    requestId: string,
    attackerId: number,
    targetId: number,
    attackType: string,
    timestamp: number,
    hitPosition: Vector3,
    targetPosition: Vector3,
    predictedDamage: number
}

return {}
