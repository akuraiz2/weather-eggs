-- Sound library (client), on the Audio API: each sound is an AudioPlayer
-- wired into a bus (an AudioFader) that goes to the speakers. Music and
-- effects have their own bus so each can be turned down or muted.
--   Sfx.play(name, opts)        2D: UI and your own actions
--   Sfx.at(name, pos, opts)     3D: from a point in the world
--   Sfx.loop(name, part)        a looping 3D sound on a part
--   Sfx.setMusic(on) / Sfx.setEffects(on)
-- opts: { volume = 1, pitch = 1 } (multipliers on Config.Sound.Sfx values)
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local S = Config.Sound

local Sfx = {}

local root = Instance.new("Folder")
root.Name = "WeatherEggsAudio"
root.Parent = SoundService

local function wire(from, to)
	local w = Instance.new("Wire")
	w.SourceInstance = from
	w.TargetInstance = to
	w.Parent = from
	return w
end

local output = Instance.new("AudioDeviceOutput")
output.Parent = root

local function bus(name, volume)
	local f = Instance.new("AudioFader")
	f.Name = name
	f.Volume = volume
	f.Parent = root
	wire(f, output)
	return f
end
Sfx.musicBus = bus("Music", S.MusicVolume)
Sfx.sfxBus = bus("Effects", S.SfxVolume)
local world = bus("World", S.SfxVolume) -- what the 3D listener hears

-- Our own listener on the camera hears the 3D sounds.
pcall(function()
	SoundService.DefaultListenerLocation = Enum.ListenerLocation.None
end)
local listener = Instance.new("AudioListener")
listener.Parent = workspace.CurrentCamera
wire(listener, world)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	listener.Parent = workspace.CurrentCamera
end)

local function asset(id)
	return "rbxassetid://" .. tostring(id)
end

-- A few ready AudioPlayers per sound, reused round-robin, so quick repeats
-- (catching eggs fast) overlap instead of cutting each other off.
local POOL = 3
local pools = {}
local function pooled(name)
	local info = S.Sfx[name]
	if not info then
		return nil
	end
	local pool = pools[name]
	if not pool then
		pool = { i = 0 }
		for k = 1, POOL do
			local p = Instance.new("AudioPlayer")
			p.Name = name .. k
			p.Asset = asset(info.id)
			p.Parent = root
			wire(p, Sfx.sfxBus)
			pool[k] = p
		end
		pools[name] = pool
	end
	pool.i = pool.i % POOL + 1
	return pool[pool.i], info
end

local lastAt = {}
function Sfx.play(name, opts)
	-- Sounds with a gap (coins) play at most once per gap, with a tiny
	-- random pitch so repeats don't sound robotic.
	local spec = S.Sfx[name]
	local wobble = 1
	if spec and spec.gap then
		local t = os.clock()
		if lastAt[name] and t - lastAt[name] < spec.gap then
			return
		end
		lastAt[name] = t
		wobble = 0.95 + math.random() * 0.1
	end
	local p, info = pooled(name)
	if not p then
		return
	end
	opts = opts or {}
	p.Volume = (info.volume or 1) * (opts.volume or 1)
	p.PlaybackSpeed = (info.pitch or 1) * (opts.pitch or 1) * wobble
	p.TimePosition = 0
	p:Play()
end

-- 3D: a short-lived invisible part with an emitter at `pos`.
function Sfx.at(name, pos, opts)
	local info = S.Sfx[name]
	if not info then
		return
	end
	opts = opts or {}
	local holder = Instance.new("Part")
	holder.Name = "Sound_" .. name
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.2, 0.2, 0.2)
	holder.Position = pos
	holder.Parent = workspace
	local emitter = Instance.new("AudioEmitter")
	emitter.Parent = holder
	local p = Instance.new("AudioPlayer")
	p.Asset = asset(info.id)
	p.Volume = (info.volume or 1) * (opts.volume or 1)
	p.PlaybackSpeed = (info.pitch or 1) * (opts.pitch or 1)
	p.Parent = holder
	wire(p, emitter)
	task.spawn(function()
		local waited = 0
		while not p.IsReady and waited < 3 do
			waited += task.wait(0.05)
		end
		p:Play()
		task.wait(math.max(1, p.TimeLength / p.PlaybackSpeed) + 0.5)
		holder:Destroy()
	end)
end

-- A looping 3D sound that lives on `part` (rain under the cloud, wind).
function Sfx.loop(name, part)
	local info = S.Loops[name]
	if not info or not part then
		return nil
	end
	local emitter = Instance.new("AudioEmitter")
	emitter.Parent = part
	local p = Instance.new("AudioPlayer")
	p.Name = "Loop_" .. name
	p.Asset = asset(info.id)
	p.Looping = true
	p.Volume = info.volume or 1
	p.Parent = part
	wire(p, emitter)
	p:Play()
	return p
end

-- Music playlist: plays Config.Sound.Music in order, looping; each track fades in and out.
local musicPlayer = Instance.new("AudioPlayer")
musicPlayer.Name = "MusicPlayer"
musicPlayer.Parent = root
wire(musicPlayer, Sfx.musicBus)
local musicOn, effectsOn = true, true
local duck = 1
local dipShare = 1

local function applyVolumes()
	Sfx.musicBus.Volume = musicOn and S.MusicVolume * duck * dipShare or 0
	Sfx.sfxBus.Volume = effectsOn and S.SfxVolume or 0
	world.Volume = effectsOn and S.SfxVolume or 0
end

function Sfx.startMusic()
	task.spawn(function()
		while true do
			for _, id in ipairs(S.Music) do
				musicPlayer.Asset = asset(id)
				local waited = 0
				while not musicPlayer.IsReady and waited < 5 do
					waited += task.wait(0.1)
				end
				musicPlayer.TimePosition = 0
				musicPlayer.Volume = 0
				musicPlayer:Play()
				-- Fade in, play, fade out near the end.
				for k = 1, 20 do
					musicPlayer.Volume = k / 20
					task.wait(0.1)
				end
				local length = musicPlayer.TimeLength
				while musicPlayer.IsPlaying and musicPlayer.TimePosition < length - 3 do
					task.wait(0.5)
				end
				for k = 19, 0, -1 do
					musicPlayer.Volume = k / 20
					task.wait(0.1)
				end
				musicPlayer:Stop()
				task.wait(2)
			end
		end
	end)
end

function Sfx.setMusic(on)
	musicOn = on
	applyVolumes()
end

function Sfx.setEffects(on)
	effectsOn = on
	applyVolumes()
end

function Sfx.musicIsOn()
	return musicOn
end

function Sfx.effectsAreOn()
	return effectsOn
end

-- Turn the music down for a while (weather events), 1 = normal.
function Sfx.duck(share)
	duck = share
	applyVolumes()
end

-- Dip the music ~30% for under a second so a big reward sound stands out.
local dipToken = 0
function Sfx.dip(seconds)
	dipToken += 1
	local mine = dipToken
	dipShare = 0.7
	applyVolumes()
	task.delay(seconds or 0.8, function()
		if dipToken == mine then
			dipShare = 1
			applyVolumes()
		end
	end)
end

applyVolumes()
return Sfx
