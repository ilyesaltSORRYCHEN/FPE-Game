local Ragdolls = {}

local Debris 			 = game:GetService("Debris")
local Players			 = game:GetService("Players")
local RunService 		 = game:GetService("RunService")
local TweenService 		 = game:GetService("TweenService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local ServerScriptService  = game:GetService("ServerScriptService")

if RunService:IsServer() then
	return 0;
end;
local Libraries 		 = ReplicatedStorage.Shared:FindFirstChild("Libraries")
local Types				 = require(ReplicatedStorage.Shared.SharedTypes)
local Utilities			 = require(ReplicatedStorage.Shared.Utilities.Utilities)
local Actors			 = require(ServerScriptService.Server.Modules.Actors)

function Ragdolls.Start(_)
	if RunService:IsServer() then
		local function ApplyDeath(DescendantPart)
			local Model = DescendantPart.Parent
			if Model and Model:IsA("Model") and Model.PrimaryPart and DescendantPart:IsA("Humanoid") then
				DescendantPart.Died:Connect(function()
					Debris:AddItem(Model, 30)
				end)
			end
		end
		
		for _, Descendant in pairs(workspace:GetDescendants()) do
			ApplyDeath(Descendant)
		end
		
		workspace.DescendantAdded:Connect(ApplyDeath)
		return
	elseif RunService:IsClient() then
		local function ApplyDeath(DescendantPart: Model)
			local PrimaryPart = DescendantPart and DescendantPart:IsA("Model") and DescendantPart.PrimaryPart
			if PrimaryPart and PrimaryPart.Parent:FindFirstChild("Humanoid") then
				PrimaryPart.Parent.Humanoid.Died:Connect(function()
					task.wait()
					if not PrimaryPart.Anchored then
						Ragdolls:Enable(PrimaryPart.Parent, true)
					end
				end)
			end
		end

		for _, Descendant in pairs(workspace:GetDescendants()) do
			ApplyDeath(Descendant)
		end
		
		workspace.DescendantAdded:Connect(ApplyDeath)
		return
	end
end

function Ragdolls:Enable(SelectedCharacter, Status)
	local SelectedPlr : Player? = Players:GetPlayerFromCharacter(SelectedCharacter)
	if SelectedPlr then 
		local Actor : Types.ServerActor = Actors.GetActorFromPlayer(SelectedPlr)
		if Actor and Actor.Type == "Executioner" then 
			return;
		end;
	end;
	
	if (SelectedCharacter.Parent == workspace.Players.Executioners) :: boolean then 
		return;
	end;
	
	if SelectedCharacter:GetAttribute("RagdollDisabled") or SelectedCharacter:GetAttribute("Ragdolled")   then
		return
	else
		SelectedCharacter:SetAttribute("Ragdolled", true)
		SelectedCharacter.Archivable = true
		local Hum : Humanoid = SelectedCharacter:FindFirstChildWhichIsA("Humanoid", true)
		
		local RagdolledCharacterClone = SelectedCharacter
		if Status then
			local function ChangeCharacterParts()
				for _, CharacterPart in pairs(SelectedCharacter:GetDescendants()) do
					if CharacterPart:IsA("BasePart") or CharacterPart:IsA("Decal") then
						if CharacterPart:IsA("BasePart") then
							CharacterPart.CollisionGroup = "Dead"
						end
						CharacterPart.Transparency = 1
					end
				end
			end
			local CurrentRagdolls = workspace.Map:FindFirstChild("Ragdolls")
			if not CurrentRagdolls then
				return
			else
				local Formatter = require(game.ReplicatedStorage.Functions.Formatter)
				local RagdollLimit = 10
				
				if #CurrentRagdolls:GetChildren() >= RagdollLimit then
					ChangeCharacterParts()
					return
				else
					RagdolledCharacterClone = SelectedCharacter:Clone()
					RagdolledCharacterClone.Parent = CurrentRagdolls

					if RagdolledCharacterClone.PrimaryPart then
						RagdolledCharacterClone.PrimaryPart.Anchored = false
					end

					ChangeCharacterParts()

					for _, Descendant in pairs(RagdolledCharacterClone:GetDescendants()) do
						if Descendant:IsA("Sound") or Descendant:IsA("ParticleEmitter") or Descendant:IsA("Light") or Descendant:IsA("Beam") or Descendant:IsA("Highlight") then
							Descendant:Destroy()
						end
					end
					
					for i, UtilChild in pairs({
							"BodyVelocity", 
							"LinearVelocity", 
							"Flash"
						}) do
						local UtilInstance = RagdolledCharacterClone:FindFirstChild(UtilChild, true)
						while UtilInstance and (i > 2 or not false) do
							UtilInstance.Name = "Nope"
							UtilInstance:Destroy()
							UtilInstance = RagdolledCharacterClone:FindFirstChild(UtilChild, true)
						end
					end

					local RagdollCharacterAura = RagdolledCharacterClone:FindFirstChild("Flash", true)

					while RagdollCharacterAura do
						RagdollCharacterAura.Name = "Nope"
						RagdollCharacterAura:Destroy()
						RagdollCharacterAura = RagdolledCharacterClone:FindFirstChild("Flash", true)
					end
					task.spawn(function()
						local RagdollHumanoid = RagdolledCharacterClone:WaitForChild("Humanoid", 5)
						if RagdollHumanoid then
							RagdollHumanoid.Health = 1
							RagdollHumanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

							if RunService:IsClient() and Players.LocalPlayer.Character == SelectedCharacter then
								local Camera = workspace.CurrentCamera
								local Humanoid = SelectedCharacter:FindFirstChild("Humanoid")

								if Humanoid and Humanoid.BreakJointsOnDeath then
									Camera.CameraSubject = RagdolledCharacterClone:FindFirstChild("Head") or Humanoid
									return
								else
									Camera.CameraSubject = Humanoid
								end
							end
						end
					end)
					task.delay(30, function()
						if not RagdolledCharacterClone.Parent then
							return
						else
							Debris:AddItem(RagdolledCharacterClone, 10)
							for _, Descendant in pairs(RagdolledCharacterClone:GetDescendants()) do
								if Descendant:IsA("BasePart") or Descendant:IsA("Decal") then
									TweenService:Create(Descendant, TweenInfo.new(10, Enum.EasingStyle.Linear), {
										["Transparency"] = 1;
									}):Play()
								end
							end
							return
						end
					end)
				end
			end
		end
		
		for _, BodyPart : Motor6D in pairs(RagdolledCharacterClone:GetDescendants()) do
			if BodyPart:IsA("Motor6D") and not BodyPart:GetAttribute("IgnoreRagdoll") and BodyPart.Parent.Name ~= "HumanoidRootPart" and BodyPart.Parent.Name ~= "Head" then
				local BallSocket = Utilities.Make("BallSocketConstraint", {Name = "TempRagdollInstance"}) 
				
				
				local Attachment0 = Utilities.Make("Attachment", {Name = "TempRagdollInstance", Parent = BodyPart.Part0}) 
				
				local Attachment1 = Utilities.Make("Attachment", {Name = "TempRagdollInstance", Parent = BodyPart.Part1}) 
				
				BallSocket.Parent = BodyPart.Parent
				BallSocket.Attachment0 = Attachment0
				BallSocket.Attachment1 = Attachment1
				
				Attachment0.CFrame = BodyPart.C0
				Attachment1.CFrame = BodyPart.C1
				
				BallSocket.LimitsEnabled = true
				BallSocket.TwistLimitsEnabled = true
				
				BodyPart.Enabled = false
			end
		end
		
		local RagdollHumanoid = RagdolledCharacterClone:FindFirstChild("Humanoid")
		
		if RagdollHumanoid then
			RagdolledCharacterClone:SetAttribute("BaseJump", RagdollHumanoid.JumpHeight)
			
			
		end
		
		Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) 
		Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		Hum:ChangeState(Enum.HumanoidStateType.Physics)
		Hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
		Hum.PlatformStand = true
		SelectedCharacter:FindFirstChild("HumanoidRootPart"):SetNetworkOwner(nil)
		for _, Descendant in pairs(RagdolledCharacterClone:GetDescendants()) do
			if Descendant:IsA("BasePart") then
				if not Descendant:GetAttribute("OriginalCollision") then
					Descendant:SetAttribute("OriginalCollision", Descendant.CanCollide)
				end
				Descendant.CanCollide = false
			end
		end
		
		local function Ragdoll(RagdollPart : BasePart & { read CFrame: unknown, read Size: unknown }, YLevel : number)
			local Part : BasePart = Utilities.Make("Part", {CFrame = RagdollPart.CFrame * CFrame.new(0, YLevel, 0), Size = RagdollPart.Size - Vector3.new(0.05, 0.05 + YLevel, 0.05), Name = "RagdollPart",
				CollisionGroup = "Survivor", Shape = Enum.PartType.Ball, Parent = RagdolledCharacterClone, Transparency = 1
				
			}) 
			
			
			local WeldConstraint = Utilities.Make("WeldConstraint", {Parent = Part, Part1 = Part, Part0 = RagdollPart}) 
		end
		
		for _, RagdollPart : BasePart in pairs(RagdolledCharacterClone:GetChildren()) do
			if RagdollPart:IsA("BasePart") :: boolean and (RagdollPart.Transparency < 0.25 and RagdollPart.Name ~= "HumanoidRootPart") then
				task.delay(0.12, function()
					RagdollPart.CanCollide = false
				end)
				
				if RagdollPart.Name == "Head" then
					Ragdoll(RagdollPart, 0)
				else
					Ragdoll(RagdollPart, -0.3)
					Ragdoll(RagdollPart, 0.3)
				end
			end
		end

		task.delay(0.25, function()
			local RagdollSound = RagdolledCharacterClone:FindFirstChild("Ragdoll") :: Sound

			if not RagdollSound then
				RagdollSound = Utilities.Make("Sound", {SoundId = "rbxassetid://76719630784345", RollOffMode = Enum.RollOffMode.LinearSquare, PlaybackSpeed = 2, Parent = RagdolledCharacterClone.PrimaryPart}) 
			end;
			
			RagdollSound:Play()
		end)

		return RagdolledCharacterClone :: (Model);
	end;
end;

function Ragdolls:Disable(SelectedCharacter)
	if SelectedCharacter:GetAttribute("RagdollDisabled") then
		return;
	elseif not SelectedCharacter.Parent then
		return;
	elseif not SelectedCharacter:FindFirstChild("Humanoid") then
		return;
	else
		local Hum : Humanoid = SelectedCharacter:FindFirstChild("Humanoid", true)
		local Root : BasePart= SelectedCharacter:FindFirstChild("HumanoidRootPart", true)
		
		
		SelectedCharacter:SetAttribute("Ragdolled", nil)
		for _, CharacterPart : Motor6D | BallSocketConstraint | Attachment in pairs(SelectedCharacter:GetDescendants()) do
			if CharacterPart.Name == "TempRagdollInstance" then
				CharacterPart:Destroy()
			elseif CharacterPart:IsA("Motor6D") then
				CharacterPart.Enabled = true
			end;
		end;
		for _, CharacterPart : Motor6D | BallSocketConstraint | Attachment in pairs(SelectedCharacter:GetChildren()) do
			if CharacterPart.Name == "RagdollPart" then
				CharacterPart:Destroy()
			elseif CharacterPart:GetAttribute("OriginalCollision") then
				CharacterPart.CanCollide = CharacterPart:GetAttribute("OriginalCollision")
				CharacterPart:SetAttribute("OriginalCollision", nil)
			end;
		end;
		
		
		
		if SelectedCharacter:GetAttribute("BaseJump") then
			Hum.JumpHeight = SelectedCharacter:GetAttribute("BaseJump")
		elseif SelectedCharacter.Parent == workspace.Lobby then
			Hum.JumpHeight = 6
		end;
		Hum.PlatformStand = false
		Hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
		Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		Root:SetNetworkOwner(Players:GetPlayerFromCharacter(SelectedCharacter))
		return;
	end;
end;

return Ragdolls