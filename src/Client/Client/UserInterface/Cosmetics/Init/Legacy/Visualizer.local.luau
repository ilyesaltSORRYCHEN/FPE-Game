local MinSize = 0.05



-------------------------- DON'T CHANGE ANYTHING UNDER HERE --------------------------
for i, v in pairs(workspace:GetDescendants()) do
	if v:HasTag("Visualize") then
		task.spawn(function()
			local MarketplaceService = game:GetService("MarketplaceService")
			
			local plr = game.Players.LocalPlayer
			local InfoUI = v.SurfaceGui.Main.Info
			local Soundbar = v.SurfaceGui.Main.Visualizer
			local Sound = Soundbar.Parent.Parent.Parent.Sound
			local Set = nil
			
			
			local Bars = {}
			for i, v in next, Soundbar:children() do
				if v:IsA'Frame' then
					table.insert(Bars, v)
					v.Size = UDim2.new(v.Size.X.Scale, v.Size.X.Offset, MinSize, 0)
				end
			end

			local nBars, Tweens = #Bars - 1, {}
			local MaxHeight = 1

			local function updateSound()
				task.spawn(function()
					local ID = tostring(Sound.SoundId):match("%d+")
					local AssetInfo = MarketplaceService:GetProductInfo(ID)
					InfoUI:WaitForChild("Song").Text = AssetInfo.Name

					local Minutes = math.floor(Sound.TimeLength / 60) % 60
					local Seconds = math.floor(Sound.TimeLength) % 60

					InfoUI.End.Text = string.format("%d:%02d", Minutes, Seconds)

					repeat
						InfoUI.Time.Size = UDim2.new(Sound.TimePosition / Sound.TimeLength, 0, MinSize, 0)
						task.wait(0.5)
					until not Sound.IsPlaying or Sound.TimeLength == 0
				end)
			end

			local function quadIn(t, b, c, d) t = t / d; return c * t * t + b; end
			local function quadOut(t, b, c, d) t = t / d; return -c * t * (t - 2) + b; end

			local function Quad(obj, val, ease, d)
				local t, f, con, nt, st, sd = tick(), nil, nil, nil, obj.Size.Y.Scale, val - obj.Size.Y.Scale
				f = ease == 'In' and quadIn or quadOut
				con = game:GetService'RunService'.RenderStepped:Connect(function()
					nt = tick() - t
					if Tweens[obj] ~= t then
						con:Disconnect()
						return
					end
					local nv = math.max(MinSize, f(math.min(d, nt), st, sd, d))
					obj.Size = UDim2.new(obj.Size.X.Scale, obj.Size.X.Offset, math.min(nv, MaxHeight), 0)
					obj.BackgroundColor3 = Color3.fromRGB(179, 77, 255):lerp(Color3.fromRGB(77, 255, 179), nv)
					if nt > d then
						con:Disconnect()
						if ease ~= 'In' then
							Quad(obj, MinSize, 'In', 0.3)
						end
					end
				end)
				Tweens[obj] = t
			end

			local function CheckSet(N, S, D)
				local nS = Soundbar[tostring(N)].Size.Y.Scale
				if S > nS then
					Set(N, nS + (S - nS) / 3, D)
				end
			end

			Set = function(N, S, D)
				Quad(Soundbar[tostring(N)], S * MaxHeight, 'Out', 0.1)
				if N > 0 and D ~= 1 then
					CheckSet(N - 1, S, -1)
				end
				if N < nBars and D ~= -1 then
					CheckSet(N + 1, S, 1)
				end
				
			end


			local MPL, PL, curr = 0, 0, Sound.SoundId

			updateSound()

			game:GetService'RunService'.RenderStepped:Connect(function()
				PL = Sound.PlaybackLoudness

				local Minutes = math.floor(Sound.TimePosition / 60) % 60
				local Seconds = math.floor(Sound.TimePosition) % 60

				InfoUI.Current.Text = string.format("%d:%02d", Minutes, Seconds)

				if Sound.IsPlaying and PL == PL then
					if curr ~= Sound.SoundId then
						MPL = 0
						curr = Sound.SoundId
						updateSound()
					end
					MPL = math.max(PL, MPL)
					PL = PL / MPL
					if PL == PL then
						Set(math.floor(PL * nBars), PL)
					end
				end
			end)

			Sound:GetPropertyChangedSignal("SoundId"):Connect(function()
				updateSound()
			end)


		end)
	end
end

-------------------------- DON'T CHANGE ANYTHING UNDER HERE --------------------------