--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create RemoteEvents if they don't exist
local AttackHitEvent = ReplicatedStorage:FindFirstChild("AttackHit")
if not AttackHitEvent then
    AttackHitEvent = Instance.new("RemoteEvent")
    AttackHitEvent.Name = "AttackHit"
    AttackHitEvent.Parent = ReplicatedStorage
end

local DamageAppliedEvent = ReplicatedStorage:FindFirstChild("DamageApplied")
if not DamageAppliedEvent then
    DamageAppliedEvent = Instance.new("RemoteEvent")
    DamageAppliedEvent.Name = "DamageApplied"
    DamageAppliedEvent.Parent = ReplicatedStorage
end

local RemoteEvents = {
    AttackHit = AttackHitEvent,
    DamageApplied = DamageAppliedEvent
}

return RemoteEvents