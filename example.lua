local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ArchIsDead/4ndra-community/refs/heads/main/Sfix.lua"))()

local Window = Library:window({ name = "Sfix", suffix = "v1.0.0" })

local Combat, Visuals, Misc = Window:tab({
	name = "Main",
	icon = "home",
	tabs = { "Combat", "Visuals", "Misc" },
})

local CombatCol = Combat:column()
local Aimbot = CombatCol:section({ name = "Aimbot", icon = "crosshair" })

local AimToggle = Aimbot:toggle({
	name = "Enable",
	default = false,
	flag = "aim_enabled",
	callback = function(State) print("Aimbot enabled:", State) end,
})

AimToggle:colorpicker({ name = "FOV Color", default = Color3.fromRGB(66, 133, 255) })

local AimSettings = AimToggle:settings()
AimSettings:slider({ name = "FOV", min = 10, max = 360, default = 120, flag = "aim_fov" })
AimSettings:slider({ name = "Smoothness", min = 1, max = 20, decimals = 1, default = 6, flag = "aim_smooth" })
AimSettings:dropdown({ name = "Hitbox", items = { "Head", "Torso" }, default = "Head", flag = "aim_hitbox" })

Aimbot:keybind({
	name = "Aim Key",
	default = Enum.KeyCode.E,
	mode = "Hold",
	flag = "aim_key",
	callback = function(State, KeyCode) print("Aim key state:", State) end,
})

local VisualsCol = Visuals:column()
local Esp = VisualsCol:section({ name = "ESP", icon = "eye" })

local EspHandle = Window:esp_manager({ name = "ESP" })

Esp:colorpicker({
	name = "Box Color",
	default = Color3.fromRGB(90, 255, 90),
	alpha = true,
	default_alpha = 1,
	flag = "esp_box_color",
	callback = function(Color, Alpha) print("Box color:", Color, Alpha) end,
})

Esp:image({
	image = 0,
	height = 110,
	caption = "ESP preview",
})

local MiscCol = Misc:column()
local General = MiscCol:section({ name = "General", icon = "settings" })

General:button({
	name = "Reset Settings",
	callback = function() print("Settings reset") end,
})

General:button_row(
	{ name = "Save", callback = function() print("Saved") end },
	{ name = "Load", callback = function() print("Loaded") end }
)

General:textbox({
	name = "Clan Tag",
	placeholder = "<3",
	flag = "clan_tag",
	callback = function(Text) print("Clan tag:", Text) end,
})

local IntroVideo = General:video({
	video = 0,
	height = 160,
	loop = true,
	autoplay = false,
	volume = 0.4,
	caption = "How to use this menu",
})

local Info = General:label({
	name = "Changes apply instantly, no rejoin needed.",
	info = true,
})

local Presets = General:list({
	options = { "Legit", "Rage", "Safe" },
	flag = "preset",
	callback = function(Name) print("Preset:", Name) end,
})

General:button({
	name = "Toggle Video Section",
	callback = function() IntroVideo:toggle() end,
})

General:button({
	name = "Hide Info Label",
	callback = function() Info:hide() end,
})

Window:seperator({ name = "Players" })

local PlayerTab = Window:tab({ name = "Players", icon = "users" })
local PlayerCol = PlayerTab:column()
local PlayerSec = PlayerCol:section({ name = "Targets", icon = "users" })
PlayerSec:player_list()

Library:init_config(Window)

Library:notify({ name = "Sfix", info = "Loaded successfully" })
