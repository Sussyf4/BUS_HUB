-- SlimeHub Operation Z-Day runtime (SlimeHub ZDay 2.1) - standalone build
-- Game: Operation Z-Day  |  placeId 137591092988284  |  gameId 10774046818
-- Original runtime captured 2026-12-31; SlimeHub key system / loader removed for local use:
--   * getgenv().loaded guard replaced with __ZDayStandalone (so it never fights the hub flag);
--     if the window was destroyed, running the file again restarts it cleanly
--   * GameId redirect to the SlimeHub hub removed; no game id check at all (runs in any game)
--   * getgenv().SlimeKey requirement removed
--   * SlimeSession key watchdog (30 s) removed
--   * SlimeUI 2.0.0 embedded inline instead of fetched from the SlimeHub worker
--   * waits (up to 20 s) for Players.LocalPlayer before building the UI, so it is safe right after a teleport/join
--   * UI build errors are caught and the busy lock is released so the script can simply be run again
--   * queue_on_teleport reloads the local file ZDayStandalone.lua instead of the hub URL
-- All _S[n] string-table references were already replaced with decoded literals in the readable source.
local _i=getgenv()
if _i.__ZDayStandalone then
local _old=_i.SlimeZDay
local _alive=_old and _old.Z and type(_old.Z.Alive)=="function" and _old.Z.Alive()
if _alive then
local _w=_i.__SlimeUIWindow
if _w and not _w.Destroyed and not _w.Visible then pcall(function() _w:Toggle() end) end
warn("[ZDay] Already running. RightShift toggles the window.")
return
end
_i.__ZDayStandalone=nil
_i.__SlimeZDayBusy=nil
_i.__SlimeZDayQueued=nil
end
if _i.__SlimeZDayBusy and os.clock()-_i.__SlimeZDayBusy<30 then return end
_i.__SlimeZDayBusy=os.clock()
local _plr=game:GetService("Players")
local _wt=os.clock()
while not _plr.LocalPlayer and os.clock()-_wt<20 do task.wait(0.1) end
if not _plr.LocalPlayer then
warn("[ZDay] LocalPlayer not ready; run again in a moment.")
_i.__SlimeZDayBusy=nil
return
end
local _okUi,SlimeUI=pcall(function() return loadstring([===[
--[[
    SlimeUI 2.0.0
    Roblox UI library with a compact workspace and three palettes (Slime, Sakura, Blaze).
    https://github.com/SlimexDev/SlimeUI

    local SlimeUI = loadstring(game:HttpGet("<raw link to dist/SlimeUI2.lua>"))()
    local Window = SlimeUI:CreateWindow({ Title = "My Hub", Palette = "Slime" })  -- or "Sakura" / "Blaze"
]]

-- >>> Core.lua
---------------------------------------------------------------------
-- Core: library table, services, fonts, shared colours
---------------------------------------------------------------------
local SlimeUI = {
    Version = "2.0.0",
    Author = "SlimexDev",
    Repository = "https://github.com/SlimexDev/SlimeUI",
    -- the Slime Hub logo is downloaded from here once (SlimeUI/assets/logo.png) when a window has no Logo
    AssetsUrl = "https://slimehub.dev/",
    Folder = "SlimeUI",
    Flags = {},
    Options = {},
    KeyInfo = nil,
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local env = (typeof(getgenv) == "function" and getgenv()) or _G
local NSK = NumberSequenceKeypoint.new
local CSK = ColorSequenceKeypoint.new
local RGB = Color3.fromRGB

local W_REG, W_MED, W_SEMI, W_BOLD =
    Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold
-- Font families: Roblox fonts until Fonts.Load() (Fonts.lua) swaps in the web fonts
-- Chakra Petch (titles), Barlow (body) and JetBrains Mono (numbers, chips)
local Fonts = {
    Body = "rbxasset://fonts/families/BuilderSans.json",
    Title = "rbxasset://fonts/families/BuilderSans.json",
    Mono = "rbxasset://fonts/families/RobotoMono.json",
    Scale = {},
    Space = {},
    Adv = {},
}

-- Body font in a weight (titles use Theme.Style.Title, numbers and chips Theme.Style.Mono)
local function F(weight, family)
    return Font.new(family or Fonts.Body, weight or W_REG)
end

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local RED = RGB(255, 92, 92)
local AMBER = RGB(255, 210, 63)

-- >>> Icons.lua
---------------------------------------------------------------------
-- Icons (Lucide)
---------------------------------------------------------------------
local IconIds = {
    ["accessibility"]=10709751939,["activity"]=10709752035,["air-vent"]=10709752131,["airplay"]=10709752254,["alarm-check"]=10709752405,["alarm-clock"]=10709752630,
    ["alarm-clock-off"]=10709752508,["alarm-minus"]=10709752732,["alarm-plus"]=10709752825,["album"]=10709752906,["alert-circle"]=10709752996,["alert-octagon"]=10709753064,
    ["alert-triangle"]=10709753149,["align-center"]=10709753570,["align-center-horizontal"]=10709753272,["align-center-vertical"]=10709753421,["align-end-horizontal"]=10709753692,["align-end-vertical"]=10709753808,
    ["align-horizontal-distribute-center"]=10747779791,["align-horizontal-distribute-end"]=10747784534,["align-horizontal-distribute-start"]=10709754118,["align-horizontal-justify-center"]=10709754204,["align-horizontal-justify-end"]=10709754317,["align-horizontal-justify-start"]=10709754436,
    ["align-horizontal-space-around"]=10709754590,["align-horizontal-space-between"]=10709754749,["align-justify"]=10709759610,["align-left"]=10709759764,["align-right"]=10709759895,["align-start-horizontal"]=10709760051,
    ["align-start-vertical"]=10709760244,["align-vertical-distribute-center"]=10709760351,["align-vertical-distribute-end"]=10709760434,["align-vertical-distribute-start"]=10709760612,["align-vertical-justify-center"]=10709760814,["align-vertical-justify-end"]=10709761003,
    ["align-vertical-justify-start"]=10709761176,["align-vertical-space-around"]=10709761324,["align-vertical-space-between"]=10709761434,["anchor"]=10709761530,["angry"]=10709761629,["annoyed"]=10709761722,
    ["aperture"]=10709761813,["apple"]=10709761889,["archive"]=10709762233,["archive-restore"]=10709762058,["armchair"]=10709762327,["arrow-big-down"]=10747796644,
    ["arrow-big-left"]=10709762574,["arrow-big-right"]=10709762727,["arrow-big-up"]=10709762879,["arrow-down"]=10709767827,["arrow-down-circle"]=10709763034,["arrow-down-left"]=10709767656,
    ["arrow-down-right"]=10709767750,["arrow-left"]=10709768114,["arrow-left-circle"]=10709767936,["arrow-left-right"]=10709768019,["arrow-right"]=10709768347,["arrow-right-circle"]=10709768226,
    ["arrow-up"]=10709768939,["arrow-up-circle"]=10709768432,["arrow-up-down"]=10709768538,["arrow-up-left"]=10709768661,["arrow-up-right"]=10709768787,["asterisk"]=10709769095,
    ["at-sign"]=10709769286,["award"]=10709769406,["axe"]=10709769508,["axis-3d"]=10709769598,["baby"]=10709769732,["backpack"]=10709769841,
    ["baggage-claim"]=10709769935,["banana"]=10709770005,["banknote"]=10709770178,["bar-chart"]=10709773755,["bar-chart-2"]=10709770317,["bar-chart-3"]=10709770431,
    ["bar-chart-4"]=10709770560,["bar-chart-horizontal"]=10709773669,["barcode"]=10747360675,["baseline"]=10709773863,["bath"]=10709773963,["battery"]=10709774640,
    ["battery-charging"]=10709774068,["battery-full"]=10709774206,["battery-low"]=10709774370,["battery-medium"]=10709774513,["beaker"]=10709774756,["bed"]=10709775036,
    ["bed-double"]=10709774864,["bed-single"]=10709774968,["beer"]=10709775167,["bell"]=10709775704,["bell-minus"]=10709775241,["bell-off"]=10709775320,
    ["bell-plus"]=10709775448,["bell-ring"]=10709775560,["bike"]=10709775894,["binary"]=10709776050,["bitcoin"]=10709776126,["bluetooth"]=10709776655,
    ["bluetooth-connected"]=10709776240,["bluetooth-off"]=10709776344,["bluetooth-searching"]=10709776501,["bold"]=10747813908,["bomb"]=10709781460,["bone"]=10709781605,
    ["book"]=10709781824,["book-open"]=10709781717,["bookmark"]=10709782154,["bookmark-minus"]=10709781919,["bookmark-plus"]=10709782044,["bot"]=10709782230,
    ["box"]=10709782497,["box-select"]=10709782342,["boxes"]=10709782582,["briefcase"]=10709782662,["brush"]=10709782758,["bug"]=10709782845,
    ["building"]=10709783051,["building-2"]=10709782939,["bus"]=10709783137,["cake"]=10709783217,["calculator"]=10709783311,["calendar"]=10709789505,
    ["calendar-check"]=10709783474,["calendar-check-2"]=10709783392,["calendar-clock"]=10709783577,["calendar-days"]=10709783673,["calendar-heart"]=10709783835,["calendar-minus"]=10709783959,
    ["calendar-off"]=10709788784,["calendar-plus"]=10709788937,["calendar-range"]=10709789053,["calendar-search"]=10709789200,["calendar-x"]=10709789407,["calendar-x-2"]=10709789329,
    ["camera"]=10709789686,["camera-off"]=10747822677,["car"]=10709789810,["carrot"]=10709789960,["cast"]=10709790097,["charge"]=10709790202,
    ["check"]=10709790644,["check-circle"]=10709790387,["check-circle-2"]=10709790298,["check-square"]=10709790537,["chef-hat"]=10709790757,["cherry"]=10709790875,
    ["chevron-down"]=10709790948,["chevron-first"]=10709791015,["chevron-last"]=10709791130,["chevron-left"]=10709791281,["chevron-right"]=10709791437,["chevron-up"]=10709791523,
    ["chevrons-down"]=10709796864,["chevrons-down-up"]=10709791632,["chevrons-left"]=10709797151,["chevrons-left-right"]=10709797006,["chevrons-right"]=10709797382,["chevrons-right-left"]=10709797274,
    ["chevrons-up"]=10709797622,["chevrons-up-down"]=10709797508,["chrome"]=10709797725,["circle"]=10709798174,["circle-dot"]=10709797837,["circle-ellipsis"]=10709797985,
    ["circle-slashed"]=10709798100,["citrus"]=10709798276,["clapperboard"]=10709798350,["clipboard"]=10709799288,["clipboard-check"]=10709798443,["clipboard-copy"]=10709798574,
    ["clipboard-edit"]=10709798682,["clipboard-list"]=10709798792,["clipboard-signature"]=10709798890,["clipboard-type"]=10709798999,["clipboard-x"]=10709799124,["clock"]=10709805144,
    ["clock-1"]=10709799535,["clock-10"]=10709799718,["clock-11"]=10709799818,["clock-12"]=10709799962,["clock-2"]=10709803876,["clock-3"]=10709803989,
    ["clock-4"]=10709804164,["clock-5"]=10709804291,["clock-6"]=10709804435,["clock-7"]=10709804599,["clock-8"]=10709804784,["clock-9"]=10709804996,
    ["cloud"]=10709806740,["cloud-cog"]=10709805262,["cloud-drizzle"]=10709805371,["cloud-fog"]=10709805477,["cloud-hail"]=10709805596,["cloud-lightning"]=10709805727,
    ["cloud-moon"]=10709805942,["cloud-moon-rain"]=10709805838,["cloud-off"]=10709806060,["cloud-rain"]=10709806277,["cloud-rain-wind"]=10709806166,["cloud-snow"]=10709806374,
    ["cloud-sun"]=10709806631,["cloud-sun-rain"]=10709806475,["cloudy"]=10709806859,["clover"]=10709806995,["code"]=10709810463,["code-2"]=10709807111,
    ["codepen"]=10709810534,["codesandbox"]=10709810676,["coffee"]=10709810814,["cog"]=10709810948,["coins"]=10709811110,["columns"]=10709811261,
    ["command"]=10709811365,["compass"]=10709811445,["component"]=10709811595,["concierge-bell"]=10709811706,["connection"]=10747361219,["contact"]=10709811834,
    ["contrast"]=10709811939,["cookie"]=10709812067,["copy"]=10709812159,["copyleft"]=10709812251,["copyright"]=10709812311,["corner-down-left"]=10709812396,
    ["corner-down-right"]=10709812485,["corner-left-down"]=10709812632,["corner-left-up"]=10709812784,["corner-right-down"]=10709812939,["corner-right-up"]=10709813094,["corner-up-left"]=10709813185,
    ["corner-up-right"]=10709813281,["cpu"]=10709813383,["croissant"]=10709818125,["crop"]=10709818245,["cross"]=10709818399,["crosshair"]=10709818534,
    ["crown"]=10709818626,["cup-soda"]=10709818763,["curly-braces"]=10709818847,["currency"]=10709818931,["database"]=10709818996,["delete"]=10709819059,
    ["diamond"]=10709819149,["dice-1"]=10709819266,["dice-2"]=10709819361,["dice-3"]=10709819508,["dice-4"]=10709819670,["dice-5"]=10709819801,
    ["dice-6"]=10709819896,["dices"]=10723343321,["diff"]=10723343416,["disc"]=10723343537,["divide"]=10723343805,["divide-circle"]=10723343636,
    ["divide-square"]=10723343737,["dollar-sign"]=10723343958,["download"]=10723344270,["download-cloud"]=10723344088,["droplet"]=10723344432,["droplets"]=10734883356,
    ["drumstick"]=10723344737,["edit"]=10734883598,["edit-2"]=10723344885,["edit-3"]=10723345088,["egg"]=10723345518,["egg-fried"]=10723345347,
    ["electricity"]=10723345749,["electricity-off"]=10723345643,["equal"]=10723345990,["equal-not"]=10723345866,["eraser"]=10723346158,["euro"]=10723346372,
    ["expand"]=10723346553,["external-link"]=10723346684,["eye"]=10723346959,["eye-off"]=10723346871,["factory"]=10723347051,["fan"]=10723354359,
    ["fast-forward"]=10723354521,["feather"]=10723354671,["figma"]=10723354801,["file"]=10723374641,["file-archive"]=10723354921,["file-audio"]=10723355148,
    ["file-audio-2"]=10723355026,["file-axis-3d"]=10723355272,["file-badge"]=10723355622,["file-badge-2"]=10723355451,["file-bar-chart"]=10723355887,["file-bar-chart-2"]=10723355746,
    ["file-box"]=10723355989,["file-check"]=10723356210,["file-check-2"]=10723356100,["file-clock"]=10723356329,["file-code"]=10723356507,["file-cog"]=10723356830,
    ["file-cog-2"]=10723356676,["file-diff"]=10723357039,["file-digit"]=10723357151,["file-down"]=10723357322,["file-edit"]=10723357495,["file-heart"]=10723357637,
    ["file-image"]=10723357790,["file-input"]=10723357933,["file-json"]=10723364435,["file-json-2"]=10723364361,["file-key"]=10723364605,["file-key-2"]=10723364515,
    ["file-line-chart"]=10723364725,["file-lock"]=10723364957,["file-lock-2"]=10723364861,["file-minus"]=10723365254,["file-minus-2"]=10723365086,["file-output"]=10723365457,
    ["file-pie-chart"]=10723365598,["file-plus"]=10723365877,["file-plus-2"]=10723365766,["file-question"]=10723365987,["file-scan"]=10723366167,["file-search"]=10723366550,
    ["file-search-2"]=10723366340,["file-signature"]=10723366741,["file-spreadsheet"]=10723366962,["file-symlink"]=10723367098,["file-terminal"]=10723367244,["file-text"]=10723367380,
    ["file-type"]=10723367606,["file-type-2"]=10723367509,["file-up"]=10723367734,["file-video"]=10723373884,["file-video-2"]=10723367834,["file-volume"]=10723374172,
    ["file-volume-2"]=10723374030,["file-warning"]=10723374276,["file-x"]=10723374544,["file-x-2"]=10723374378,["files"]=10723374759,["film"]=10723374981,
    ["filter"]=10723375128,["fingerprint"]=10723375250,["flag"]=10723375890,["flag-off"]=10723375443,["flag-triangle-left"]=10723375608,["flag-triangle-right"]=10723375727,
    ["flame"]=10723376114,["flashlight"]=10723376471,["flashlight-off"]=10723376365,["flask-conical"]=10734883986,["flask-round"]=10723376614,["flip-horizontal"]=10723376884,
    ["flip-horizontal-2"]=10723376745,["flip-vertical"]=10723377138,["flip-vertical-2"]=10723377026,["flower"]=10747830374,["flower-2"]=10723377305,["focus"]=10723377537,
    ["folder"]=10723387563,["folder-archive"]=10723384478,["folder-check"]=10723384605,["folder-clock"]=10723384731,["folder-closed"]=10723384893,["folder-cog"]=10723385213,
    ["folder-cog-2"]=10723385036,["folder-down"]=10723385338,["folder-edit"]=10723385445,["folder-heart"]=10723385545,["folder-input"]=10723385721,["folder-key"]=10723385848,
    ["folder-lock"]=10723386005,["folder-minus"]=10723386127,["folder-open"]=10723386277,["folder-output"]=10723386386,["folder-plus"]=10723386531,["folder-search"]=10723386787,
    ["folder-search-2"]=10723386674,["folder-symlink"]=10723386930,["folder-tree"]=10723387085,["folder-up"]=10723387265,["folder-x"]=10723387448,["folders"]=10723387721,
    ["form-input"]=10723387841,["forward"]=10723388016,["frame"]=10723394389,["framer"]=10723394565,["frown"]=10723394681,["fuel"]=10723394846,
    ["function-square"]=10723395041,["gamepad"]=10723395457,["gamepad-2"]=10723395215,["gauge"]=10723395708,["gavel"]=10723395896,["gem"]=10723396000,
    ["ghost"]=10723396107,["gift"]=10723396402,["gift-card"]=10723396225,["git-branch"]=10723396676,["git-branch-plus"]=10723396542,["git-commit"]=10723396812,
    ["git-compare"]=10723396954,["git-fork"]=10723397049,["git-merge"]=10723397165,["git-pull-request"]=10723397431,["git-pull-request-closed"]=10723397268,["git-pull-request-draft"]=10734884302,
    ["glass"]=10723397788,["glass-2"]=10723397529,["glass-water"]=10723397678,["glasses"]=10723397895,["globe"]=10723404337,["globe-2"]=10723398002,
    ["grab"]=10723404472,["graduation-cap"]=10723404691,["grape"]=10723404822,["grid"]=10723404936,["grip-horizontal"]=10723405089,["grip-vertical"]=10723405236,
    ["hammer"]=10723405360,["hand"]=10723405649,["hand-metal"]=10723405508,["hard-drive"]=10723405749,["hard-hat"]=10723405859,["hash"]=10723405975,
    ["haze"]=10723406078,["headphones"]=10723406165,["heart"]=10723406885,["heart-crack"]=10723406299,["heart-handshake"]=10723406480,["heart-off"]=10723406662,
    ["heart-pulse"]=10723406795,["help-circle"]=10723406988,["hexagon"]=10723407092,["highlighter"]=10723407192,["history"]=10723407335,["home"]=10723407389,
    ["hourglass"]=10723407498,["ice-cream"]=10723414308,["image"]=10723415040,["image-minus"]=10723414487,["image-off"]=10723414677,["image-plus"]=10723414827,
    ["import"]=10723415205,["inbox"]=10723415335,["indent"]=10723415494,["indian-rupee"]=10723415642,["infinity"]=10723415766,["info"]=10723415903,
    ["inspect"]=10723416057,["italic"]=10723416195,["japanese-yen"]=10723416363,["joystick"]=10723416527,["key"]=10723416652,["keyboard"]=10723416765,
    ["lamp"]=10723417513,["lamp-ceiling"]=10723416922,["lamp-desk"]=10723417016,["lamp-floor"]=10723417131,["lamp-wall-down"]=10723417240,["lamp-wall-up"]=10723417356,
    ["landmark"]=10723417608,["languages"]=10723417703,["laptop"]=10723423881,["laptop-2"]=10723417797,["lasso"]=10723424235,["lasso-select"]=10723424058,
    ["laugh"]=10723424372,["layers"]=10723424505,["layout"]=10723425376,["layout-dashboard"]=10723424646,["layout-grid"]=10723424838,["layout-list"]=10723424963,
    ["layout-template"]=10723425187,["leaf"]=10723425539,["library"]=10723425615,["life-buoy"]=10723425685,["lightbulb"]=10723425852,["lightbulb-off"]=10723425762,
    ["line-chart"]=10723426393,["link"]=10723426722,["link-2"]=10723426595,["link-2-off"]=10723426513,["list"]=10723433811,["list-checks"]=10734884548,
    ["list-end"]=10723426886,["list-minus"]=10723426986,["list-music"]=10723427081,["list-ordered"]=10723427199,["list-plus"]=10723427334,["list-start"]=10723427494,
    ["list-video"]=10723427619,["list-x"]=10723433655,["loader"]=10723434070,["loader-2"]=10723433935,["locate"]=10723434557,["locate-fixed"]=10723434236,
    ["locate-off"]=10723434379,["lock"]=10723434711,["log-in"]=10723434830,["log-out"]=10723434906,["luggage"]=10723434993,["magnet"]=10723435069,
    ["mail"]=10734885430,["mail-check"]=10723435182,["mail-minus"]=10723435261,["mail-open"]=10723435342,["mail-plus"]=10723435443,["mail-question"]=10723435515,
    ["mail-search"]=10734884739,["mail-warning"]=10734885015,["mail-x"]=10734885247,["mails"]=10734885614,["map"]=10734886202,["map-pin"]=10734886004,
    ["map-pin-off"]=10734885803,["maximize"]=10734886735,["maximize-2"]=10734886496,["medal"]=10734887072,["megaphone"]=10734887454,["megaphone-off"]=10734887311,
    ["meh"]=10734887603,["menu"]=10734887784,["message-circle"]=10734888000,["message-square"]=10734888228,["mic"]=10734888864,["mic-2"]=10734888430,
    ["mic-off"]=10734888646,["microscope"]=10734889106,["microwave"]=10734895076,["milestone"]=10734895310,["minimize"]=10734895698,["minimize-2"]=10734895530,
    ["minus"]=10734896206,["minus-circle"]=10734895856,["minus-square"]=10734896029,["monitor"]=10734896881,["monitor-off"]=10734896360,["monitor-speaker"]=10734896512,
    ["moon"]=10734897102,["more-horizontal"]=10734897250,["more-vertical"]=10734897387,["mountain"]=10734897956,["mountain-snow"]=10734897665,["mouse"]=10734898592,
    ["mouse-pointer"]=10734898476,["mouse-pointer-2"]=10734898194,["mouse-pointer-click"]=10734898355,["move"]=10734900011,["move-3d"]=10734898756,["move-diagonal"]=10734899164,
    ["move-diagonal-2"]=10734898934,["move-horizontal"]=10734899414,["move-vertical"]=10734899821,["music"]=10734905958,["music-2"]=10734900215,["music-3"]=10734905665,
    ["music-4"]=10734905823,["navigation"]=10734906744,["navigation-2"]=10734906332,["navigation-2-off"]=10734906144,["navigation-off"]=10734906580,["network"]=10734906975,
    ["newspaper"]=10734907168,["octagon"]=10734907361,["option"]=10734907649,["outdent"]=10734907933,["package"]=10734909540,["package-2"]=10734908151,
    ["package-check"]=10734908384,["package-minus"]=10734908626,["package-open"]=10734908793,["package-plus"]=10734909016,["package-search"]=10734909196,["package-x"]=10734909375,
    ["paint-bucket"]=10734909847,["paintbrush"]=10734910187,["paintbrush-2"]=10734910030,["palette"]=10734910430,["palmtree"]=10734910680,["paperclip"]=10734910927,
    ["party-popper"]=10734918735,["pause"]=10734919336,["pause-circle"]=10735024209,["pause-octagon"]=10734919143,["pen-tool"]=10734919503,["pencil"]=10734919691,
    ["percent"]=10734919919,["person-standing"]=10734920149,["phone"]=10734921524,["phone-call"]=10734920305,["phone-forwarded"]=10734920508,["phone-incoming"]=10734920694,
    ["phone-missed"]=10734920845,["phone-off"]=10734921077,["phone-outgoing"]=10734921288,["pie-chart"]=10734921727,["piggy-bank"]=10734921935,["pin"]=10734922324,
    ["pin-off"]=10734922180,["pipette"]=10734922497,["pizza"]=10734922774,["plane"]=10734922971,["play"]=10734923549,["play-circle"]=10734923214,
    ["plus"]=10734924532,["plus-circle"]=10734923868,["plus-square"]=10734924219,["podcast"]=10734929553,["pointer"]=10734929723,["pound-sterling"]=10734929981,
    ["power"]=10734930466,["power-off"]=10734930257,["printer"]=10734930632,["puzzle"]=10734930886,["quote"]=10734931234,["radio"]=10734931596,
    ["radio-receiver"]=10734931402,["rectangle-horizontal"]=10734931777,["rectangle-vertical"]=10734932081,["recycle"]=10734932295,["redo"]=10734932822,["redo-2"]=10734932586,
    ["refresh-ccw"]=10734933056,["refresh-cw"]=10734933222,["refrigerator"]=10734933465,["regex"]=10734933655,["repeat"]=10734933966,["repeat-1"]=10734933826,
    ["reply"]=10734934252,["reply-all"]=10734934132,["rewind"]=10734934347,["rocket"]=10734934585,["rocking-chair"]=10734939942,["rotate-3d"]=10734940107,
    ["rotate-ccw"]=10734940376,["rotate-cw"]=10734940654,["rss"]=10734940825,["ruler"]=10734941018,["russian-ruble"]=10734941199,["sailboat"]=10734941354,
    ["save"]=10734941499,["scale"]=10734941912,["scale-3d"]=10734941739,["scaling"]=10734942072,["scan"]=10734942565,["scan-face"]=10734942198,
    ["scan-line"]=10734942351,["scissors"]=10734942778,["screen-share"]=10734943193,["screen-share-off"]=10734942967,["scroll"]=10734943448,["search"]=10734943674,
    ["send"]=10734943902,["separator-horizontal"]=10734944115,["separator-vertical"]=10734944326,["server"]=10734949856,["server-cog"]=10734944444,["server-crash"]=10734944554,
    ["server-off"]=10734944668,["settings"]=10734950309,["settings-2"]=10734950020,["share"]=10734950813,["share-2"]=10734950553,["sheet"]=10734951038,
    ["shield"]=10734951847,["shield-alert"]=10734951173,["shield-check"]=10734951367,["shield-close"]=10734951535,["shield-off"]=10734951684,["shirt"]=10734952036,
    ["shopping-bag"]=10734952273,["shopping-cart"]=10734952479,["shovel"]=10734952773,["shower-head"]=10734952942,["shrink"]=10734953073,["shrub"]=10734953241,
    ["shuffle"]=10734953451,["sidebar"]=10734954301,["sidebar-close"]=10734953715,["sidebar-open"]=10734954000,["sigma"]=10734954538,["signal"]=10734961133,
    ["signal-high"]=10734954807,["signal-low"]=10734955080,["signal-medium"]=10734955336,["signal-zero"]=10734960878,["siren"]=10734961284,["skip-back"]=10734961526,
    ["skip-forward"]=10734961809,["skull"]=10734962068,["slack"]=10734962339,["slash"]=10734962600,["slice"]=10734963024,["sliders"]=10734963400,
    ["sliders-horizontal"]=10734963191,["smartphone"]=10734963940,["smartphone-charging"]=10734963671,["smile"]=10734964441,["smile-plus"]=10734964188,["snowflake"]=10734964600,
    ["sofa"]=10734964852,["sort-asc"]=10734965115,["sort-desc"]=10734965287,["speaker"]=10734965419,["sprout"]=10734965572,["square"]=10734965702,
    ["star"]=10734966248,["star-half"]=10734965897,["star-off"]=10734966097,["stethoscope"]=10734966384,["sticker"]=10734972234,["sticky-note"]=10734972463,
    ["stop-circle"]=10734972621,["stretch-horizontal"]=10734972862,["stretch-vertical"]=10734973130,["strikethrough"]=10734973290,["subscript"]=10734973457,["sun"]=10734974297,
    ["sun-dim"]=10734973645,["sun-medium"]=10734973778,["sun-moon"]=10734973999,["sun-snow"]=10734974130,["sunrise"]=10734974522,["sunset"]=10734974689,
    ["superscript"]=10734974850,["swiss-franc"]=10734975024,["switch-camera"]=10734975214,["sword"]=10734975486,["swords"]=10734975692,["syringe"]=10734975932,
    ["table"]=10734976230,["table-2"]=10734976097,["tablet"]=10734976394,["tag"]=10734976528,["tags"]=10734976739,["target"]=10734977012,
    ["tent"]=10734981750,["terminal"]=10734982144,["terminal-square"]=10734981995,["text-cursor"]=10734982395,["text-cursor-input"]=10734982297,["thermometer"]=10734983134,
    ["thermometer-snowflake"]=10734982571,["thermometer-sun"]=10734982771,["thumbs-down"]=10734983359,["thumbs-up"]=10734983629,["ticket"]=10734983868,["timer"]=10734984606,
    ["timer-off"]=10734984138,["timer-reset"]=10734984355,["toggle-left"]=10734984834,["toggle-right"]=10734985040,["tornado"]=10734985247,["toy-brick"]=10747361919,
    ["train"]=10747362105,["trash"]=10747362393,["trash-2"]=10747362241,["tree-deciduous"]=10747362534,["tree-pine"]=10747362748,["trees"]=10747363016,
    ["trending-down"]=10747363205,["trending-up"]=10747363465,["triangle"]=10747363621,["trophy"]=10747363809,["truck"]=10747364031,["tv"]=10747364593,
    ["tv-2"]=10747364302,["type"]=10747364761,["umbrella"]=10747364971,["underline"]=10747365191,["undo"]=10747365484,["undo-2"]=10747365359,
    ["unlink"]=10747365771,["unlink-2"]=10747397871,["unlock"]=10747366027,["upload"]=10747366434,["upload-cloud"]=10747366266,["usb"]=10747366606,
    ["user"]=10747373176,["user-check"]=10747371901,["user-cog"]=10747372167,["user-minus"]=10747372346,["user-plus"]=10747372702,["user-x"]=10747372992,
    ["users"]=10747373426,["utensils"]=10747373821,["utensils-crossed"]=10747373629,["venetian-mask"]=10747374003,["verified"]=10747374131,["vibrate"]=10747374489,
    ["vibrate-off"]=10747374269,["video"]=10747374938,["video-off"]=10747374721,["view"]=10747375132,["voicemail"]=10747375281,["volume"]=10747376008,
    ["volume-1"]=10747375450,["volume-2"]=10747375679,["volume-x"]=10747375880,["wallet"]=10747376205,["wand"]=10747376565,["wand-2"]=10747376349,
    ["watch"]=10747376722,["waves"]=10747376931,["webcam"]=10747381992,["wifi"]=10747382504,["wifi-off"]=10747382268,["wind"]=10747382750,
    ["wrap-text"]=10747383065,["wrench"]=10747383470,["x"]=10747384394,["x-circle"]=10747383819,["x-octagon"]=10747384037,["x-square"]=10747384217,
    ["zoom-in"]=10747384552,["zoom-out"]=10747384679,
}
SlimeUI.Icons = IconIds

-- Newer Lucide names -> names in this icon set
local IconAliases = {
    ["circle-check"] = "check-circle",
    ["circle-x"] = "x-circle",
    ["triangle-alert"] = "alert-triangle",
    ["key-round"] = "key",
    ["house"] = "home",
    ["gear"] = "settings",
    ["close"] = "x",
    ["discord"] = "message-circle",
    ["discord-lg"] = "message-circle",
}

local function GetIcon(name)
    if name == nil or name == "" then
        return nil
    end
    if type(name) == "number" then
        return "rbxassetid://" .. name
    end
    name = tostring(name)
    if string.find(name, "rbxasset", 1, true) then
        return name
    end
    local key = (string.gsub(string.lower(name), "^lucide%-", ""))
    local make = SlimeUI.ImageIcons and SlimeUI.ImageIcons[key]
    local img = make and make()
    if img then
        return img
    end
    local id = IconIds[key] or IconIds[IconAliases[key] or ""]
    return id and ("rbxassetid://" .. id) or nil
end

function SlimeUI:GetIcon(name)
    return GetIcon(name)
end

-- >>> Util.lua
---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
-- Letter spacing like CSS letter-spacing (em): a small RichText space after each letter.
-- Set with New({ ... }); later text changes go through Track(label, text).
local function Track(obj, text)
    text = tostring(text or "")
    local em = obj:GetAttribute("Tracking")
    obj:SetAttribute("PlainText", text)
    if type(em) ~= "number" or em <= 0 or text == "" then
        obj.Text = text
        return
    end
    local adv = Fonts.Space[obj.FontFace.Family] or 250
    local gap = '<font size="' .. math.max(1, math.floor(em * 1000 / adv * obj.TextSize + 0.5)) .. '"> </font>'
    local out = {}
    for _, c in utf8.codes(text) do
        local ch = utf8.char(c)
        table.insert(out, (ch == "&" and "&amp;") or (ch == "<" and "&lt;") or (ch == ">" and "&gt;") or ch)
    end
    obj.RichText = true
    obj.Text = table.concat(out, gap)
end

-- TextSize is given in CSS pixels (as in the mockups): web fonts are scaled to match (Fonts.Px)
local function New(class, props, children)
    local obj = Instance.new(class)
    local parent
    props = props or {}
    local face = props.FontFace
    local scale = face and props.TextSize and Fonts.Scale[face.Family]
    for k, v in pairs(props) do
        if k == "Parent" then
            parent = v
        elseif k == "Tracking" then
            obj:SetAttribute("Tracking", v)
        elseif scale and k == "TextSize" then
            obj.TextSize = math.min(100, math.floor(v * scale + 0.5))
        else
            obj[k] = v
        end
    end
    if props.Tracking then
        Track(obj, props.Text or "")
        obj:GetPropertyChangedSignal("TextSize"):Connect(function()
            Track(obj, obj:GetAttribute("PlainText"))
        end)
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- Corner(12) = 12 px, Corner("full") = pill / circle, Corner(0.5, true) = 50 % of the short side
local function Corner(r, scale)
    if r == "full" then
        return New("UICorner", { CornerRadius = UDim.new(1, 0) })
    end
    if scale then
        return New("UICorner", { CornerRadius = UDim.new(r, 0) })
    end
    return New("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function Stroke(color, transparency, thickness, parent)
    return New("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Pad(t, r, b, l)
    return New("UIPadding", {
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0),
    })
end

local function List(padding, direction, halign, valign)
    return New("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = valign or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function Tween(obj, time, props, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- Back and forth forever (bobbing, pulsing)
local function Loop(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    t:Play()
    return t
end

-- One way forever (scrolling waves, moving grids)
local function Scroll(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), props)
    t:Play()
    return t
end

local function Text(props, children)
    props.BackgroundTransparency = 1
    props.FontFace = props.FontFace or F(W_REG)
    props.TextSize = props.TextSize or 14
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props, children)
end

local function Icon(name, props)
    props.BackgroundTransparency = 1
    props.Image = GetIcon(name) or ""
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function Trim(s)
    s = tostring(s or "")
    s = (string.gsub(s, "^%s+", ""))
    return (string.gsub(s, "%s+$", ""))
end

local function ViewportSize()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function IsTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Width of a text in pixels at a CSS size: kind = "title", "mono", "bold", "semi", else body.
-- Web fonts use their advance tables (Fonts.Adv), Roblox fonts ask TextService. em = letter spacing.
local function TextWidth(text, size, kind, em)
    text = tostring(text)
    if em and em > 0 and #text > 1 then
        return TextWidth(text, size, kind) + math.ceil(em * size * (utf8.len(text) or #text))
    end
    local adv = Fonts.Adv[kind or "body"] or (kind ~= "title" and kind ~= "mono" and Fonts.Adv.body)
    if adv then
        local sum = 0
        for i = 1, #text do
            local b = string.byte(text, i)
            if b < 128 then
                sum += adv[b - 31] or adv[1]
            elseif b >= 192 then
                sum += adv.Wide
            end
        end
        -- TextSize is whole pixels, so the drawn size is the rounded CSS size
        local k = adv.Scale or 1
        local drawn = math.min(100, math.floor(size * k + 0.5)) / k
        return math.ceil(sum / 1000 * drawn * (kind == "title" and 1.01 or 1.04) + 1)
    end
    if kind == "title" then
        local ok, v = pcall(function()
            return TextService:GetTextSize(text, size, Enum.Font.BuilderSansBold, Vector2.new(4000, 400)).X
        end)
        return math.ceil((ok and v or #text * size * 0.6) * 1.08)
    end
    local font = (kind == "mono" and Enum.Font.RobotoMono)
        or (kind == "bold" and Enum.Font.BuilderSansBold)
        or (kind == "semi" and Enum.Font.BuilderSansBold)
        or Enum.Font.BuilderSansMedium
    local ok, v = pcall(function()
        return TextService:GetTextSize(text, size, font, Vector2.new(4000, 400)).X
    end)
    return math.ceil(ok and v or #text * size * 0.55)
end

-- 352 -> "352", 12500 -> "12,500"; "short": 2540000 -> "2.54M", 75000 -> "75K"
local function FormatNumber(v, mode)
    v = tonumber(v) or 0
    local a = math.abs(v)
    if mode == "short" or (mode == nil and a >= 100000) then
        if a >= 1e9 then
            return string.format("%.2fB", v / 1e9)
        elseif a >= 1e7 then
            return string.format("%.1fM", v / 1e6)
        elseif a >= 1e6 then
            return string.format("%.2fM", v / 1e6)
        elseif a >= 1e4 then
            return string.format("%.0fK", v / 1e3)
        elseif a >= 1e3 then
            return string.format("%.1fK", v / 1e3)
        end
        return tostring(math.floor(v + 0.5))
    end
    local s = tostring(math.floor(v + 0.5))
    local k
    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

local function GuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(hui) == "Instance" and not hui:IsA("ScreenGui") then
        return hui
    end
    local ok2, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok2 and core then
        local can = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
        end)
        if can then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function NewScreenGui(name, order)
    local gui = New("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = order,
    })
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        end
    end)
    gui.Parent = GuiParent()
    return gui
end

local function EnsureFolder(path)
    if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then
        return
    end
    local acc = ""
    for part in string.gmatch(path, "[^/]+") do
        acc = acc == "" and part or (acc .. "/" .. part)
        pcall(function()
            if not isfolder(acc) then
                makefolder(acc)
            end
        end)
    end
end

local function ReadJSON(path)
    local ok, data = pcall(function()
        if typeof(isfile) ~= "function" or not isfile(path) then
            return nil
        end
        return HttpService:JSONDecode(readfile(path))
    end)
    return ok and type(data) == "table" and data or nil
end

local function WriteJSON(path, data)
    return (pcall(function()
        local folder = string.match(path, "^(.*)/[^/]+$")
        if folder then
            EnsureFolder(folder)
        end
        writefile(path, HttpService:JSONEncode(data))
    end))
end

-- Object returned when the key screen is closed: any field is a function that returns it again,
-- so `Window:Tab(...)` and friends never error in scripts that forget to check.
local Null
Null = setmetatable({}, {
    __index = function()
        return function()
            return Null
        end
    end,
})

-- >>> Theme.lua
---------------------------------------------------------------------
-- Style, palettes and the theme engine
-- One look (game HUD): dark navy panels with cut corners, Chakra Petch titles, mono numbers, accent gradients.
-- A palette only changes the accent (A -> B gradient, Ink on top of it, AText for accent text).
---------------------------------------------------------------------
local Styles = {
    HUD = {
        Name = "HUD",
        Size = Vector2.new(960, 600),
        SideW = 170,
        HeadH = 58,
        TabH = 39,
        TabGap = 4,
        R = { Window = 14, Card = 11, Tile = 9, Tab = 7, Search = 7, Button = 7, Field = 7, Menu = 10, Chip = 6 },
        Title = Font.new(Fonts.Title, W_BOLD),
        TitleItalic = Font.new(Fonts.Title, W_BOLD),
        Mono = Font.new(Fonts.Mono, W_MED),
        MonoBold = Font.new(Fonts.Mono, W_BOLD),
        C = {
            Window = RGB(9, 9, 12),
            Head = RGB(14, 14, 18),
            HeadB = RGB(14, 14, 18),
            Sidebar = RGB(14, 14, 18),
            SideLine = RGB(37, 37, 44),
            Plate = RGB(25, 25, 31),
            PlateHover = RGB(37, 37, 43),
            Card = RGB(17, 17, 21),
            CardLine = RGB(38, 38, 45),
            RowLine = RGB(34, 34, 39),
            Field = RGB(25, 25, 30),
            FieldLine = RGB(48, 48, 56),
            Inset = RGB(25, 25, 30),
            Control = RGB(27, 27, 33),
            Button = RGB(25, 25, 30),
            Hover = RGB(36, 36, 42),
            Track = RGB(56, 56, 63),
            Off = RGB(57, 57, 63),
            OffLine = RGB(57, 57, 63),
            KnobOff = RGB(244, 244, 248),
            Knob = RGB(255, 255, 255),
            Text = RGB(242, 242, 245),
            Heading = RGB(239, 239, 244),
            Label = RGB(197, 197, 208),
            Body = RGB(196, 196, 207),
            Sub = RGB(161, 161, 175),
            Faint = RGB(132, 132, 143),
            Ghost = RGB(29, 40, 67),
            Border = RGB(56, 56, 62),
            Edge = RGB(51, 51, 59),
            Chip = RGB(32, 32, 38),
            Menu = RGB(22, 22, 28),
            MenuLine = RGB(54, 54, 61),
            MenuSel = RGB(40, 40, 45),
            Island = RGB(17, 17, 22),
            IdleBg = RGB(27, 27, 34),
            Yellow = RGB(255, 210, 63),
            YellowInk = RGB(26, 19, 0),
            Danger = RGB(42, 21, 32),
            DangerText = RGB(255, 154, 166),
            Discord = RGB(124, 140, 255),
        },
    },
}
SlimeUI.Styles = Styles

SlimeUI.Palettes = {
    Order = { "Slime", "Sakura", "Blaze" },
    Slime = { A = RGB(61, 223, 172), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
    Sakura = { A = RGB(255, 111, 177), B = RGB(176, 123, 255), Ink = RGB(42, 6, 24), Text = RGB(255, 163, 207) },
    Blaze = { A = RGB(255, 138, 61), B = RGB(255, 207, 90), Ink = RGB(42, 20, 0), Text = RGB(255, 178, 127) },
}
-- names from older versions still work
local PaletteAlias = { Matrix = "Slime", Ocean = "Slime", Ice = "Slime", Berry = "Sakura", Neon = "Sakura", Honey = "Blaze", Ember = "Blaze" }

-- Theme.T holds the current colours: the style's tokens plus A, B, Ink, AText from the palette
local Theme = { Style = Styles.HUD, Palette = "Slime", T = {}, Binds = setmetatable({}, { __mode = "k" }), Hooks = {} }

function Theme.PaletteName(name)
    name = PaletteAlias[name or ""] or name
    local set = SlimeUI.Palettes
    return (type(name) == "string" and name ~= "Order" and set[name]) and name or nil
end

function Theme.Build(paletteName)
    local set = SlimeUI.Palettes
    local name = Theme.PaletteName(paletteName) or set.Order[1]
    local p = set[name]
    local T = table.clone(Styles.HUD.C)
    T.A, T.B, T.Ink, T.AText = p.A, p.B, p.Ink, p.Text
    Theme.Style = Styles.HUD
    Theme.Palette = name
    Theme.T = T
    return T
end

-- Bind(inst, { BackgroundColor3 = "Card", TextColor3 = function(T) return T.A end })
local function Bind(inst, map)
    Theme.Binds[inst] = map
    local T = Theme.T
    for prop, key in pairs(map) do
        local v
        if type(key) == "function" then
            v = key(T)
        else
            v = T[key]
        end
        if v ~= nil then
            inst[prop] = v
        end
    end
    return inst
end

-- Hook(fn): fn(T, animated) runs now and after every palette change
local function Hook(fn)
    table.insert(Theme.Hooks, fn)
    fn(Theme.T, false)
end

local function Repaint(animated)
    local T = Theme.T
    for inst, map in pairs(Theme.Binds) do
        if inst.Parent then
            local props = {}
            for prop, key in pairs(map) do
                local v
                if type(key) == "function" then
                    v = key(T)
                else
                    v = T[key]
                end
                props[prop] = v
            end
            if animated then
                Tween(inst, 0.35, props)
            else
                for p, v in pairs(props) do
                    inst[p] = v
                end
            end
        end
    end
    for _, fn in ipairs(Theme.Hooks) do
        pcall(fn, T, animated)
    end
end

-- A UIGradient in the accent colours that follows the palette
local function AccentGradient(parent, rotation)
    local g = New("UIGradient", { Rotation = rotation or 0, Parent = parent })
    Hook(function(T)
        g.Color = ColorSequence.new(T.A, T.B)
    end)
    return g
end

-- >>> Fonts.lua
---------------------------------------------------------------------
-- Web fonts: Chakra Petch (titles), Barlow (body), JetBrains Mono (numbers).
-- Downloaded once to SlimeUI/fonts, registered as font families every session.
-- Roblox sizes text by line height, CSS by em: Fonts.Scale turns a CSS size into a TextSize.
-- Any family that fails to load keeps the Roblox font (Sarpanch / BuilderSans / RobotoMono).
---------------------------------------------------------------------
Fonts.Dir = "SlimeUI/fonts"
Fonts.Files = {
    { Family = "ChakraPetch", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/chakrapetch/ChakraPetch-Bold.ttf" },
    { Family = "ChakraPetch", Face = "BoldItalic", Weight = 700, Style = "italic", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/chakrapetch/ChakraPetch-BoldItalic.ttf" },
    { Family = "Barlow", Face = "Medium", Weight = 500, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-Medium.ttf" },
    { Family = "Barlow", Face = "SemiBold", Weight = 600, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-SemiBold.ttf" },
    { Family = "Barlow", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-Bold.ttf" },
    { Family = "JetBrainsMono", Face = "Medium", Weight = 500, Style = "normal", Url = "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/ttf/JetBrainsMono-Medium.ttf" },
    { Family = "JetBrainsMono", Face = "Bold", Weight = 700, Style = "normal", Url = "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/ttf/JetBrainsMono-Bold.ttf" },
}
-- Kind: which Fonts field the family replaces. Scale: (ascender - descender) / units per em.
-- Adv: advance widths of ASCII 32..126 in units per 1000 em (TextWidth)
Fonts.Families = {
    ChakraPetch = {
        Kind = "Title",
        Scale = 1.3,
        Adv = {
            title = "272,274,460,717,637,875,662,256,348,348,349,564,238,432,238,522,652,382,574,603,579,606,622,522,638,627,232,232,614,564,614,562,835,646,670,655,688,606,576,676,698,276,580,651,561,801,697,700,646,700,675,637,584,700,650,879,652,634,592,344,537,344,657,482,240,575,600,558,602,583,400,602,594,272,287,567,262,861,592,592,602,595,409,536,414,591,510,729,528,593,498,377,264,377,586",
        },
    },
    Barlow = {
        Kind = "Body",
        Scale = 1.2,
        Adv = {
            body = "200,328,297,669,563,839,675,145,291,291,398,495,264,400,275,426,566,352,544,524,570,523,523,481,527,525,348,312,495,495,495,482,823,630,624,607,618,598,565,613,645,260,579,616,570,715,673,622,593,582,613,588,574,641,601,878,604,585,551,393,426,393,458,498,209,517,553,526,553,536,367,543,542,255,248,512,235,826,542,555,558,558,371,487,369,538,491,743,499,476,451,329,179,329,513",
            semi = "200,335,325,677,567,833,688,155,316,316,398,491,265,404,273,447,568,353,551,531,585,530,529,488,533,527,355,314,491,491,491,500,821,648,622,608,618,592,563,613,637,262,581,620,571,715,669,621,595,587,613,591,579,636,610,878,616,599,554,403,447,403,465,509,219,522,559,531,559,541,376,549,544,255,251,522,239,829,544,556,563,563,376,493,374,541,504,761,516,489,455,350,190,350,522",
            bold = "200,344,359,687,572,825,705,168,347,347,399,486,265,409,270,473,570,354,560,540,605,539,537,496,541,531,364,316,486,486,486,521,819,671,620,608,618,584,560,612,628,263,583,626,572,715,665,621,597,593,614,595,585,629,622,877,631,617,557,416,473,416,473,523,233,528,566,537,566,546,387,556,547,255,254,533,244,835,547,557,568,568,383,502,380,545,520,783,538,504,460,376,203,376,534",
        },
    },
    JetBrainsMono = { Kind = "Mono", Scale = 1.32, Adv = { mono = 600 } },
}

-- CSS size -> TextSize for a font (for labels whose size changes after they are made)
function Fonts.Px(size, face)
    local k = face and Fonts.Scale[face.Family]
    return k and math.min(100, math.floor(size * k + 0.5)) or size
end

local function FontTable(spec)
    local t = {}
    if type(spec) == "number" then
        for i = 1, 95 do
            t[i] = spec
        end
        t.Wide = spec
        return t
    end
    for v in string.gmatch(spec, "%d+") do
        table.insert(t, tonumber(v))
    end
    t.Wide = 1000
    return t
end

-- Register fonts already cached on disk (0ms network) and download missing ones in background.
function Fonts.Fetch()
    if typeof(writefile) ~= "function" or typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return {}
    end
    EnsureFolder(Fonts.Dir)
    local missing = {}
    for _, f in ipairs(Fonts.Files) do
        local path = Fonts.Dir .. "/" .. f.Family .. "-" .. f.Face .. ".ttf"
        f.Path = path
        local have = false
        pcall(function()
            have = isfile(path)
        end)
        if not have then
            table.insert(missing, f)
        end
    end
    if #missing > 0 and not Fonts._bgFetching then
        Fonts._bgFetching = true
        task.spawn(function()
            for _, f in ipairs(missing) do
                pcall(function()
                    local data = game:HttpGet(f.Url)
                    if type(data) == "string" and #data > 10000 and string.sub(data, 1, 4) == "\0\1\0\0" then
                        writefile(f.Path, data)
                    end
                end)
            end
            Fonts._bgFetching = false
        end)
    end
    local ids = {}
    for family in pairs(Fonts.Families) do
        local faces = {}
        for _, f in ipairs(Fonts.Files) do
            if f.Family == family then
                local ok, asset = pcall(function()
                    return isfile(f.Path) and getcustomasset(f.Path) or nil
                end)
                if ok and asset then
                    table.insert(faces, { name = f.Face, weight = f.Weight, style = f.Style, assetId = asset })
                end
            end
        end
        if #faces > 0 then
            pcall(function()
                local json = Fonts.Dir .. "/" .. family .. ".json"
                writefile(json, HttpService:JSONEncode({ name = family, faces = faces }))
                ids[family] = getcustomasset(json)
            end)
        end
    end
    return ids
end

-- Builder Sans is the default. Legacy web fonts remain available via WebFonts = true.
function Fonts.Load(opts)
    if Fonts.Loaded or (opts and opts.WebFonts == false) or SlimeUI.WebFonts == false or not ((opts and opts.WebFonts) or SlimeUI.WebFonts) then
        return
    end
    local shared = rawget(env, "__SlimeUIFonts")
    if type(shared) ~= "table" then
        shared = {}
        env.__SlimeUIFonts = shared
        local ok, ids = pcall(Fonts.Fetch)
        shared.Ids = ok and ids or {}
    end
    Fonts.Loaded = true
    for family, info in pairs(Fonts.Families) do
        local id = shared.Ids and shared.Ids[family]
        if type(id) == "string" then
            Fonts[info.Kind] = id
            Fonts.Scale[id] = info.Scale
            for kind, spec in pairs(info.Adv) do
                local t = FontTable(spec)
                t.Scale = info.Scale
                Fonts.Adv[kind] = t
                Fonts.Space[id] = Fonts.Space[id] or t[1]
            end
        end
    end
    local H = Styles.HUD
    H.Title = Font.new(Fonts.Title, W_BOLD)
    H.TitleItalic = Font.new(Fonts.Title, W_BOLD)
    H.Mono = Font.new(Fonts.Mono, W_MED)
    H.MonoBold = Font.new(Fonts.Mono, W_BOLD)
end

-- >>> Shapes.lua
---------------------------------------------------------------------
-- Shapes: the HUD's cut corners, slanted plates, parallelograms and hexagons.
-- Each shape is a small white PNG made here (drawn at 2x, cached in SlimeUI/assets)
-- and 9-sliced under the frame. UI.Shape keeps the frame's own colour, transparency,
-- gradient and stroke working, so theme binds, hovers and tweens need no changes.
---------------------------------------------------------------------
local Shapes = { Dir = "SlimeUI/assets", K = 2, Version = 2 }

-- Pixels per CSS px of a shape's image. Slanted shapes (para, plate, hex) are sliced only
-- left to right, and Roblox draws such a slice at the image's own height whatever the
-- SliceScale: at 2x it showed only the top half of the shape. They are drawn 1:1 instead.
function Shapes.Kof(kind)
    return kind == "cut" and Shapes.K or 1
end

function Shapes.Ok()
    if Shapes._ok == nil then
        Shapes._ok = typeof(writefile) == "function" and typeof(isfile) == "function" and typeof(getcustomasset) == "function"
        if Shapes._ok then
            EnsureFolder(Shapes.Dir)
        end
    end
    return Shapes._ok and SlimeUI.ShapesEnabled ~= false
end

-- PNG writer: RGBA, no compression (stored deflate blocks)
function Shapes.Crc(s)
    local tbl = Shapes.CrcTable
    if not tbl then
        tbl = {}
        for i = 0, 255 do
            local c = i
            for _ = 1, 8 do
                if bit32.band(c, 1) == 1 then
                    c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
                else
                    c = bit32.rshift(c, 1)
                end
            end
            tbl[i] = c
        end
        Shapes.CrcTable = tbl
    end
    local crc = 0xFFFFFFFF
    for i = 1, #s do
        crc = bit32.bxor(tbl[bit32.band(bit32.bxor(crc, string.byte(s, i)), 0xFF)], bit32.rshift(crc, 8))
    end
    return bit32.bxor(crc, 0xFFFFFFFF)
end

function Shapes.Png(w, h, rows)
    local lines = table.create(h)
    for y = 1, h do
        lines[y] = "\0" .. rows[y]
    end
    local raw = table.concat(lines)
    local n = #raw
    local parts = { "\120\1" }
    local pos = 1
    while pos <= n do
        local len = math.min(65535, n - pos + 1)
        local final = (pos + len > n) and 1 or 0
        table.insert(parts, string.pack("<BI2I2", final, len, 65535 - len))
        table.insert(parts, string.sub(raw, pos, pos + len - 1))
        pos += len
    end
    local a, b = 1, 0
    for i = 1, n do
        a = (a + string.byte(raw, i)) % 65521
        b = (b + a) % 65521
    end
    table.insert(parts, string.pack(">I4", b * 65536 + a))
    local function chunk(kind, data)
        return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", Shapes.Crc(kind .. data))
    end
    return "\137PNG\r\n\26\n"
        .. chunk("IHDR", string.pack(">I4I4BBBBB", w, h, 8, 6, 0, 0, 0))
        .. chunk("IDAT", table.concat(parts))
        .. chunk("IEND", "")
end

-- a*x + b*y + c >= 0 inside; normalised so the value is the distance in pixels
local function Plane(a, b, c)
    local l = math.sqrt(a * a + b * b)
    return { a / l, b / l, c / l }
end

-- Half-planes of a shape in a w x h box (image pixels), moved by (ox, oy)
function Shapes.Planes(kind, w, h, p, ox, oy)
    ox, oy = ox or 0, oy or 0
    local list = { Plane(1, 0, 0), Plane(-1, 0, w), Plane(0, 1, 0), Plane(0, -1, h) }
    if kind == "cut" then
        local c = p.C
        if p.TL then
            table.insert(list, Plane(1, 1, -c))
        end
        if p.TR then
            table.insert(list, Plane(-1, 1, w - c))
        end
        if p.BR then
            table.insert(list, Plane(-1, -1, w + h - c))
        end
        if p.BL then
            table.insert(list, Plane(1, -1, h - c))
        end
    elseif kind == "para" or kind == "plate" then
        local s = p.S
        if kind == "para" then
            table.insert(list, Plane(h, s, -s * h))
        end
        table.insert(list, Plane(-h, -s, h * w))
    elseif kind == "hex" then
        local q, m = p.P, h / 2
        table.insert(list, Plane(m, q, -q * m))
        table.insert(list, Plane(m, -q, q * m))
        table.insert(list, Plane(-m, q, m * w - q * m))
        table.insert(list, Plane(-m, -q, m * w + q * m))
    end
    for _, pl in ipairs(list) do
        pl[3] -= pl[1] * ox + pl[2] * oy
    end
    return list
end

-- mode "fill", "line" (border `arg` pixels wide) or "glow" (fades out over `arg` pixels)
function Shapes.Render(w, h, planes, mode, arg)
    local rows = table.create(h)
    local px = table.create(w)
    local np = #planes
    for y = 0, h - 1 do
        local cy = y + 0.5
        for x = 0, w - 1 do
            local cx = x + 0.5
            local d = math.huge
            for i = 1, np do
                local pl = planes[i]
                local v = pl[1] * cx + pl[2] * cy + pl[3]
                if v < d then
                    d = v
                end
            end
            local a
            if mode == "line" then
                a = math.clamp(d + 0.5, 0, 1) - math.clamp(d - arg + 0.5, 0, 1)
            elseif mode == "glow" then
                if d >= 0 then
                    a = 1
                else
                    local t = math.max(0, 1 + d / arg)
                    a = t * t * t
                end
            else
                a = math.clamp(d + 0.5, 0, 1)
            end
            px[x + 1] = string.char(255, 255, 255, math.floor(a * 255 + 0.5))
        end
        rows[y + 1] = table.concat(px)
    end
    return Shapes.Png(w, h, rows)
end

-- Image for a shape: returns contentId, slice Rect (nil = stretch), image size in CSS px
-- kind: "cut" { C, TL, TR, BR, BL } | "para" { S } | "plate" { S } | "hex" { P }
-- size: element size in CSS px (W, H; nil when unknown), mode: fill / line / glow, arg: line width or glow radius
function Shapes.Get(kind, p, W, H, mode, arg)
    local K = Shapes.Kof(kind)
    local w, h, slice, pad
    pad = mode == "glow" and arg or 0
    if kind == "cut" then
        local c = p.C
        local s = 2 * c + 4
        if (W and W < s) or (H and H < s) then
            w, h = math.max(4, math.floor(W or s)), math.max(4, math.floor(H or s))
        else
            w, h = s, s
            slice = { c + 1, c + 1, c + 3, c + 3 }
        end
    else
        local edge = kind == "hex" and p.P or p.S
        local s = kind == "plate" and edge + 8 or 2 * edge + 4
        h = math.max(2, math.floor(H or 32))
        if W and W < s then
            w = math.max(2, math.floor(W))
        else
            w = s
            local x0 = kind == "plate" and 2 or edge + 1
            slice = { x0, 0, x0 + 2, h }
        end
    end
    local corners = kind == "cut" and ((p.TL and "a" or "") .. (p.TR and "b" or "") .. (p.BR and "c" or "") .. (p.BL and "d" or "")) or ""
    local name = string.format("v%d_%s%s_%s_%s_%dx%d_%s%s", Shapes.Version, kind, corners, tostring(p.C or p.S or p.P), mode, w, h, tostring(arg or 0), slice and "" or "x")
    name = string.gsub(name, "%.", "p")
    local cache = rawget(env, "__SlimeUIAssets")
    if type(cache) ~= "table" then
        cache = {}
        env.__SlimeUIAssets = cache
    end
    local id = cache[name]
    if id == nil then
        id = false
        pcall(function()
            local path = Shapes.Dir .. "/" .. name .. ".png"
            if not isfile(path) then
                local iw, ih = (w + 2 * pad) * K, (h + 2 * pad) * K
                local pk = { C = p.C and p.C * K, S = p.S and p.S * K, P = p.P and p.P * K, TL = p.TL, TR = p.TR, BR = p.BR, BL = p.BL }
                local planes = Shapes.Planes(kind, w * K, h * K, pk, pad * K, pad * K)
                writefile(path, Shapes.Render(iw, ih, planes, mode, (arg or 1) * K))
            end
            id = getcustomasset(path)
        end)
        cache[name] = id
    end
    if not id then
        return nil
    end
    local rect
    if slice and kind == "cut" then
        rect = Rect.new((slice[1] + pad) * K, (slice[2] + pad) * K, (slice[3] + pad) * K, (slice[4] + pad) * K)
    elseif slice then
        -- slanted shapes stretch only in the middle column, over the full height
        rect = Rect.new((slice[1] + pad) * K, 0, (slice[3] + pad) * K, (h + 2 * pad) * K)
    end
    return id, rect, K
end

-- 14 x 1 tile for dashed lines: a 6 px dash and an 8 px gap
function Shapes.Dash()
    if not Shapes.Ok() then
        return nil
    end
    if Shapes._dash == nil then
        Shapes._dash = false
        pcall(function()
            local path = Shapes.Dir .. "/v" .. Shapes.Version .. "_dash6_14.png"
            if not isfile(path) then
                writefile(path, Shapes.Png(14, 1, { string.rep("\255\255\255\255", 6) .. string.rep("\255\255\255\0", 8) }))
            end
            Shapes._dash = getcustomasset(path)
        end)
    end
    return Shapes._dash or nil
end

-- Diagonal stripes, as the mockup's repeating-linear-gradient(135deg, c 0 width, transparent width period):
-- a white n x n tile (n = period * sqrt 2, so the pattern repeats across tiles), anti-aliased
function Shapes.Stripes(period, width)
    if not Shapes.Ok() then
        return nil
    end
    local n = math.floor(period * math.sqrt(2) + 0.5)
    local key = "stripes" .. period .. "_" .. width
    Shapes._img = Shapes._img or {}
    if Shapes._img[key] == nil then
        Shapes._img[key] = false
        pcall(function()
            local K = Shapes.K
            local path = string.format("%s/v%d_stripes%d_%d.png", Shapes.Dir, Shapes.Version, period, width)
            if not isfile(path) then
                local m, band = n * K, width * math.sqrt(2)
                local rows = table.create(m)
                for py = 0, m - 1 do
                    local row = table.create(m)
                    for px = 0, m - 1 do
                        local cov = 0
                        for sy = 0, 3 do
                            for sx = 0, 3 do
                                if ((px + (sx + 0.5) / 4 + py + (sy + 0.5) / 4) / K) % n < band then
                                    cov += 1
                                end
                            end
                        end
                        row[px + 1] = "\255\255\255" .. string.char(math.floor(cov / 16 * 255 + 0.5))
                    end
                    rows[py + 1] = table.concat(row)
                end
                writefile(path, Shapes.Png(m, m, rows))
            end
            Shapes._img[key] = getcustomasset(path)
        end)
    end
    return Shapes._img[key] or nil, n
end

-- base64 -> bytes
function Shapes.B64(s)
    local map = Shapes._b64
    if not map then
        map = {}
        local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, 64 do
            map[string.byte(abc, i)] = i - 1
        end
        Shapes._b64 = map
    end
    local out, bits, n = {}, 0, 0
    for i = 1, #s do
        local v = map[string.byte(s, i)]
        if v then
            bits = bits * 64 + v
            n += 6
            if n >= 8 then
                n -= 8
                local p = 2 ^ n
                table.insert(out, string.char(math.floor(bits / p) % 256))
                bits %= p
            end
        end
    end
    return table.concat(out)
end

-- Small images shipped inside the library (white PNGs, tinted with ImageColor3): the Discord mark
-- at 48 px (icons) and 128 px (the Discord card watermark)
Shapes.Images = {
    discord = "iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAQAAAD9CzEMAAAEdklEQVR42u2Yy29VVRSHv33OhVIeRR5C8DFoJDycwAxNsFGbiDpVICExSnACRJgYY+KAxDAl/AsaY0wYOiCBRFGDFQw+BsSKGIIpLfFVaFIhtPecz8HZPT2399y2xDox7p3c3Lt/a6+1X+u31rpB/t2W8F83EEhnkUlICXMosJPihECG81pkguT1snUGUgLN+H0dvfzONRIkAAEQkEBOL2v5hd+ibAPJ2rTZ2lODiF32e8xzjqqfSByt9kT8TB31nMd82i4Rg2mrXOsOEnJgJ3t4js1xLCOljy9ZzQOkrATGmGSMUXbyBRlplLvCWU5xvtRSs4NE3O15i5Y5adPc3Nxhf3LUZkRyJxz1R4cj2nTSLGKfu7t1v9XDwSdL1VMTZrbcvAMyPWt71NZiIJjY7Q/mTtSqzeJqp4wUI+3tnrkXDOVdlgYa4lF10n/amurh6T0UlxwIrGSQBxfAt0XG2cpNAvmUuoSct1mPC0AdgZwe3pzSFYQEeZgrLCHM5fjz3APcYhOjgAmFgaMsJV8Q9RDIWM1hJIVgQFZxldWRCBai5QRusoXxgg9hD2sWbP1Td/oQe5G0cOtXOrKmLW5ft9bOM/cAeRAeY5BGzQHl8dHmHR7vbLgE7rKRkYRAP4vIatQnJNxkmGQGfVXxYW7W4oEm3bxY+MWHNR6cqV+7y5Uu93m/jSOt+AX7XW6PL/hdG1549MeCK7yhM3glUy+5rCTCbr9qUdFUB+wu8WVeMi/Zdoq/9IbL8KkahszM3SEuNhhcJG72bkUu0wq+WOyr2UNu0x34VlxR6/oHxVDyeiqeKeWa6sUYP6YjycU2PU31cMLW2tfxPYGkfIKBwFAkgeLzMqHychICl0u82h5PeKTG1aGnIPNKW9zya2kLLrK0Vs8WHGw7vVz91SUm8YiKQD4tl6lDdpdBJZja7VCtnmH8o+0NFad3UOwyNXWx+FLbKzpQ4l3igbYbKLSO0CHyZv7lrvISn/BWy1vLzRyzr8T7HOsUQoN2YJJAxvucJaOf11gSE68qfo/3+RR4llfpmoFXMrvOZBU6/poPPqcBMDKUHVLcufBZDWSzT6s1ldYbyGeJZBlhjjhd3HLaOToXO8haRAQ+YoK9dJe7mWkoJj1x3l1OsYyXZ9xERooJBxknpTnDL4d4g/W8zgATpDRISaKRoidxdIIBDrCOQ1yb4dtNUsY5hLjNAVUny5ecq6O+66PiRvd53NNe9XZMGnNve9XTHnefG8Ve3/FWxV3zGF0G3CZF0ph4xJFoJCt9VS9WGDN1rZtjX1upAhpeqszIovIRj5iIjYJsg7jBk45F0aa5kzbtExfZsFExNE3RDRsuEp8xc9LcZjQy5kk3xIS6JfnFXk94vTyk96ppuMFgEnuoVACp+EF5QNc9YW9FY6U+mCp+etzvGe/4p6tMalbevpPENd7yjmfcb09LIVZTQoVYxm1iBd8Q5lVlBmQ74/wcS8iWXKq9ygyxKGWe6iklE5L2wrdTnTyVUN1PQZ/fTyH+/58hZfsbMczSOrHfrOoAAAAASUVORK5CYII=",
    ["discord-lg"] = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAQAAABpN6lAAAAMnUlEQVR42u2de4xVxR3HPzPnLqAgUBcIDxdBBQtVo7CU+MCqqNQX/qEYV22stmpqG0PSGDU1tdbWxKRNrE1aU2t9xEdNaysSrUGjIka0Ilq1ID7wUVCUtwLC3nPOt3+cx72793UeF2TXO+efvXfPmZnfd37zm5nvfM9cI77eydICoAVAC4AWAC0AWgC0AGgB0AKgBUALgK9jKuyGPA0WA/gINSU/gwWET9PXbkbNNtxjdy4wDU5zgWgGAIHhPn74eSSTOIwjOJwrWYGJv8+SHHxmcgtv8Cqv8wHr465rmwNEPgAC1/TCT2OZxkxOYgrfCL95ilOwuQCw+DzDCeGnzazkaV5iOR/HAJEPhqwAlJveznSmcTIzGBr+V3iAaONEFmNjiNK3v8cc/oWLARxM+P3nvMiTLGM5n+eGQekvKyf8a7Dm6WGtV5RcFeXKjz9JS4RsRQ4mvqxs2afKktCSMCdJ8sMSorRWD2qeBod3O1VKanil8wCDgwvA/pzK6XyH8QD4+HHsL08+MJvFOCj8XzAu+HUGZRPfaXE5miVVBuug99vw+49YzOMsYlM4rqUKw8kBCCI8GGZwEecyBsJOUGl4lDwcnmdWlbyGYhGDGApsoRvw2Volh2c4AQ+npvv6YQeAT3iIe3kNQThSNBWAIJR1cB4XclRoXKkN6vew2bzN4XRwAGMZzWAGMpJ2LDCAwcAXuIDLJj7FZSuf8jFrWcubHMjzUBPekp/5GBxAvMYD3M8ncY2bBIDF52CupouhYYhzGlYrAsCwC499M4SnHYjBKYKZF07rNnEvt/F+MgiSAODgcSuXsw/gJmj1Wq1E3JqmKnzRvFHxSJ+tnAKwnT8zPwkEjQFw8DiThYCbuN17G8Yefi7whbksxGk0BDcCwGAYwgrGoJqhaG9MHoa1TGVHo/WITdD7b2ZcHzM/mEJ38Cv8RvWu7wEOHtN5Gb/OULe3JuFjmMmy+t3A1nV/gN9jMvbFrzYZwPLHcHKVCQCLx6UcXWcisrd3A49OLqtf/9pdwGDYj7cY1Yd5Ix/YyBQ2155+27rh7wZG4/dh2swiRnITfu1OUMsDLGIKr+L0wfBXGQo7ebVWKLQ1O4C4hQF9MvxVhsJbMShNF3DwOIUz+2z4623L8cytNSOo3gUsYhnT+gUA4GF5lc7q7KStMYua22/MD+yZVssHqnlA0P5HNZ5G9gcfsDXbv/+YX9cHKj3AIl7uZwAEPrCcGZU+YCuwErOY3udWf419QExnVqVdtsrUYX4d3rbvJh+YXzkb6NkFLGIyb1Do8xOg6vySy1Te7UmU2Yr531W04fU788Hg0cYVvW0u9wCLzzjeYnA/bP+Iod7IJLbExGsvNCzQxZB+2f6RD7TT1TMQ2h5DBZzfT1u/5AWX9dystT0GiiM5qt8NgL0HwyPpLLfR9lg4np9jK7vvDIaXlnt5FAQNYgCrmNCnGaAkAFg+5hC+jBgCW+YJs/u9+cFIN5ZZJcvLzb0o+aZyn/YBcW6pEwRdwCAGs5pRsZDha9MJbOwHxzGqHnuakohstqKveXlaPMYyJxJW2HgEOLsJSyAfF2GwoXDObUKVhYcX5wlu7nFKiHOi2WA0CjisYHKuECgUPr2J9QxiNANjmUyedXzw9C7Ws50RtPcqK2snWMMkdkYAWHymsSzXHDCo6Gv8jUW8zyYGMIYpdHEG++PXEEQkq+oOnuB+lvMZXzKcDk7iPI7OCawwzOTfOHgIFYTmSyoqaypKWqN5VWRqB+i2UOCWNvnyJN2nQ6uI207Vf3PX99rA8kBfh/5RpsZLm1xJz6tDyKgQ6/6snFBPeI62yU8JQWD+T0P9n1OWa0FWaKj+mbPGjwU6RGSEBmmNJC9TZp6kR7Vv6EmVksg2oe/KKxNQJjHflXShCM3tfQUlPZgZAl/SZxoiZAI1ZmcmJw3M9/WOBoR+VP0aIHR5qsq6kq4XaqujVrVCyzND4Ek6TsixOMBxZZLn9OkKuinUeb6bAn/i4caCpbLQ9x9uphCqUqvfY4DLcGvv+jVcFHUCNuDHTsg4AnhYFvB0LKCtV91rKWITVtbwo4avW3gUeIU7cqjRZ0ZSaUerM0aAwJFMHfcnFjKjvyeK3K6kl2QSCJ+tjCaoO3WAjWq+UiaYToxmbCYP8LH8j5cTLaEMhrsTlSLgnkQTHR/4gOWZXskwwETGBlPhgxiYaRXgA4vZRSGBY3uIpWzFaXCvKODzbMJpuYNhUTnFmQIAn4FMCQCYnGMVsDTFvRv5KFFlk94XALYyBzd0RADA1Byv3K1IWNWAhXu/4d2BW29LLMWG1bFgPn36VmDElByrACdVr9uQCK6tIUORDIDNie+urM/BgSZ7Qg4AtBte07SpDcnqvwcyyNLOqIzZ+MC4xM/6kGC0McBoTMKgbIAx8bQofRrBKMsYhuVYrx+cIuq2cWgiAMYxPNVglj2E78tYSweFjEygAY5K2A0McCjjG5ZkEMOYHL6WlyQdSdaNMh/LgUEE8DP3ouMZlmgv0QKdmAT3esBpiZrE4OFwWmYpr4AOm9iJq1dgOKckGgt84MpE8cICl7Bvgn5tEacyCS8HPTbe0kE+HeYN2IbtVcCnixmJaCyLx3jmJ9AoGeC6nATpQej5zFRItHS5ru7KPXjTtE3vhixPMjZok0ZUfee0dLUJ/SAHKxRYvQytzAWAL1euTqwDgVFB6A+pCZEFMe1BDU5oqjan4pmqAfAKWpeZDSpxQlvUKdRWpboBefXz1C3lSro9zMFUpdnGZF7ElxNja9FnOQEIKrFNp4fuXpATXoXwBet7MjG4RUmPa1TIJhTiPAOQv613c7l/BMA61IwUtMMdFRT2QJ2p1zNXtCjpQ10Qvx0eXeN1o3bmbP0IgI+N1DQRmqGb51jIKnZhGMExnMGkXFsYwZMf8QTP8QkeA5jI6ZzM4JCOyZ+6mwVArU0wP+cbR9Wf95r3HkszASi911/av7NN2dAuba5VP6dgrwGA1kFKLQBaALQAaAHQ53RzX9ckYLNlU6adlf6StucDQLi7+fS4xuW7uTxgQ4GNudRWwcE1WY9XySufK4TlZ5d3fmFZl/HYQ2ER1/MARQoYvD3mC5FysECR2/llxp2hYLK+Dt0rqTuThutNnSiEDtPtWhcvYb2c7EKjUiNmYZ1u12FC6Gy9k0kj0C3pXtSl7gyEhSvpmpibQ+26RE/GQLoq5l6t92YcSqfIdetJXaL2stJ/k4FzKErqVhdCx2iVJDdllX1JL+j4WAaF0FTdqKXaHt9RzOkRQYsX4xy2a6lu1NQyWhSdpWdTc1qeXEmrdIwIxCvDdWeMStq0UMeG1Ylo0Qm6QHfpvR7+UlRRrryGrurLlxffX0rv6S5doAmx6UFZ39GjGWSYgZV3ariQQyxwO0tvSfJS+UHUugt0SiyJMzEd1qkrdJdWaFcV/ItVrkofLGqV7teVmqGBMSEaeduxWhCC66au8Vs6K1IuRe8LWDyG8mt+knpQi9iZF7mHv7IlPARXsSTOMpFpHMQEDqaD0Q03Pr/gU9bwHu/wHq+zOh7nHUyoHBvBaVzM7JCAcVIOnOK33MTnOIH83qj8qAmYw618MzWPF4HwIbfyu1C01BuIAOh2RtDOKIYhRjMoPKbRZQ2GrWxgPZvZ0OOZkuHBZtjP+DGjUxsfWfQ6V7E4trbXmaKB3G2IrtHGOFCkca6dkm6okMwG+t5CDdFrrb2k6AlTscvwC0k7U+8yeJI26hrt03unoZqeD03QQ6FRXqre9bbaqh6OWn6Yqg35/cqrJIqu93yb3k68yVZuw0NhCO2laay1lYVO0qJUILiSumpIppt3FYS6Eo/6Ud0X6aQau0zUPzh3jpaWuVAj819psJ3ZnMsKLQv15I3Hemmp5tQ7dLeeuNWGILwQb4P6dbZIuzWrrma8WZcjdGJdHyiB80JovK1dr0aFGSGri7WkbK5ffWpx2253/3II7q4BQWmtsEQXy8ahnWwAlAeN43RfOMl1e/mCJ0/rNarOZnazO4HRcG3pFZ38eEq0TX9RZ6/a5wCg5Aloom7Q+3Gvj2AoSpq3R9y/vFFKodAvmw2u1tU6MB7UTeO80hQaGLif5ukRfRnDsEvS3XvM/XvL73fFpu/QI5qnIWlPGU/rfJGZh+hyPamdkqQ12n+PuX/5KzMjtSE0/TF9XxPjgdKkySl90aYM34P0Qz2lk/eo+5f7wFwt0vfiNaJN5vR5Tpcvp9NtGQVmvhJitFSqxZb9wsUe/IWJoGB9ZbywDXc2/L3jR1ZaW2MtAFoAtABoAdACoAVAC4AWAC0AWgC0AOgz6f+5hFzAChgadgAAAABJRU5ErkJggg==",
}

function Shapes.Image(name)
    Shapes.Ok()
    if not Shapes._ok or not Shapes.Images[name] then
        return nil
    end
    Shapes._img = Shapes._img or {}
    local key = "img_" .. name
    if Shapes._img[key] == nil then
        Shapes._img[key] = false
        pcall(function()
            local path = Shapes.Dir .. "/v" .. Shapes.Version .. "_" .. name .. ".png"
            if not isfile(path) then
                writefile(path, Shapes.B64(Shapes.Images[name]))
            end
            Shapes._img[key] = getcustomasset(path)
        end)
    end
    return Shapes._img[key] or nil
end

-- GetIcon("discord") / Icon("discord-lg", ...) use these; without file access they fall back to a Lucide icon
SlimeUI.ImageIcons = {
    discord = function()
        return Shapes.Image("discord")
    end,
    ["discord-lg"] = function()
        return Shapes.Image("discord-lg")
    end,
}

-- "tl br" -> { TL = true, BR = true }
function Shapes.Corners(spec)
    local t = {}
    for c in string.gmatch(string.upper(spec or "TL BR"), "%a%a") do
        t[c] = true
    end
    return t
end

---------------------------------------------------------------------
-- UI.Shape(obj, kind, o) = Shapes.Apply: put a shape under obj (Frame, TextButton, TextLabel or CanvasGroup)
--   kind "cut": o.C = corner size (7), o.Corners = "tl br"
--   kind "para" / "plate": o.S = slant (7 / 14);  kind "hex": o.P = point width (16)
--   o.H / o.W = size in CSS px when obj's size is not a fixed offset
--   o.Line = false to drop obj's UIStroke instead of drawing it as a shaped border
-- Returns { Fill, Line } (ImageLabels) or nil when shapes are off (obj then keeps its corners).
---------------------------------------------------------------------
function Shapes.Apply(obj, kind, o)
    o = o or {}
    if not Shapes.Ok() or not obj then
        return nil
    end
    local K = Shapes.Kof(kind)
    local p
    if kind == "cut" then
        p = Shapes.Corners(o.Corners)
        p.C = o.C or 7
    elseif kind == "hex" then
        p = { P = o.P or 16 }
    else
        p = { S = o.S or (kind == "plate" and 14 or 7) }
    end
    local size = obj.Size
    local W = o.W or (size.X.Scale == 0 and size.X.Offset > 0 and size.X.Offset) or nil
    local H = o.H or (size.Y.Scale == 0 and size.Y.Offset > 0 and size.Y.Offset) or nil
    if kind ~= "cut" and not H then
        H = 32
    end
    local fillId, fillRect = Shapes.Get(kind, p, W, H, "fill")
    if not fillId then
        return nil
    end
    for _, ch in ipairs(obj:GetChildren()) do
        if ch:IsA("UICorner") then
            ch:Destroy()
        end
    end
    local holder = obj:FindFirstChild("Shape")
    if holder then
        holder:Destroy()
    end
    holder = New("Folder", { Name = "Shape", Parent = obj })
    local function image(name, id, rect, z)
        return New("ImageLabel", {
            Name = name,
            BackgroundTransparency = 1,
            Image = id,
            ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
            SliceCenter = rect or Rect.new(0, 0, 0, 0),
            SliceScale = 1 / K,
            ZIndex = z,
            Parent = holder,
        })
    end
    local fill = image("Fill", fillId, fillRect, -1000)
    local shape = { Fill = fill, Folder = holder, Kind = kind }
    local images = { fill }
    local function sync(src, prop, dst, dprop)
        dst[dprop] = src[prop]
        src:GetPropertyChangedSignal(prop):Connect(function()
            dst[dprop] = src[prop]
        end)
    end
    local function hider(parent)
        local g = parent:FindFirstChild("ShapeHide")
        if not g then
            New("UIGradient", { Name = "ShapeHide", Transparency = NumberSequence.new(1), Parent = parent })
        end
    end
    -- gradients move from obj / its stroke to the image that now draws them
    local function adopt(from, to)
        local function take(ch)
            if ch:IsA("UIGradient") and ch.Name ~= "ShapeHide" then
                ch.Parent = to
            end
        end
        for _, ch in ipairs(from:GetChildren()) do
            take(ch)
        end
        from.ChildAdded:Connect(function(ch)
            task.defer(take, ch)
        end)
    end

    -- fill: colour and transparency follow obj's background
    sync(obj, "BackgroundColor3", fill, "ImageColor3")
    adopt(obj, fill)
    if obj:IsA("CanvasGroup") or obj:IsA("TextBox") then
        -- a gradient here would hide the whole group / the typed text: drop the background instead
        fill.ImageTransparency = o.Transparency or obj.BackgroundTransparency
        obj.BackgroundTransparency = 1
    else
        sync(obj, "BackgroundTransparency", fill, "ImageTransparency")
        -- obj's own text would be hidden with its background: draw it with a label on top
        if (obj:IsA("TextButton") or obj:IsA("TextLabel")) and obj.Text ~= "" then
            local label = New("TextLabel", { Name = "ShapeText", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = obj.ZIndex, Parent = obj })
            for _, prop in ipairs({ "Text", "TextColor3", "TextTransparency", "FontFace", "TextSize", "TextXAlignment", "TextYAlignment", "TextWrapped", "TextTruncate", "RichText", "TextScaled", "TextStrokeTransparency", "TextStrokeColor3", "LineHeight" }) do
                sync(obj, prop, label, prop)
            end
            shape.Text = label
        end
        hider(obj)
    end

    -- border: each UIStroke becomes a shaped line
    local strokes = {}
    for _, st in ipairs(obj:GetChildren()) do
        if st:IsA("UIStroke") then
            table.insert(strokes, st)
        end
    end
    for _, st in ipairs(strokes) do
        hider(st)
        if o.Line ~= false then
            local lineId, lineRect = Shapes.Get(kind, p, W, H, "line", math.max(1, math.floor(st.Thickness + 0.5)))
            if lineId then
                local line = image("Line", lineId, lineRect, -999)
                sync(st, "Color", line, "ImageColor3")
                sync(st, "Transparency", line, "ImageTransparency")
                sync(st, "Enabled", line, "Visible")
                adopt(st, line)
                table.insert(images, line)
                shape.Line = shape.Line or line
            end
        end
    end

    -- images cover obj's full box, outside its UIPadding
    local function fit()
        local pad = obj:FindFirstChildOfClass("UIPadding")
        local l, r, t, b = 0, 0, 0, 0
        if pad then
            l, r, t, b = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
        end
        for _, img in ipairs(images) do
            img.Position = UDim2.fromOffset(-l, -t)
            img.Size = UDim2.new(1, l + r, 1, t + b)
        end
    end
    fit()
    local pad = obj:FindFirstChildOfClass("UIPadding")
    if pad then
        pad.Changed:Connect(fit)
    end
    obj.ChildAdded:Connect(function(ch)
        if ch:IsA("UIPadding") then
            task.defer(fit)
            ch.Changed:Connect(fit)
        end
    end)
    return shape
end

-- A soft glow in the shape of obj, drawn behind it as a sibling (follows obj's position and size)
-- o = { Key = colour token ("A"), Radius = 14, Transparency = 0.55 } plus the shape options
function Shapes.Glow(obj, kind, o)
    o = o or {}
    if not Shapes.Ok() or not obj or not obj.Parent then
        return nil
    end
    local p
    if kind == "cut" then
        p = Shapes.Corners(o.Corners)
        p.C = o.C or 7
    elseif kind == "hex" then
        p = { P = o.P or 16 }
    else
        p = { S = o.S or 7 }
    end
    local r = o.Radius or 14
    local H = o.H or (obj.Size.Y.Scale == 0 and obj.Size.Y.Offset) or 32
    local id, rect = Shapes.Get(kind, p, nil, H, "glow", r)
    if not id then
        return nil
    end
    local glow = New("ImageLabel", {
        Name = obj.Name .. "Glow",
        BackgroundTransparency = 1,
        Image = id,
        ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
        SliceCenter = rect or Rect.new(0, 0, 0, 0),
        SliceScale = 1 / Shapes.Kof(kind),
        ImageTransparency = o.Transparency or 0.55,
        ZIndex = math.max(0, obj.ZIndex - 1),
        Parent = obj.Parent,
    })
    Bind(glow, { ImageColor3 = o.Key or "A" })
    -- the glow's box is obj's box grown by r on every side, around the same anchor
    local function place()
        local pos, sz, ap = obj.Position, obj.Size, obj.AnchorPoint
        glow.AnchorPoint = ap
        glow.Position = UDim2.new(pos.X.Scale, pos.X.Offset + (ap.X * 2 - 1) * r, pos.Y.Scale, pos.Y.Offset + (ap.Y * 2 - 1) * r)
        glow.Size = UDim2.new(sz.X.Scale, sz.X.Offset + 2 * r, sz.Y.Scale, sz.Y.Offset + 2 * r)
        glow.Visible = obj.Visible
        glow.Rotation = obj.Rotation
    end
    place()
    for _, prop in ipairs({ "Position", "Size", "AnchorPoint", "Visible", "Rotation" }) do
        obj:GetPropertyChangedSignal(prop):Connect(place)
    end
    obj.AncestryChanged:Connect(function()
        if not obj.Parent then
            glow:Destroy()
        elseif glow.Parent ~= obj.Parent then
            glow.Parent = obj.Parent
        end
    end)
    return glow
end

-- >>> Controls.lua
---------------------------------------------------------------------
-- Shared building blocks (internal): cards, corner brackets, diamonds, cell bars,
-- switches, press feedback, pop-in and the logo
---------------------------------------------------------------------
local UI = {}
-- Native corners keep the same silhouette on clients without custom assets.
function UI.Shape(obj)
    local radius = obj:FindFirstChildOfClass("UICorner")
    if not radius then
        Corner(7).Parent = obj
    elseif radius.CornerRadius.Scale == 0 and radius.CornerRadius.Offset < 6 then
        radius.CornerRadius = UDim.new(0, 6)
    end
    return obj
end
UI.ShapeGlow = Shapes.Glow
UI.DashImage = Shapes.Dash

-- Diagonal stripes over a frame, the mockup's repeating-linear-gradient(135deg, ...):
-- o = { Period = 12, Width = 2, Color = white, Alpha = 0.012, ZIndex }; nil when shapes are off
function UI.Stripes(parent, o)
    o = o or {}
    local id, n = Shapes.Stripes(o.Period or 12, o.Width or 2)
    if not id then
        return nil
    end
    return New("ImageLabel", {
        Name = "Stripes",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = id,
        ImageColor3 = o.Color or WHITE,
        ImageTransparency = 1 - (o.Alpha or 0.012),
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(n, n),
        ZIndex = o.ZIndex or 1,
        Parent = parent,
    })
end

-- Card: panel in the card colour with a faint hairline.
-- props.Shape: "ch" (default: cut top right and bottom left, brackets) or "cf" (cut top left and bottom right) or false
function UI.Card(parent, props)
    props = props or {}
    local S = Theme.Style
    local card = New(props.Class or "Frame", {
        Name = props.Name or "Card",
        Position = props.Position,
        Size = props.Size or UDim2.new(1, 0, 0, props.Height or 60),
        AutomaticSize = props.AutomaticSize,
        LayoutOrder = props.LayoutOrder or 0,
        ClipsDescendants = props.Clip == true,
        Parent = parent,
    }, { Corner(props.Radius or S.R.Card) })
    Bind(card, { BackgroundColor3 = props.Fill or "Card" })
    local st = Stroke(WHITE, props.LineTransparency or 0.08, 1, card)
    Bind(st, { Color = props.Line or "CardLine" })
    return card
end

-- Accent corner brackets: top left in A, bottom right in B
function UI.Brackets(frame, len, thick)
    len, thick = len or 12, thick or 2
    local parts = {}
    -- in a Folder, so a UIListLayout in the frame does not stack the pieces
    local holder = frame:FindFirstChild("Brackets") or New("Folder", { Name = "Brackets", Parent = frame })
    local function piece(ax, ay, w, h, key)
        local f = New("Frame", {
            Name = "Bracket",
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.fromScale(ax, ay),
            Size = UDim2.fromOffset(w, h),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = holder,
        })
        Bind(f, { BackgroundColor3 = key })
        table.insert(parts, f)
    end
    piece(0, 0, len, thick, "A")
    piece(0, 0, thick, len, "A")
    piece(1, 1, len, thick, "B")
    piece(1, 1, thick, len, "B")
    -- a UIPadding moves children inward: push the pieces back out to the frame's corners
    local function place()
        local pad = frame:FindFirstChildOfClass("UIPadding")
        local l, r, t, b = 0, 0, 0, 0
        if pad then
            l, r, t, b = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
        end
        for _, f in ipairs(parts) do
            local ax, ay = f.AnchorPoint.X, f.AnchorPoint.Y
            f.Position = UDim2.new(ax, ax == 0 and -l or r, ay, ay == 0 and -t or b)
        end
    end
    place()
    local pad = frame:FindFirstChildOfClass("UIPadding")
    if pad then
        pad.Changed:Connect(place)
    end
    frame.ChildAdded:Connect(function(ch)
        if ch:IsA("UIPadding") then
            task.defer(place)
            ch.Changed:Connect(place)
        end
    end)
    return parts
end

-- A small rotated square (section and tile markers)
function UI.Diamond(parent, size, key, props)
    props = props or {}
    local d = New("Frame", {
        Name = "Diamond",
        AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
        Position = props.Position or UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(size, size),
        Rotation = 45,
        BorderSizePixel = 0,
        ZIndex = props.ZIndex,
        LayoutOrder = props.LayoutOrder,
        Parent = parent,
    })
    if type(key) == "string" or type(key) == "function" then
        Bind(d, { BackgroundColor3 = key })
    else
        d.BackgroundColor3 = key or WHITE
    end
    return d
end

-- Title underline: a gradient bar and two fading stubs
function UI.Underline(parent, pos, z)
    local row = New("Frame", {
        Name = "Underline",
        Position = pos,
        Size = UDim2.fromOffset(86, 4),
        BackgroundTransparency = 1,
        ZIndex = z,
        Parent = parent,
    })
    local a = New("Frame", { Size = UDim2.fromOffset(56, 4), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = z, Parent = row })
    AccentGradient(a, 0)
    local b = New("Frame", { Position = UDim2.fromOffset(60, 0), Size = UDim2.fromOffset(14, 4), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = z, Parent = row })
    local c = New("Frame", { Position = UDim2.fromOffset(78, 0), Size = UDim2.fromOffset(8, 4), BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = z, Parent = row })
    Bind(b, { BackgroundColor3 = "B" })
    Bind(c, { BackgroundColor3 = "B" })
    for _, bar in ipairs({ a, b, c }) do
        UI.Shape(bar, "para")
    end
    return row
end

-- A row of n slanted cells (meters, sliders, loaders). Returns the holder and the cells.
-- props.Slant = slant of each cell (7), props.Shape = false for plain squares
function UI.Cells(parent, n, w, h, gap, props)
    props = props or {}
    local holder = New("Frame", {
        Name = props.Name or "Cells",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = w and UDim2.fromOffset(n * w + (n - 1) * gap, h) or props.Size,
        BackgroundTransparency = 1,
        ZIndex = props.ZIndex,
        LayoutOrder = props.LayoutOrder,
        Parent = parent,
    })
    local size = holder.Size
    local cw = w or (size.X.Scale == 0 and size.X.Offset > 0 and (size.X.Offset + gap) / n - gap) or nil
    local chh = h or (size.Y.Scale == 0 and size.Y.Offset > 0 and size.Y.Offset) or nil
    local img, rect
    if props.Shape == true and Shapes.Ok() then
        img, rect = Shapes.Get("para", { S = props.Slant or 7 }, cw and math.floor(cw + 0.5), chh or 10, "fill")
    end
    local off = props.Off or Theme.T.Track
    local cells = {}
    for i = 1, n do
        local pos = w and UDim2.fromOffset((i - 1) * (w + gap), 0) or UDim2.new((i - 1) / n, 0, 0, 0)
        local sz = w and UDim2.fromOffset(w, h) or UDim2.new(1 / n, -gap, 1, 0)
        if img then
            cells[i] = New("ImageLabel", {
                Name = "Cell",
                Position = pos,
                Size = sz,
                BackgroundTransparency = 1,
                Image = img,
                ScaleType = rect and Enum.ScaleType.Slice or Enum.ScaleType.Stretch,
                SliceCenter = rect or Rect.new(0, 0, 0, 0),
                SliceScale = 1 / Shapes.Kof("para"),
                ImageColor3 = off,
                ZIndex = props.ZIndex,
                Parent = holder,
            })
        else
            cells[i] = New("Frame", {
                Name = "Cell",
                Position = pos,
                Size = sz,
                BackgroundColor3 = off,
                BorderSizePixel = 0,
                ZIndex = props.ZIndex,
                Parent = holder,
            })
        end
    end
    return holder, cells
end

-- Fill cells for a 0..1 value: lit cells in `on`, the last lit cell in `edge`
function UI.PaintCells(cells, frac, on, off, edge)
    local n = #cells
    frac = math.clamp(frac, 0, 1)
    local lit = frac > 0 and math.max(1, math.ceil(frac * n - 1e-6)) or 0
    for i, c in ipairs(cells) do
        local prop = c:IsA("ImageLabel") and "ImageColor3" or "BackgroundColor3"
        if i < lit then
            c[prop] = on
        elseif i == lit then
            c[prop] = edge or on
        else
            c[prop] = off
        end
    end
end

-- Colour of a cell from UI.Cells
function UI.CellColor(cell)
    return cell:IsA("ImageLabel") and cell.ImageColor3 or cell.BackgroundColor3
end

-- ON / OFF switch. o = { W, H, KW, KH, Labels = true, Parent, Position, AnchorPoint, ZIndex }
function UI.Switch(o)
    local W, H = o.W or 36, o.H or 20
    local KW, KH = H - 6, H - 6
    local z = o.ZIndex or 2
    local track = New("TextButton", {
        Name = "Switch",
        AnchorPoint = o.AnchorPoint or Vector2.new(1, 0.5),
        Position = o.Position,
        Size = UDim2.fromOffset(W, H),
        AutoButtonColor = false,
        Text = "",
        ZIndex = z,
        Parent = o.Parent,
    }, { Corner(2) })
    local knob = New("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 4, 0.5, 0),
        Size = UDim2.fromOffset(KW, KH),
        BorderSizePixel = 0,
        ZIndex = z + 2,
        Parent = track,
    }, { Corner(2) })
    track.UICorner.CornerRadius = UDim.new(1, 0)
    knob.UICorner.CornerRadius = UDim.new(1, 0)
    local sw = { Frame = track, Knob = knob, State = false }
    local onX, offX = W - KW - 3, 3
    function sw.Paint(state, animated)
        sw.State = state
        local T = Theme.T
        local bg = state and T.A or T.Off
        local kc = state and T.Ink or T.KnobOff
        local kp = UDim2.new(0, state and onX or offX, 0.5, 0)
        if animated then
            Tween(track, 0.25, { BackgroundColor3 = bg })
            Tween(knob, 0.25, { BackgroundColor3 = kc })
            Tween(knob, 0.16, { Position = kp })
        else
            track.BackgroundColor3, knob.BackgroundColor3, knob.Position = bg, kc, kp
        end
    end
    Hook(function()
        sw.Paint(sw.State, false)
    end)
    return sw
end

-- Press feedback: shrink on press, spring back on release
-- Short key name for chips: RightShift -> RSHIFT, LeftControl -> LCTRL
function UI.KeyShort(key)
    if typeof(key) ~= "EnumItem" then
        return ""
    end
    local n = string.gsub(key.Name, "^Right", "R")
    n = string.gsub(n, "^Left", "L")
    n = string.gsub(n, "Control", "CTRL")
    return string.upper(n)
end

function UI.Press(button, amount)
    local sc = button:FindFirstChild("PressScale") or New("UIScale", { Name = "PressScale", Parent = button })
    button.MouseButton1Down:Connect(function()
        Tween(sc, 0.1, { Scale = amount or 0.95 })
    end)
    button.MouseButton1Up:Connect(function()
        Tween(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    button.MouseLeave:Connect(function()
        Tween(sc, 0.25, { Scale = 1 })
    end)
    return sc
end

-- Hover tint for an element that has a background
function UI.Hover(button, target, base, over)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundTransparency = over })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundTransparency = base })
    end)
end

-- Hover colour swap between two theme tokens
function UI.HoverColor(button, target, baseKey, overKey)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundColor3 = Theme.T[overKey] })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundColor3 = Theme.T[baseKey] })
    end)
end

-- Children of a container slide in one after another (intro, tab switch)
function UI.Pop(container)
    local kids = {}
    for _, ch in ipairs(container:GetChildren()) do
        if ch:IsA("GuiObject") and ch.Visible then
            table.insert(kids, ch)
        end
    end
    table.sort(kids, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)
    for i, ch in ipairs(kids) do
        if i > 12 then
            break
        end
        local sc = ch:FindFirstChild("PopScale") or New("UIScale", { Name = "PopScale", Parent = ch })
        sc.Scale = 0.97
        task.delay((i - 1) * 0.05, function()
            Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Quint)
        end)
    end
end

---------------------------------------------------------------------
-- The hub logo: opts.Logo (rbxassetid / number / workspace file), else the Slime Hub logo
-- (downloaded once to SlimeUI/assets/logo.png); opts.Logo = false or no file access gives the accent diamond
---------------------------------------------------------------------
local function IsImageData(data)
    return type(data) == "string" and #data > 8
        and (string.sub(data, 1, 8) == "\137PNG\r\n\26\n" or string.sub(data, 1, 3) == "\255\216\255")
end

function UI.LogoImage(opts)
    opts = opts or {}
    local src = opts.Logo
    if src == false then
        return nil
    end
    if type(src) == "number" then
        return "rbxassetid://" .. src
    end
    if typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return (type(src) == "string" and string.find(src, "rbxasset", 1, true)) and src or nil
    end
    if src == nil or src == "" then
        src = Shapes.Dir .. "/logo.png"
        local url = opts.LogoUrl or (SlimeUI.AssetsUrl and SlimeUI.AssetsUrl .. "logo.png")
        local cached = false
        pcall(function()
            cached = isfile(src) and IsImageData(readfile(src))
        end)
        if not cached and url and not Shapes._logoTried and typeof(writefile) == "function" then
            Shapes._logoTried = true
            task.spawn(function()
                pcall(function()
                    EnsureFolder(Shapes.Dir)
                    local data = game:HttpGet(url)
                    if IsImageData(data) then
                        writefile(src, data)
                    end
                end)
            end)
            return nil
        end
    end
    if type(src) ~= "string" then
        return nil
    end
    if string.find(src, "rbxasset", 1, true) then
        return src
    end
    local ok, data = pcall(function()
        return isfile(src) and readfile(src) or nil
    end)
    if not (ok and IsImageData(data)) then
        return nil
    end
    local ok2, asset = pcall(getcustomasset, src)
    return ok2 and asset or nil
end

-- props: Size, Position, AnchorPoint, ZIndex, Hole (colour key of the centre). W can be a window or { Opts = keySystemOptions }
function UI.Logo(parent, W, size, props)
    props = props or {}
    if W._logoImage == nil then
        W._logoImage = UI.LogoImage(W.Opts) or false
    end
    local img = W._logoImage
    if img then
        return New("ImageLabel", {
            Name = "Logo",
            AnchorPoint = props.AnchorPoint,
            Position = props.Position,
            Size = size,
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = props.ZIndex or 1,
            Parent = parent,
        })
    end
    local z = props.ZIndex or 1
    local box = New("Frame", {
        Name = "Logo",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = size,
        BackgroundTransparency = 1,
        ZIndex = z,
        Parent = parent,
    })
    local d = New("Frame", {
        Name = "Mark",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.72, 0.72),
        Rotation = 45,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = z,
        Parent = box,
    })
    -- CSS 135deg on the turned square: the accent runs from the top point to the bottom point
    AccentGradient(d, 45)
    local hole = New("Frame", {
        Name = "Hole",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.38, 0.38),
        BorderSizePixel = 0,
        ZIndex = z + 1,
        Parent = d,
    })
    Bind(hole, { BackgroundColor3 = props.Hole or "Window" })
    return box
end

-- A check mark drawn from two round-ended bars: stays sharp at any size, unlike the icon image.
-- Returns the 16x16 box (scaled to props.Size) and setColor(color).
function UI.CheckMark(parent, props)
    props = props or {}
    local box = New("Frame", {
        Name = "CheckMark",
        AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
        Position = props.Position or UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        ZIndex = props.ZIndex,
        Visible = props.Visible ~= false,
        Parent = parent,
    })
    New("UIScale", { Scale = (props.Size or 16) / 16, Parent = box })
    local w = props.Thickness or 2.4
    local bars = {}
    local function bar(x1, y1, x2, y2)
        local dx, dy = x2 - x1, y2 - y1
        table.insert(bars, New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
            Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + w, w),
            Rotation = math.deg(math.atan2(dy, dx)),
            BackgroundColor3 = props.Color or WHITE,
            BorderSizePixel = 0,
            ZIndex = props.ZIndex,
            Parent = box,
        }, { Corner("full") }))
    end
    bar(3, 8.5, 6.5, 12)
    bar(6.5, 12, 13, 4.5)
    local function setColor(c)
        for _, b in ipairs(bars) do
            b.BackgroundColor3 = c
        end
    end
    return box, setColor
end

-- >>> Window.lua
---------------------------------------------------------------------
-- Window: shell, header bar, sidebar, page header, pages, dragging, scaling, show / hide
---------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function SlimeUI:CreateWindow(opts)
    opts = opts or {}
    -- several copies of a hub can load at once (stacked queue_on_teleport): only the newest one gets a window
    local load = {}
    env.__SlimeUILoad = load
    local function replaced()
        return env.__SlimeUILoad ~= load
    end
    if env.__SlimeUIWindow then
        pcall(function()
            env.__SlimeUIWindow:Destroy()
        end)
    end
    if opts.Folder then
        SlimeUI.Folder = opts.Folder
    end

    Fonts.Load(opts)
    if opts.KeySystem then
        local ks = opts.KeySystem == true and {} or opts.KeySystem
        ks.Title = ks.Title or opts.Title
        ks.Game = ks.Game or opts.Subtitle
        ks.Palette = ks.Palette or opts.Palette
        if ks.Logo == nil then
            ks.Logo = opts.Logo
        end
        ks.LogoUrl = ks.LogoUrl or opts.LogoUrl
        if not self:KeySystem(ks, replaced) then
            return Null
        end
    end

    -- a custom logo may be read here; nothing may yield between this check and the end of CreateWindow
    local logoImage = UI.LogoImage(opts) or false
    if replaced() then
        return Null
    end

    local look = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(look.Palette or opts.Palette)
    table.clear(SlimeUI.Flags)
    table.clear(SlimeUI.Options)

    local key = opts.ToggleKey or Enum.KeyCode.RightShift
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local W = setmetatable({
        Title = opts.Title or "Slime Hub",
        Subtitle = opts.Subtitle or ("by " .. SlimeUI.Author),
        Style = "HUD",
        S = Styles.HUD,
        Opts = opts,
        Tabs = {},
        Flags = SlimeUI.Flags,
        Options = SlimeUI.Options,
        ToggleKey = key,
        Visible = false,
        UserScale = 1,
        -- the size the 100 % auto fit is worked out from; corner resizing and Zoom change
        -- Opts.Size / the base but not this, so they still make the window bigger on screen
        AutoRef = opts.Size or Styles.HUD.Size,
        BlurEnabled = opts.Blur == true,
        Palette = Theme.Palette,
        -- feature on/off notes in the island: off unless CreateWindow({ IslandNotify = true }) or the player turns them on
        IslandNotify = (look.IslandNotes == nil and opts.IslandNotify == true) or look.IslandNotes == true,
        KeyInfo = opts.KeyInfo or SlimeUI.KeyInfo or (type(rawget(env, "SlimeKey")) == "table" and env.SlimeKey) or nil,
        _conns = {},
        _toggles = {},
        _cmds = {},
        _columns = {},
        _activity = 0,
        _logoImage = logoImage,
    }, Window)
    env.__SlimeUIWindow = W
    W:_build()
    if opts.SettingsTab ~= false then
        W:_buildSettings()
    end
    if opts.Landing ~= false and (opts.Landing or W.Title == "Slime Hub") then
        W:_buildWelcome()
    end
    W:_start()
    return W
end

function Window:_on(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._conns, c)
    return c
end

-- Base size, scale and whether the sidebar is an icon rail (small screens)
function Window:_metrics()
    local vp = ViewportSize()
    local compact = self.Opts.Compact
    if compact == nil then
        compact = vp.X < 900 or vp.Y < 520 or IsTouch()
    end
    local base = self.Opts.Size or self.S.Size
    if compact then
        base = Vector2.new(math.clamp(vp.X - 24, 420, 700), math.clamp(vp.Y - 24, 390, 660))
    end
    if self.Zoomed then
        base = base * 1.12
    end
    local fit = math.min((vp.X - 24) / base.X, (vp.Y - 24) / base.Y)
    -- 100 % keeps the window at most about two thirds of the screen high, so it never
    -- swallows the game (960x600 on a 792 px tall screen comes out about 840x525)
    local ref = self.AutoRef or base
    local auto = compact and 1 or math.min(1, vp.Y * 0.66 / ref.Y, vp.X * 0.62 / ref.X)
    local scale = math.min(math.clamp(self.UserScale * auto, 0.45, 1.5), math.max(0.1, fit))
    return base, scale, compact
end

-- A light that runs along a 1 px line forever
function UI.Sweep(parent, z, frac, dur)
    frac = frac or 0.25
    local clip = New("Frame", {
        Name = "Sweep",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = z,
        Parent = parent,
    })
    local dot = New("Frame", {
        Position = UDim2.fromScale(-frac, 0),
        Size = UDim2.fromScale(frac, 1),
        BorderSizePixel = 0,
        ZIndex = z,
        Parent = clip,
    }, { New("UIGradient", { Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.5, 0), NSK(1, 1) }) }) })
    Bind(dot, { BackgroundColor3 = "A" })
    Scroll(dot, dur or 3.2, { Position = UDim2.fromScale(1, 0) })
    return clip
end

---------------------------------------------------------------------
-- Build
---------------------------------------------------------------------
function Window:_build()
    local S = self.S
    local base, scale, compact = self:_metrics()
    self.Compact = compact
    self.Base = base

    local Gui = NewScreenGui("SlimeUI2", 9999)
    self.Gui = Gui
    local Holder = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(base.X, base.Y),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Gui,
    })
    self.Holder = Holder
    self.Scale = New("UIScale", { Scale = scale, Parent = Holder })

    local Main = New("CanvasGroup", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        GroupTransparency = 1,
        ZIndex = 2,
        Parent = Holder,
    }, { Corner(S.R.Window) })
    Bind(Main, { BackgroundColor3 = "Window" })
    self.Main = Main
    self.Edge = Bind(Stroke(WHITE, 0, 1, Main), { Color = "Border" })

    -- the bright line the window turns into while hiding / showing
    self.Flash = New("Frame", {
        Name = "Flash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Holder,
    }, { Corner(2) })
    local fg = New("UIGradient", { Parent = self.Flash })
    Hook(function(T)
        fg.Color = ColorSequence.new({ CSK(0, T.B), CSK(0.5, T.A), CSK(1, T.B) })
    end)

    self:_buildHeader()
    self:_buildSidebar()
    self:_buildContent()

    -- Move bar under the window (drag it to move)
    local bar = New("Frame", {
        Name = "MoveBar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 12),
        Size = UDim2.fromOffset(120, 4),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Holder,
    }, { Corner(2) })
    Bind(bar, { BackgroundColor3 = "Track" })
    local barHit = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 40, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        Parent = bar,
    })
    self.MoveBar = bar
    self:_on(barHit.MouseEnter, function()
        Tween(bar, 0.25, { Size = UDim2.fromOffset(150, 4), BackgroundColor3 = Theme.T.A })
    end)
    self:_on(barHit.MouseLeave, function()
        Tween(bar, 0.3, { Size = UDim2.fromOffset(120, 4), BackgroundColor3 = Theme.T.Track })
    end)
    self:_on(barHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- Resize corner: a bracket that lights up on hover
    local grip = New("TextButton", {
        Name = "Resize",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 6, 1, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
        Visible = self.Opts.Resizable ~= false,
        Parent = Holder,
    })
    local gl = {
        New("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(14, 2), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5, Parent = grip }),
        New("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(2, 14), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5, Parent = grip }),
    }
    for _, f in ipairs(gl) do
        Bind(f, { BackgroundColor3 = "B" })
    end
    local function gripLight(t)
        for _, f in ipairs(gl) do
            Tween(f, 0.2, { BackgroundTransparency = t })
        end
    end
    self:_on(grip.MouseEnter, function()
        gripLight(0.1)
    end)
    self:_on(grip.MouseLeave, function()
        if not self._resizing then
            gripLight(1)
        end
    end)
    self:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        self._resizing = { start = input.Position, base = self.Base }
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                self._resizing = nil
                gripLight(1)
            end
        end)
    end)
    self.Grip = grip

    -- dragging and resizing follow the pointer
    self:_on(UserInputService.InputChanged, function(input)
        if not IsMove(input) then
            return
        end
        if self._drag then
            local d = input.Position - self._drag.start
            local p = self._drag.pos
            Tween(Holder, 0.1, { Position = UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y) })
        elseif self._resizing then
            local d = (input.Position - self._resizing.start) / self.Scale.Scale
            local b = self._resizing.base
            local minS = self.Compact and Vector2.new(560, 360) or Vector2.new(760, 480)
            self.Opts.Size = Vector2.new(math.max(minS.X, b.X + d.X * 2), math.max(minS.Y, b.Y + d.Y * 2))
            self:_applyLayout(false)
        end
    end)

    -- Toggle key
    self:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or self._binding then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:Toggle()
        end
    end)

    if workspace.CurrentCamera then
        self:_on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
            self:_applyLayout(false)
        end)
    end
    self:_applyLayout(false)
end

function Window:_dragStart(input)
    if not IsClick(input) then
        return
    end
    self._drag = { start = input.Position, pos = self.Holder.Position }
    self:_closeMenu()
    local c
    c = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            c:Disconnect()
            self._drag = nil
            self:_clampPosition()
        end
    end)
end

-- Keep the window on screen
function Window:_clampPosition()
    local vp = self.Gui.AbsoluteSize
    local s = self.Scale.Scale
    local w, h = self.Base.X * s, self.Base.Y * s
    local p = self.Holder.Position
    local x = math.clamp(p.X.Offset, -vp.X / 2 + 60 - w / 2, vp.X / 2 - 60 + w / 2)
    local y = math.clamp(p.Y.Offset, -vp.Y / 2 + h / 2, math.max(-vp.Y / 2 + h / 2, vp.Y / 2 + h / 2 - 60))
    if x ~= p.X.Offset or y ~= p.Y.Offset then
        Tween(self.Holder, 0.3, { Position = UDim2.new(0.5, x, 0.5, y) })
    end
end

---------------------------------------------------------------------
-- Header bar: logo, title, game name, search, hide
---------------------------------------------------------------------
function Window:_buildHeader()
    local S, Main = self.S, self.Main
    local head = New("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, S.HeadH),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Main,
    })
    local hg = New("UIGradient", { Rotation = 90, Parent = head })
    Hook(function(T)
        hg.Color = ColorSequence.new(T.Head, T.HeadB)
    end)
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = head,
    }), { BackgroundColor3 = "SideLine" })
    self.Head = head
    local dragHit = New("TextButton", { Name = "Drag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = head })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    self.Logo = UI.Logo(head, self, UDim2.fromOffset(28, 28), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 24, 0.5, 0), ZIndex = 4 })
    self.TitleLabel = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(72, 13),
        Size = UDim2.new(1, -360, 0, 22),
        Text = self.Title,
        TextSize = 21,
        FontFace = S.TitleItalic,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = head,
    }), { TextColor3 = "Text" })
    self.SubLabel = Bind(Text({
        Name = "Subtitle",
        Position = UDim2.fromOffset(72, 36),
        Size = UDim2.new(1, -360, 0, 15),
        Text = self.Subtitle,
        TextSize = 12,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = head,
    }), { TextColor3 = "Sub" })

    -- Hide button
    local hide = New("TextButton", {
        Name = "Hide",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(34, 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
        Parent = head,
    }, { Corner(S.R.Button) })
    Bind(hide, { BackgroundColor3 = "Button" })
    Bind(Icon("minus", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 5,
        Parent = hide,
    }), { ImageColor3 = "Label" })
    UI.HoverColor(hide, hide, "Button", "Hover")
    UI.Press(hide)
    UI.Shape(hide, "cut")
    self:_on(hide.MouseButton1Click, function()
        self:_hideToIsland()
    end)
    self.HideButton = hide

    -- Search: opens the command palette (also Ctrl+K)
    local search = New("TextButton", {
        Name = "Search",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -62, 0.5, 0),
        Size = UDim2.fromOffset(200, 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 4,
        Parent = head,
    }, { Corner(S.R.Search) })
    Bind(search, { BackgroundColor3 = "Button" })
    Bind(Icon("search", {
        Name = "Glass",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        ZIndex = 5,
        Parent = search,
    }), { ImageColor3 = "Sub" })
    local searchText = Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.new(1, -96, 1, 0),
        Text = "Search features",
        TextSize = 13,
        FontFace = F(W_SEMI),
        ZIndex = 5,
        Parent = search,
    }), { TextColor3 = "Sub" })
    local chip = New("Frame", {
        Name = "Shortcut",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(46, 18),
        ZIndex = 5,
        Parent = search,
    }, { Corner(2) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "CTRL K",
        TextSize = 10,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 6,
        Parent = chip,
    }), { TextColor3 = "Label" })
    UI.Shape(search, "cut")
    UI.HoverColor(search, search, "Button", "Hover")
    UI.Press(search, 0.97)
    self:_on(search.MouseButton1Click, function()
        self:OpenSearch()
    end)
    self.Search, self.SearchText, self.SearchChip = search, searchText, chip
end

---------------------------------------------------------------------
-- Sidebar: tab rows and the key card
---------------------------------------------------------------------
function Window:_buildSidebar()
    local S, Main = self.S, self.Main
    local side = New("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, S.HeadH),
        Size = UDim2.new(0, S.SideW, 1, -S.HeadH),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = Main,
    })
    Bind(side, { BackgroundColor3 = "Sidebar" })
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = side,
    }), { BackgroundColor3 = "SideLine" })
    self.Side = side

    local list = New("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(0, 18),
        Size = UDim2.new(1, 0, 1, -18 - 104),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        ZIndex = 3,
        Parent = side,
    })
    self.TabList = list
    -- Selection follows the actual tab button, including in compact mode.
    local ind = New("Frame", {
        Name = "Indicator",
        Size = UDim2.fromOffset(S.SideW - 20, S.TabH),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 3,
        Parent = list,
    }, { Corner(S.R.Tab) })
    Bind(ind, { BackgroundColor3 = "PlateHover" })
    self.Indicator = ind

    self.KeyCard = UI.KeyCard(side, self)
end

---------------------------------------------------------------------
-- Content: page title, description and scrollable pages
---------------------------------------------------------------------
function Window:_buildContent()
    local S, Main = self.S, self.Main
    local content = New("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(S.SideW, S.HeadH),
        Size = UDim2.new(1, -S.SideW, 1, -S.HeadH),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = Main,
    })
    self.Content = content
    local ph = New("Frame", {
        Name = "PageHead",
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundTransparency = 1,
        ZIndex = 2,
        Parent = content,
    })
    self.PageHead = ph
    self.HeadTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(22, 14),
        Size = UDim2.new(1, -90, 0, 32),
        Text = "",
        TextSize = 30,
        FontFace = S.TitleItalic,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 2,
        Parent = ph,
    }), { TextColor3 = "Text" })
    self.PageDescription = Bind(Text({
        Name = "Description", Position = UDim2.fromOffset(22, 39),
        Size = UDim2.new(1, -44, 0, 18), Text = "", TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = ph,
    }), { TextColor3 = "Sub" })

    self.Pages = New("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(0, 70),
        Size = UDim2.new(1, 0, 1, -70),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = content,
    })
end

---------------------------------------------------------------------
-- Layout: sizes everything for the current screen; re-runs when the screen size changes
---------------------------------------------------------------------
function Window:_applyLayout(animated)
    local S = self.S
    local base, scale, compact = self:_metrics()
    local changed = compact ~= self.Compact
    self.Compact, self.Base = compact, base
    local sideW = compact and 60 or S.SideW
    local headH = compact and 52 or S.HeadH

    if self.Visible and not self._animating then
        if animated then
            Tween(self.Holder, 0.4, { Size = UDim2.fromOffset(base.X, base.Y) })
            Tween(self.Scale, 0.4, { Scale = scale })
        else
            self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
            self.Scale.Scale = scale
        end
    elseif not self._animating then
        self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
        self.Scale.Scale = scale
    end

    -- header
    self.Head.Size = UDim2.new(1, 0, 0, headH)
    self.Logo.Position = UDim2.new(0, compact and 13 or 20, 0.5, 0)
    local tx = compact and 56 or 62
    local titleW = math.min(170, TextWidth(self.Title, 18, "title") + 8)
    self.TitleLabel.TextSize = Fonts.Px(18, self.TitleLabel.FontFace)
    self.TitleLabel.Position = UDim2.fromOffset(tx, 0)
    self.TitleLabel.Size = UDim2.new(0, titleW, 1, 0)
    self.SubLabel.Visible = not compact
    self.SubLabel.Position = UDim2.fromOffset(tx + titleW + 8, 0)
    self.SubLabel.Size = UDim2.new(1, -tx - titleW - 300, 1, 0)
    self.Search.Size = compact and UDim2.fromOffset(34, 34) or UDim2.fromOffset(200, 34)
    self.Search.Position = UDim2.new(1, compact and -60 or -62, 0.5, 0)
    self.SearchText.Visible = not compact
    self.SearchChip.Visible = not compact
    self.HideButton.Position = UDim2.new(1, compact and -14 or -18, 0.5, 0)

    -- sidebar: tab rows or an icon rail
    self.Side.Position = UDim2.fromOffset(0, headH)
    self.Side.Size = UDim2.new(0, sideW, 1, -headH)
    local keyH = (self.KeyCard and not compact) and 84 or 14
    self.TabList.Position = UDim2.fromOffset(0, compact and 10 or 14)
    self.TabList.Size = UDim2.new(1, 0, 1, -(compact and 10 or 14) - keyH)
    if self.KeyCard then
        self.KeyCard.Visible = not compact
    end

    -- content
    self.Content.Position = UDim2.fromOffset(sideW, headH)
    self.Content.Size = UDim2.new(1, -sideW, 1, -headH)
    self:_layoutPage()
    if self._layoutWelcome then self._layoutWelcome() end

    for _, c in ipairs(self._columns) do
        c.Apply(compact)
    end
    if changed or self._tabsDirty then
        self._tabsDirty = false
        for _, t in ipairs(self.Tabs) do
            t:_layoutButton()
        end
    end
    self:_relayoutTabs()
    if self.Island then
        self.Island:Refresh()
    end
end

---------------------------------------------------------------------
-- Tabs list
---------------------------------------------------------------------
function Window:_relayoutTabs()
    local S = self.S
    local sorted = table.clone(self.Tabs)
    table.sort(sorted, function(a, b)
        return a.Order < b.Order
    end)
    local h = self.Compact and 44 or S.TabH
    local gap = self.Compact and 6 or S.TabGap
    local y = 0
    for i, t in ipairs(sorted) do
        t.Number = i
        t.TabButton.Position = UDim2.fromOffset(self.Compact and 8 or 10, y)
        t._y = y
        y += h + gap
    end
    self.TabList.CanvasSize = UDim2.fromOffset(0, y)
    self:_moveIndicator(false)
end

function Window:_moveIndicator(animated)
    local ind, cur = self.Indicator, self.Current
    if not cur then
        ind.Visible = false
        return
    end
    local size = cur.TabButton.Size
    local target = UDim2.fromOffset(self.Compact and 8 or 10, cur._y or 0)
    ind.Visible = true
    if animated then
        Tween(ind, 0.25, { Position = target, Size = size }, Enum.EasingStyle.Quint)
    else
        ind.Position = target
        ind.Size = size
    end
end

function Window:_layoutPage()
    local tab = self.Current
    local welcome = tab and tab == self.Welcome
    local h = welcome and 16 or (tab and tab.Description and 66 or 54)
    self.PageHead.Visible = not welcome
    self.PageHead.Size = UDim2.new(1, 0, 0, h)
    self.HeadTitle.TextSize = Fonts.Px(24, self.HeadTitle.FontFace)
    self.HeadTitle.Position = UDim2.fromOffset(22, 10)
    self.Pages.Position = UDim2.fromOffset(0, h)
    self.Pages.Size = UDim2.new(1, 0, 1, -h)
end

function Window:SelectTab(tab)
    if type(tab) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == tab then
                tab = t
                break
            end
        end
    end
    if type(tab) ~= "table" or self.Current == tab then
        return
    end
    local prev = self.Current
    self.Current = tab
    self:_closeMenu()
    for _, t in ipairs(self.Tabs) do
        t.Page.Visible = t == tab
        t:_paint()
    end
    self:_moveIndicator(prev ~= nil)

    self.HeadTitle.Text = tab.DisplayName
    self.PageDescription.Text = tab.Description or ""
    self:_layoutPage()
    if tab == self.Welcome and self._layoutWelcome then self._layoutWelcome() end
    if prev then
        tab.Page.Position = UDim2.fromOffset(18, 0)
        Tween(tab.Page, 0.45, { Position = UDim2.fromOffset(0, 0) })
        UI.Pop(tab.Page)
    end
end

---------------------------------------------------------------------
-- Show / hide
---------------------------------------------------------------------
function Window:_islandCenter()
    local isl = self.Island
    local h = isl and isl.Root.Size.Y.Offset or 44
    local x = isl and isl.X or 0
    return UDim2.new(0.5, x, 0, 14 + h / 2)
end

function Window:_blur(on)
    if on then
        if not self.BlurFx or not self.BlurFx.Parent then
            self.BlurFx = New("BlurEffect", { Name = "SlimeUIBlur", Size = 0, Parent = Lighting })
        end
        Tween(self.BlurFx, 0.45, { Size = 10 })
    elseif self.BlurFx then
        Tween(self.BlurFx, 0.3, { Size = 0 })
    end
end

function Window:SetVisible(v)
    v = v and true or false
    if v == self.Visible or self.Destroyed then
        return
    end
    self.Visible = v
    self:_closeMenu()
    if self.Cmd then
        self.Cmd:Close()
    end
    -- a hidden window gets no MouseLeave: clear hover so no tab row stays lit
    for _, t in ipairs(self.Tabs) do
        if t._hover then
            t._hover = false
            t:_paint()
        end
    end
    local Holder, Main = self.Holder, self.Main
    local _, s = self:_metrics()
    local useIsland = self.Island ~= nil and self.Island.Root.Visible
    self._animating = true
    local token = {}
    self._visToken = token
    local function done(after)
        task.delay(after, function()
            if self._visToken == token then
                self._animating = false
                if not self.Visible then
                    Holder.Visible = false
                end
                self:_applyLayout(false)
            end
        end)
    end
    if v then
        self:_blur(self.BlurEnabled)
        local back = self._restore or UDim2.fromScale(0.5, 0.5)
        Holder.Size = UDim2.fromOffset(self.Base.X, self.Base.Y)
        Holder.Visible = true
        if useIsland and self._collapsed then
            local isl = self.Island
            isl:Gulp()
            Holder.Position = self:_islandCenter()
            -- CRT on: a line leaves the island, widens, then opens up
            local iw = isl.Root.Size.X.Offset
            self.Scale.Scale = s
            Holder.Size = UDim2.fromOffset(iw / s, 3 / s)
            Main.GroupTransparency = 0.5
            self.Flash.BackgroundTransparency = 0
            Tween(Holder, 0.3, { Position = back, Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quint)
            task.delay(0.3, function()
                if self._visToken == token then
                    Tween(Holder, 0.34, { Size = UDim2.fromOffset(self.Base.X, self.Base.Y) }, Enum.EasingStyle.Quint)
                    Tween(Main, 0.3, { GroupTransparency = 0 })
                    Tween(self.Flash, 0.35, { BackgroundTransparency = 1 })
                end
            end)
            done(0.7)
        else
            Holder.Position = back
            if self._introShow then
                -- the intro already placed and is animating the window
                self._introShow = nil
                Main.GroupTransparency = 0
                done(0.1)
            else
                self.Scale.Scale = s * 0.96
                Tween(self.Scale, 0.45, { Scale = s }, Enum.EasingStyle.Quint)
                Tween(Main, 0.3, { GroupTransparency = 0 })
                done(0.5)
            end
        end
        self._collapsed = false
        if self.Island then
            self.Island:Refresh()
        end
    else
        self:_blur(false)
        self._restore = Holder.Position
        if useIsland then
            self._collapsed = true
            local isl = self.Island
            local target = self:_islandCenter()
            -- CRT off: squash to a bright line, then the line flies into the island
            self.Flash.BackgroundTransparency = 1
            Tween(self.Flash, 0.16, { BackgroundTransparency = 0 })
            Tween(Holder, 0.22, { Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 0.5 })
            task.delay(0.22, function()
                if self._visToken ~= token then
                    return
                end
                Tween(Holder, 0.36, { Position = target, Size = UDim2.fromOffset(isl.Root.Size.X.Offset / s, 2 / s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                Tween(Main, 0.25, { GroupTransparency = 1 })
                task.delay(0.26, function()
                    Tween(self.Flash, 0.12, { BackgroundTransparency = 1 })
                end)
            end)
            task.delay(0.55, function()
                if self._visToken == token then
                    isl:Gulp()
                    isl:Refresh()
                end
            end)
            done(0.62)
        else
            self._collapsed = self.Island ~= nil
            Tween(self.Scale, 0.22, { Scale = s * 0.93 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 1 })
            done(0.25)
        end
        if self.Island then
            self.Island:Refresh()
        end
    end
end

function Window:Toggle()
    self:SetVisible(not self.Visible)
end

function Window:_hideToIsland()
    self:SetVisible(false)
    if not self._hintShown and self.IslandNotify then
        self._hintShown = true
        local how = self.Island and "Click the island at the top" or "Use the floating button"
        if self.ToggleKey then
            how = how .. " or press " .. self.ToggleKey.Name
        end
        self:Notify({ Title = self.Title .. " is hidden", Content = how .. " to open it again.", Icon = "eye-off", Duration = 4 })
    end
end

function Window:SetScale(s)
    self.UserScale = math.clamp(tonumber(s) or 1, 0.5, 1.5)
    self:_applyLayout(true)
end

function Window:SetBlur(on)
    self.BlurEnabled = on and true or false
    if self.Visible then
        self:_blur(self.BlurEnabled)
    end
end

function Window:Zoom(on)
    if on == nil then
        on = not self.Zoomed
    end
    self.Zoomed = on
    self:_applyLayout(true)
end

-- Accent palette: Slime / Sakura / Blaze
function Window:SetPalette(name)
    name = Theme.PaletteName(name)
    if not name then
        return false
    end
    Theme.Build(name)
    self.Palette = name
    Repaint(true)
    self:_saveLook()
    return true
end

function Window:_saveLook()
    if typeof(writefile) == "function" then
        WriteJSON(SlimeUI.Folder .. "/look.json", { Palette = self.Palette, IslandNotes = self.IslandNotify })
    end
end

-- How many feature toggles are on (Settings toggles and sub-options do not count)
function Window:_runningCount(tab)
    local n = 0
    for _, t in ipairs(self._toggles) do
        if t.Api.Value and not t.Tab.IsSettings and not t.Sub and (tab == nil or t.Tab == tab) then
            n += 1
        end
    end
    return n
end

-- something was switched on or off: counts on sections and the island
function Window:_countsChanged()
    for _, t in ipairs(self.Tabs) do
        for _, sec in ipairs(t.Sections) do
            if sec._paintCount then
                sec:_paintCount()
            end
        end
    end
    if self.Island then
        self.Island:Refresh()
    end
    for _, fn in ipairs(self._countHooks or {}) do
        task.spawn(pcall, fn)
    end
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:_closeMenu()
    for _, c in ipairs(self._conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(self._conns)
    if self.BlurFx then
        local fx = self.BlurFx
        Tween(fx, 0.25, { Size = 0 })
        task.delay(0.3, function()
            fx:Destroy()
        end)
    end
    Tween(self.Main, 0.25, { GroupTransparency = 1 })
    Tween(self.Scale, 0.25, { Scale = self.Scale.Scale * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local gui = self.Gui
    task.delay(0.3, function()
        gui:Destroy()
    end)
    if env.__SlimeUIWindow == self then
        env.__SlimeUIWindow = nil
    end
end

-- >>> Elements.lua
---------------------------------------------------------------------
-- Tabs, sections and elements (sizes and colours follow the game HUD mockups)
---------------------------------------------------------------------
local ElementNames = { "Toggle", "Slider", "Button", "Dropdown", "Segmented", "Keybind", "Input", "Label", "Paragraph", "KeyStatus" }

function Window:Tab(a, b)
    local o = type(a) == "table" and a or { Name = a, Icon = b }
    local S = self.S
    self._tabN = (self._tabN or 0) + 1
    local t = setmetatable({
        Window = self,
        Name = o.Name or ("Tab " .. self._tabN),
        Icon = o.Icon,
        Order = o.Order or o._order or self._tabN,
        IsSettings = o._settings == true,
        -- sections go in two columns unless the tab (or the window) asks for one
        OneColumn = (o.Columns or self.Opts.Columns) == 1,
        Index = self._tabN,
        Number = self._tabN,
        Sections = {},
        Elements = {},
    }, Tab)

    t.Description = o.Description
    if t.Icon == "dumbbell" and not GetIcon(t.Icon) then t.Icon = "medal" end
    t.DisplayName = o._display or t.Name
    if self.Welcome and t.Name == "Home" then
        self.SessionTab = t
        t.DisplayName = "Session"
        t.Icon = "activity"
    end
    local btn = New("TextButton", {
        Name = "Tab",
        Size = UDim2.fromOffset(S.SideW - 20, S.TabH),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 4,
        Parent = self.TabList,
    }, { Corner(S.R.Tab) })
    Bind(btn, { BackgroundColor3 = "Plate" })
    local iconBox = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = btn,
    })
    local img = GetIcon(t.Icon)
    if img then
        t.Glyph = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 5,
            Parent = iconBox,
        })
    else
        t.Glyph = Text({
            Size = UDim2.fromScale(1, 1),
            Text = string.upper(string.sub(t.Name, 1, 1)),
            TextSize = 15,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 5,
            Parent = iconBox,
        })
    end
    t.NameLabel = Text({
        Name = "Name",
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.new(1, -60, 1, 0),
        Text = t.DisplayName,
        TextSize = 15,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = btn,
    })
    t.TabButton, t.IconBox = btn, iconBox

    t.Page = New("ScrollingFrame", {
        Name = "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.4,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        ZIndex = 2,
        Parent = self.Pages,
    }, { List(14), Pad(4, 22, 22, 22) })
    Bind(t.Page, { ScrollBarImageColor3 = "Track" })

    -- hover only lights the row; the selected row is the window's Indicator
    self:_on(btn.MouseEnter, function()
        t._hover = true
        t:_paint()
    end)
    self:_on(btn.MouseLeave, function()
        t._hover = false
        t:_paint()
    end)
    self:_on(btn.MouseButton1Click, function()
        self:SelectTab(t)
    end)

    table.insert(self.Tabs, t)
    if self._layoutWelcome then self._layoutWelcome() end
    if not t.IsSettings then
        table.insert(self._cmds, {
            Title = "Open " .. t.DisplayName,
            Group = "Tab",
            Rank = 3,
            Run = function()
                if not self.Visible then
                    self:SetVisible(true)
                end
                self:SelectTab(t)
            end,
        })
    end
    t:_layoutButton()
    Hook(function()
        t:_paint()
    end)
    self:_relayoutTabs()
    if not self.Current and not t.IsSettings then
        self:SelectTab(t)
    end
    return t
end
Window.AddTab = Window.Tab

function Tab:_layoutButton()
    local W = self.Window
    local compact = W.Compact
    if compact then
        self.TabButton.Size = UDim2.fromOffset(44, 44)
        self.IconBox.AnchorPoint = Vector2.new(0.5, 0.5)
        self.IconBox.Position = UDim2.fromScale(0.5, 0.5)
    else
        self.TabButton.Size = UDim2.fromOffset(W.S.SideW - 20, W.S.TabH)
        self.IconBox.AnchorPoint = Vector2.new(0, 0.5)
        self.IconBox.Position = UDim2.new(0, 16, 0.5, 0)
    end
    self.NameLabel.Visible = not compact
end

-- one tone: icon and name share a colour, grey normally, white on hover or when selected
function Tab:_paint()
    local W, T = self.Window, Theme.T
    local on = W.Current == self
    local fg = (on or self._hover) and T.Text or T.Sub
    Tween(self.TabButton, 0.15, { BackgroundTransparency = (self._hover and not on) and 0 or 1 })
    Tween(self.NameLabel, 0.15, { TextColor3 = fg })
    if self.Glyph:IsA("ImageLabel") then
        Tween(self.Glyph, 0.15, { ImageColor3 = fg })
    else
        self.Glyph.TextColor3 = fg
    end
end

function Tab:Select()
    self.Window:SelectTab(self)
end

function Tab:_next()
    self._n = (self._n or 0) + 1
    return self._n
end

-- Things added to a tab go into its page, or into a column (see Tab:Columns)
function Tab:_host()
    return self._column or self.Page
end

-- Section: a card with a header row (title, "x/n ON") and rows
-- opts = { Chip = fixed text for the right chip } (Color is accepted and ignored)
function Tab:Section(name, opts)
    local S = Theme.Style
    if type(name) == "table" then
        opts, name = name, name.Name or name.Title
    end
    opts = opts or {}
    -- a section added straight to the tab goes into a pair of columns (the mockup's 2-column grid):
    -- the column that is shorter so far. Anything else added in between starts a new pair.
    if not self._column and not self.OneColumn and not opts.Full then
        local grid = self._grid
        if not grid or grid.Order ~= self._n then
            grid = { Cols = { self:Columns(2) }, Secs = { {}, {} } }
            self._grid = grid
        end
        local function load(i)
            local h = 0
            for _, s in ipairs(grid.Secs[i]) do
                h += (s.HasHead and 41 or 0) + 60 * #s.Rows + 14
            end
            return h
        end
        local pick = load(2) < load(1) and 2 or 1
        local sec = grid.Cols[pick]:Section(name, opts)
        table.insert(grid.Secs[pick], sec)
        grid.Order = self._n
        self._section = sec
        return sec
    end
    local sec = setmetatable({ Tab = self, Window = self.Window, Rows = {}, Name = name, _toggles = {} }, Section)
    local holder = New("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local card = UI.Card(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    List(0).Parent = card
    -- the last row has 14 px under it in the mockup, the others 12
    New("Frame", { Name = "End", Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1, LayoutOrder = 1e6, Parent = card })
    sec.Holder, sec.Card = holder, card
    table.insert(self.Sections, sec)
    if name and name ~= "" then
        local head = New("Frame", {
            Name = "Head",
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            Parent = card,
        })
        Bind(Text({
            Name = "Title",
            Position = UDim2.fromOffset(16, 4),
            Size = UDim2.new(1, -112, 1, -4),
            Text = name,
            TextSize = 13,
            FontFace = S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Heading" })
        local chip = New("Frame", {
            Name = "Count",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -16, 0.5, 2),
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            Visible = false,
            Parent = head,
        }, { Corner(2), Pad(0, 10, 0, 10) })
        Bind(chip, { BackgroundColor3 = "Chip" })
        UI.Shape(chip, "para")
        sec.CountText = Bind(Text({
            Size = UDim2.fromScale(0, 1),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = "",
            TextSize = 11,
            FontFace = S.MonoBold,
            Parent = chip,
        }), { TextColor3 = "Sub" })
        sec.CountChip = chip
        sec.HasHead = true
        if opts.Chip then
            sec:SetChip(opts.Chip)
        end
    end
    self._section = sec
    return sec
end
Tab.AddSection = Tab.Section

-- Fixed text in the header chip (nil hides it again)
function Section:SetChip(text)
    self._chipText = text
    if self.CountChip then
        self.CountChip.Visible = text ~= nil
        self.CountText.Text = text and tostring(text) or ""
    end
end

function Section:_paintCount()
    if not self.CountChip or self._chipText then
        return
    end
    local n, on = #self._toggles, 0
    for _, api in ipairs(self._toggles) do
        if api.Value then
            on += 1
        end
    end
    self.CountChip.Visible = n > 0 and not self.Tab.IsSettings
    self.CountText.Text = on .. " / " .. n .. " on"
end

function Tab:_current()
    if not self._section then
        self:Section(nil, { Full = true })
    end
    return self._section
end

for _, n in ipairs(ElementNames) do
    Tab[n] = function(self, ...)
        local s = self:_current()
        return s[n](s, ...)
    end
    Tab["Add" .. n] = Tab[n]
end
Tab.Textbox = Tab.Input
Tab.AddTextbox = Tab.Input

---------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------
-- o = { Name, Description, Height, Right (px kept free on the right), Top, Kind, SearchName, Auto }
-- In a toggle's options panel (sec.Sub) rows are 30 px: an uppercase label left, the control right.
-- A description wraps independently of its row. Keep the extra height local
-- to the row, including when a toggle has an expandable options panel.
local function FitDescription(window, label, minimum, resize)
    local lastHeight
    local function fit()
        if label.AbsoluteSize.X <= 0 then return end
        local height = minimum + math.max(0, math.round(label.AbsoluteSize.Y / window.Scale.Scale) - 16)
        if height ~= lastHeight then
            lastHeight = height
            resize(height)
        end
    end
    window:_on(label:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
end

local function Row(sec, o)
    local S = Theme.Style
    if sec.Sub then
        local row = New("Frame", {
            Name = o.Kind or "Row",
            Size = UDim2.new(1, 0, 0, o.Auto and 0 or 30),
            AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            LayoutOrder = #sec.Rows + 1,
            Parent = sec.Card,
        })
        local nameL
        if o.Name then
            nameL = Bind(Text({
                Name = "Name",
                Size = UDim2.new(1, -(o.SubRight or o.Right or 120), 1, 0),
                Text = o.Name,
                TextSize = 12,
                FontFace = F(W_SEMI),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            }), { TextColor3 = "Label" })
        end
        local entry = { Row = row, Name = string.lower(o.SearchName or o.Name or "") }
        table.insert(sec.Rows, entry)
        if sec.Added then
            sec.Added()
        end
        return row, nameL, nil, 0
    end
    local px = 16
    local desc = o.Description
    local h = o.Height or (desc and 60 or 48)
    local row = New("Frame", {
        Name = o.Kind or "Row",
        Size = UDim2.new(1, 0, 0, o.Auto and 0 or h),
        AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
        BackgroundTransparency = 1,
        LayoutOrder = #sec.Rows + 1,
        Parent = sec.Card,
    })
    local sep = New("Frame", {
        Name = "Sep",
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        Visible = sec.HasHead == true or #sec.Rows > 0,
        Parent = row,
    })
    Bind(sep, { BackgroundColor3 = "RowLine" })
    local nameL, descL
    if o.Name then
        local top = o.Top or (desc and 12 or 0)
        nameL = Bind(Text({
            Name = "Name",
            Position = UDim2.fromOffset(px, top),
            Size = UDim2.new(1, -px - (o.Right or 120), 0, (desc or o.Top) and 19 or h),
            Text = o.Name,
            TextSize = 15,
            FontFace = F(W_BOLD),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        }), { TextColor3 = "Text" })
        if desc then
            descL = Bind(Text({
                Name = "Desc",
                Position = UDim2.fromOffset(px, top + 21),
                Size = UDim2.new(1, -px - (o.Right or 120), 0, 16),
                Text = desc,
                TextSize = 12.5,
                FontFace = F(W_MED),
                TextWrapped = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = row,
            }), { TextColor3 = "Sub" })
            if o.Kind ~= "Toggle" then
                FitDescription(sec.Window, descL, h, function(height)
                    row.Size = UDim2.new(1, 0, 0, height)
                end)
            end
        end
    end
    local entry = { Row = row, Sep = sep, Name = string.lower(o.SearchName or o.Name or "") }
    table.insert(sec.Rows, entry)
    table.insert(sec.Tab.Elements, entry)
    return row, nameL, descL, px
end
UI.Row = Row

local function Flag(o, api, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
        SlimeUI.Options[o.Flag] = api
    end
end

local function SetFlag(o, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
    end
end

---------------------------------------------------------------------
-- Toggle: 58x24 ON / OFF switch. Options added to it (api:Slider(...), api:Dropdown(...), ...)
-- go in a panel under the row that opens when the toggle turns on.
---------------------------------------------------------------------
local SubNames = { "Toggle", "Slider", "Dropdown", "Segmented", "Keybind", "Input", "Button", "Label" }

function Section:Toggle(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local W, sec = self.Window, self
    local sub = self.Sub
    local row, nameL, descL, px = Row(self, {
        Name = o.Name,
        Description = (not sub) and o.Description or nil,
        Right = 64,
        SubRight = 60,
        Kind = "Toggle",
    })
    local baseH = sub and 30 or row.Size.Y.Offset
    local hit = New("TextButton", { Name = "Hit", Size = UDim2.new(1, 0, 0, baseH), BackgroundTransparency = 1, Text = "", Parent = row })
    local sw = UI.Switch(sub and {
        Parent = row,
        Position = UDim2.new(1, 0, 0, baseH / 2),
        W = 42, H = 20, KW = 18, KH = 14,
        Labels = false,
    } or {
        Parent = row,
        Position = UDim2.new(1, -px, 0, baseH / 2),
    })
    local state = o.Default == true
    local api = { Type = "Toggle", Value = state, Switch = sw.Frame }

    -- options panel (made when the first option is added)
    local panel, opts, panelH, opened = nil, nil, 0, false
    local chev
    local function setOpen(v, animated)
        if not panel then
            return
        end
        opened = v
        local h = baseH + (v and (panelH + 11) or 0)
        if animated then
            Tween(row, 0.32, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
            Tween(chev, 0.3, { Rotation = v and 180 or 0 })
        else
            row.Size = UDim2.new(1, 0, 0, h)
            chev.Rotation = v and 180 or 0
        end
    end
    if descL then
        FitDescription(W, descL, baseH, function(height)
            baseH = height
            hit.Size = UDim2.new(1, 0, 0, height)
            sw.Frame.Position = UDim2.new(1, -px, 0, height / 2)
            if panel then
                chev.Parent.Position = UDim2.new(1, -px - 42, 0, height / 2)
                panel.Position = UDim2.fromOffset(px, height - 1)
                setOpen(opened, false)
            else
                row.Size = hit.Size
            end
        end)
    end
    local function ensurePanel()
        if panel then
            return
        end
        row.ClipsDescendants = true
        local cb = New("TextButton", {
            Name = "Expand",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -px - 42, 0, baseH / 2),
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 2,
            Parent = row,
        }, { Corner(2) })
        Bind(cb, { BackgroundColor3 = "Hover" })
        UI.Shape(cb, "cut")
        chev = Bind(Icon("chevron-down", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(15, 15),
            ZIndex = 3,
            Parent = cb,
        }), { ImageColor3 = "Sub" })
        UI.Hover(cb, cb, 1, 0)
        W:_on(cb.MouseButton1Click, function()
            setOpen(not opened, true)
        end)
        for _, l in ipairs({ nameL, descL }) do
            if l then
                l.Size = UDim2.new(1, -px - 84 - 40, 0, l.Size.Y.Offset)
            end
        end
        panel = New("CanvasGroup", {
            Name = "Options",
            Position = UDim2.fromOffset(px, baseH - 1),
            Size = UDim2.new(1, -px * 2, 0, 0),
            GroupTransparency = state and 0 or 0.55,
            Parent = row,
        }, { Corner(2) })
        Bind(panel, { BackgroundColor3 = "Inset" })
        UI.Shape(panel, "cut")
        opts = New("Frame", {
            Name = "List",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Parent = panel,
        }, { List(6), Pad(8, 12, 8, 12) })
        api.Options = setmetatable({ Tab = sec.Tab, Window = W, Rows = {}, Card = opts, Sub = true, _toggles = {} }, Section)
        api.Options.Added = function()
            local n = #api.Options.Rows
            panelH = 16 + math.max(0, n - 1) * 6
            for _, item in ipairs(api.Options.Rows) do panelH += item.Row.Size.Y.Offset end
            panel.Size = UDim2.new(1, -px * 2, 0, panelH)
            if opened then
                setOpen(true, false)
            end
        end
        if state then
            opened = true
        end
    end
    for _, n in ipairs(SubNames) do
        api[n] = function(_, ...)
            ensurePanel()
            local r = api.Options[n](api.Options, ...)
            setOpen(opened, false)
            return r
        end
    end

    function api:Set(v, silent)
        state = v and true or false
        api.Value = state
        SetFlag(o, state)
        sw.Paint(state, true)
        if panel then
            Tween(panel, 0.25, { GroupTransparency = state and 0 or 0.55 })
            setOpen(state, true)
        end
        if not sub then
            sec:_paintCount()
            W:_countsChanged()
        end
        if not silent and o.Callback then
            task.spawn(o.Callback, state)
        end
    end
    local function flip()
        api:Set(not state)
        if not sub then
            W:_feature(sec.Tab, o, state)
        end
    end
    W:_on(sw.Frame.MouseButton1Click, flip)
    W:_on(hit.MouseButton1Click, flip)
    sw.Paint(state, false)
    Flag(o, api, state)
    table.insert(W._toggles, { Api = api, Tab = self.Tab, Sub = sub, Opts = o })
    table.insert(self._toggles, api)
    if not sub then
        self:_paintCount()
    end
    if not self.Tab.IsSettings and not sub then
        table.insert(W._cmds, {
            Title = o.Name or "Toggle",
            Group = "Toggle",
            Rank = 1,
            Right = function()
                return api.Value and "On" or "Off"
            end,
            Hot = function()
                return api.Value
            end,
            Run = flip,
        })
    end
    return api
end

---------------------------------------------------------------------
-- Slider with a separate editable value and a continuous track
---------------------------------------------------------------------
function Section:Slider(a, b, c, d, e)
    local o = type(a) == "table" and a or { Name = a, Min = b, Max = c, Default = d, Callback = e }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
    if max < min then
        min, max = max, min
    end
    local inc = tonumber(o.Increment) or 1
    if inc <= 0 then
        inc = 1
    end
    local decimals = 0
    local dot = string.find(tostring(inc), ".", 1, true)
    if dot then
        decimals = #tostring(inc) - dot
    end
    local value = math.clamp(tonumber(o.Default) or min, min, max)
    local suffix = Trim(o.Suffix or "")
    local function fmt(v)
        return string.format("%." .. decimals .. "f", v)
    end
    local unit = suffix == "" and "" or (suffix:sub(1, 1) == "%" and suffix or " " .. suffix)
    local vw = math.max(34, TextWidth(fmt(min) .. unit, 12, "mono"), TextWidth(fmt(max) .. unit, 12, "mono")) + 8
    local row, nameL, _, px = Row(self, {
        Name = o.Name, Description = o.Description, Right = 16, SubRight = 0,
        Height = o.Description and 80 or 58, Top = 10, Kind = "Slider",
    })
    if sub then
        row.Size = UDim2.new(1, 0, 0, 48)
        if nameL then nameL.Size = UDim2.new(1, 0, 0, 20) end
        if self.Added then self.Added() end
    end
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 1, -17),
        Size = UDim2.fromOffset(vw, 22),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 12,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ClearTextOnFocus = false,
        Parent = row,
    })
    Bind(box, { TextColor3 = "Text" })
    local holder = Bind(New("Frame", {
        Name = "Track", Position = UDim2.new(0, px + 5, 1, -19),
        Size = UDim2.new(1, -2 * px - vw - 22, 0, 4), BorderSizePixel = 0, Parent = row,
    }, { Corner("full") }), { BackgroundColor3 = "Track" })
    local fill = Bind(New("Frame", {
        Name = "Fill", BorderSizePixel = 0, Parent = holder,
    }, { Corner("full") }), { BackgroundColor3 = "Heading" })
    Bind(New("Frame", {
        Name = "Thumb", Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(1, 0.5), BorderSizePixel = 0, Parent = fill,
    }, { Corner("full") }), { BackgroundColor3 = "Text" })
    local hit = New("TextButton", {
        Name = "Hit",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 12, 1, 14),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = holder,
    })

    local api = { Type = "Slider" }
    local function render()
        local alpha = (max > min) and (value - min) / (max - min) or 0
        fill.Size = UDim2.fromScale(alpha, 1)
        box.Text = fmt(value) .. unit
    end
    function api:Set(v, silent)
        v = tonumber(v) or value
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        v = tonumber(fmt(v))
        local changed = v ~= value
        value = v
        api.Value = v
        SetFlag(o, v)
        render()
        if changed and not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    local sliding = false
    local function fromX(x)
        local alpha = math.clamp((x - holder.AbsolutePosition.X) / math.max(1, holder.AbsoluteSize.X), 0, 1)
        api:Set(min + (max - min) * alpha)
    end
    W:_on(hit.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        sliding = true
        self.Tab.Page.ScrollingEnabled = false
        fromX(input.Position.X)
        local cn
        cn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                cn:Disconnect()
                sliding = false
                self.Tab.Page.ScrollingEnabled = true
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if sliding and IsMove(input) then
            fromX(input.Position.X)
        end
    end)
    W:_on(box.FocusLost, function()
        local num = tonumber((string.gsub(box.Text, "[^%d%.%-]", "")))
        if num then
            api:Set(num)
        else
            render()
        end
    end)
    api.Value = value
    render()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Button: Default = dark plate, Primary = accent gradient, Danger = red
---------------------------------------------------------------------
function Section:Button(a, b)
    local o = type(a) == "table" and a or { Name = a, Callback = b }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local kind = o.Style or (o.Primary and "Primary") or (o.Danger and "Danger") or "Default"
    -- the name and description get all the room the button does not use
    local reserve = TextWidth(string.upper(o.ButtonText or "Run"), 12, "title", 0.12) + (o.ButtonIcon and 21 or 0) + (sub and 24 or 32) + 14
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = reserve, SubRight = reserve, Kind = "Button" })
    local btn = New("TextButton", {
        Name = "Button",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, sub and 26 or 32),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Button), Pad(0, sub and 12 or 16, 0, sub and 12 or 16) })
    UI.Shape(btn, "cut")
    local inner = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = btn,
    }, { List(7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local icon = Icon(o.ButtonIcon or "", {
        Size = UDim2.fromOffset(14, 14),
        Visible = o.ButtonIcon ~= nil and GetIcon(o.ButtonIcon) ~= nil,
        LayoutOrder = 1,
        Parent = inner,
    })
    local label = Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = string.upper(o.ButtonText or "Run"),
        TextSize = 12,
        FontFace = S.Title,
        LayoutOrder = 2,
        Parent = inner,
    })
    local grad = New("UIGradient", { Enabled = kind == "Primary", Parent = btn })
    local base
    Hook(function(T)
        grad.Color = ColorSequence.new(T.A, T.B)
        local fg
        if kind == "Primary" then
            base, fg = WHITE, T.Ink
        elseif kind == "Danger" then
            base, fg = T.Danger, T.DangerText
        else
            base, fg = T.Button, T.Label
        end
        btn.BackgroundColor3 = base
        label.TextColor3 = fg
        icon.ImageColor3 = fg
    end)
    UI.Press(btn)
    W:_on(btn.MouseEnter, function()
        if kind == "Default" then
            Tween(btn, 0.15, { BackgroundColor3 = Theme.T.Hover })
        else
            Tween(btn, 0.15, { BackgroundTransparency = 0.12 })
        end
    end)
    W:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundColor3 = base, BackgroundTransparency = 0 })
    end)
    W:_on(btn.MouseButton1Click, function()
        if o.Callback then
            task.spawn(o.Callback)
        end
    end)
    if not self.Tab.IsSettings and not sub then
        table.insert(W._cmds, {
            Title = o.Name or "Button",
            Group = self.Tab.Name,
            Rank = 2,
            Right = function()
                return o.ButtonText or "Run"
            end,
            Run = function()
                if o.Callback then
                    o.Callback()
                end
            end,
        })
    end
    return {
        Type = "Button",
        Button = btn,
        SetText = function(_, t)
            Track(label, string.upper(tostring(t)))
        end,
    }
end

---------------------------------------------------------------------
-- Popup menu (dropdowns)
---------------------------------------------------------------------
function Window:_closeMenu()
    local m = self._menu
    if not m then
        return
    end
    self._menu = nil
    if m.OnClose then
        m.OnClose()
    end
    Tween(m.Scale, 0.12, { Scale = 0.96 })
    Tween(m.Menu, 0.12, { GroupTransparency = 1 })
    m.Overlay.Active = false
    task.delay(0.14, function()
        m.Overlay:Destroy()
    end)
end

function Window:_openMenu(anchor, options, isSelected, onPick, onClose)
    self:_closeMenu()
    local S, T = self.S, Theme.T
    local overlay = New("TextButton", {
        Name = "MenuOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 60,
        Parent = self.Gui,
    })
    overlay.MouseButton1Click:Connect(function()
        self:_closeMenu()
    end)
    local itemH, pad = 32, 5
    local height = math.min(math.max(#options, 1) * (itemH + 2) + pad * 2, 260)
    local width = math.max(anchor.AbsoluteSize.X, 200)
    local rel = anchor.AbsolutePosition - self.Gui.AbsolutePosition
    local x = math.clamp(rel.X + anchor.AbsoluteSize.X - width, 8, math.max(8, self.Gui.AbsoluteSize.X - width - 8))
    local y = rel.Y + anchor.AbsoluteSize.Y + 6
    local up = y + height > self.Gui.AbsoluteSize.Y - 8
    if up then
        y = rel.Y - 6
    end
    local menu = New("CanvasGroup", {
        Name = "Menu",
        AnchorPoint = up and Vector2.new(0, 1) or Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Menu,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 61,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Stroke(T.MenuLine, 0, 1, menu)
    UI.Shape(menu, "cut")
    local sc = New("UIScale", { Scale = 0.96, Parent = menu })
    Tween(sc, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
    Tween(menu, 0.18, { GroupTransparency = 0 })
    self._menu = { Overlay = overlay, Menu = menu, Scale = sc, OnClose = onClose }
    local scroll = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Sub,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 62,
        Parent = menu,
    }, { List(2), Pad(pad, pad, pad, pad) })
    if #options == 0 then
        Text({ Size = UDim2.new(1, 0, 0, itemH), Text = "No options", TextColor3 = T.Sub, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = scroll })
    end
    for i, opt in ipairs(options) do
        local item = New("TextButton", {
            Name = "Option",
            Size = UDim2.new(1, 0, 0, itemH),
            BackgroundColor3 = T.MenuSel,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            ZIndex = 63,
            Parent = scroll,
        }, { Corner(2) })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ImageColor3 = T.AText,
            ImageTransparency = isSelected(opt) and 0 or 1,
            ZIndex = 64,
            Parent = item,
        })
        local label = Text({
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(opt),
            TextColor3 = isSelected(opt) and T.Text or T.Label,
            TextSize = 13,
            FontFace = F(W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 64,
            Parent = item,
        })
        item.MouseEnter:Connect(function()
            item.BackgroundTransparency = 0
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundTransparency = 1
        end)
        item.MouseButton1Click:Connect(function()
            local close = onPick(opt)
            if close then
                self:_closeMenu()
            else
                local on = isSelected(opt)
                Tween(check, 0.15, { ImageTransparency = on and 0 or 1 })
                label.TextColor3 = on and T.Text or T.Label
            end
        end)
    end
end

---------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------
function Section:Dropdown(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    local options = o.Options or o.Values or {}
    local multi = o.Multi == true
    local value
    if multi then
        value = {}
        for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do
            value[v] = true
        end
    else
        value = o.Default
    end
    local bw = sub and 126 or 144
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = bw + 26, SubRight = bw + 10, Kind = "Dropdown" })
    local btn = New("TextButton", {
        Name = "Select",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(bw, sub and 28 or 32),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Field) })
    Bind(btn, { BackgroundColor3 = "Control" })
    local edge = Bind(Stroke(WHITE, 1, 1, btn), { Color = "A" })
    UI.Shape(btn, "cut")
    local label = Bind(Text({
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -41, 1, 0),
        Text = "",
        TextSize = 13,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    }), { TextColor3 = "Text" })
    local chev = Bind(Icon("chevron-down", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 3,
        Parent = btn,
    }), { ImageColor3 = "Label" })
    UI.HoverColor(btn, btn, "Control", "Hover")
    UI.Press(btn, 0.97)

    local api = { Type = "Dropdown" }
    local function output()
        if multi then
            local list = {}
            for _, opt in ipairs(options) do
                if value[opt] then
                    table.insert(list, opt)
                end
            end
            return list
        end
        return value
    end
    local function display()
        if multi then
            local list = output()
            label.Text = #list == 0 and "None" or table.concat(list, ", ")
        else
            label.Text = value ~= nil and tostring(value) or "Select"
        end
        btn.Size = UDim2.fromOffset(math.clamp(TextWidth(label.Text, 13, "semi") + 41, sub and 64 or 96, bw), btn.Size.Y.Offset)
    end
    function api:Set(v, silent)
        if multi then
            value = {}
            for _, x in ipairs(type(v) == "table" and v or { v }) do
                value[x] = true
            end
        else
            value = v
        end
        api.Value = output()
        SetFlag(o, api.Value)
        display()
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    function api:Refresh(newOptions, keep)
        options = newOptions or {}
        if not keep then
            api:Set(multi and {} or nil, true)
        end
        display()
    end
    W:_on(btn.MouseButton1Click, function()
        Tween(chev, 0.25, { Rotation = 180 })
        edge.Transparency = 0.3
        W:_openMenu(btn, options, function(opt)
            return multi and value[opt] == true or value == opt
        end, function(opt)
            if multi then
                value[opt] = not value[opt] or nil
                api:Set(output())
                return false
            end
            api:Set(opt)
            return true
        end, function()
            Tween(chev, 0.25, { Rotation = 0 })
            edge.Transparency = 1
        end)
    end)
    api.Value = output()
    display()
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Segmented: a full-width bar with a sliding gradient pill;
-- in a toggle's options it is a row of small pills on the right
---------------------------------------------------------------------
function Section:Segmented(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or {}
    local value = table.find(options, o.Default) and o.Default or options[1]
    local api = { Type = "Segmented" }
    local buttons = {}
    local place, paint

    if self.Sub then
        local widths, total = {}, 0
        for i, opt in ipairs(options) do
            widths[i] = TextWidth(string.upper(tostring(opt)), 12, "title", 0.08) + 26
            total += widths[i] + (i > 1 and 3 or 0)
        end
        local row = Row(self, { Name = o.Name, SubRight = total + 8, Kind = "Segmented" })
        local x = 0
        for i = #options, 1, -1 do
            local opt = options[i]
            local b = New("TextButton", {
                Name = "Option",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -x, 0.5, 0),
                Size = UDim2.fromOffset(widths[i], 26),
                AutoButtonColor = false,
                Text = string.upper(tostring(opt)),
                TextSize = 12,
                FontFace = S.Title,
                ZIndex = 2,
                Parent = row,
            }, { Corner(2) })
            UI.Shape(b, "para")
            x += widths[i] + 3
            buttons[opt] = b
        end
        place = function() end
        paint = function()
            local T = Theme.T
            for opt, b in pairs(buttons) do
                local on = opt == value
                Tween(b, 0.2, { BackgroundColor3 = on and T.Text or T.Control, TextColor3 = on and T.Window or T.Label })
            end
        end
    else
        local barH = 34
        local h = (o.Description and 18 or 0) + 14 + 19 + 10 + barH + 14
        local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 13, Right = 20, Kind = "Segmented" })
        local bar = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, px, 1, -14),
            Size = UDim2.new(1, -px * 2, 0, barH),
            Parent = row,
        }, { Corner(2) })
        Bind(bar, { BackgroundColor3 = "Inset" })
        Bind(Stroke(WHITE, 0, 1, bar), { Color = "CardLine" })
        UI.Shape(bar, "cut")
        local inset = 3
        local n = math.max(1, #options)
        local pill = New("Frame", {
            Name = "Pill",
            Position = UDim2.fromOffset(inset, inset),
            Size = UDim2.new(1 / n, -inset * 2 / n, 1, -inset * 2),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = bar,
        }, { Corner(2) })
        AccentGradient(pill, 0)
        UI.Shape(pill, "para", { H = barH - inset * 2 })
        for i, opt in ipairs(options) do
            local b = New("TextButton", {
                Name = "Option",
                Position = UDim2.new((i - 1) / n, 0, 0, 0),
                Size = UDim2.new(1 / n, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(opt)),
                TextSize = 12,
                FontFace = S.Title,
                ZIndex = 2,
                Parent = bar,
            })
            buttons[opt] = b
        end
        place = function(animated)
            local idx = table.find(options, value) or 1
            local pos = UDim2.new((idx - 1) / n, inset + (idx - 1) * (-inset * 2 / n), 0, inset)
            if animated then
                Tween(pill, 0.4, { Position = pos }, Enum.EasingStyle.Quint)
            else
                pill.Position = pos
            end
        end
        paint = function()
            local T = Theme.T
            for opt, b in pairs(buttons) do
                Tween(b, 0.25, { TextColor3 = opt == value and T.Ink or T.Label })
            end
        end
    end
    for opt, b in pairs(buttons) do
        W:_on(b.MouseButton1Click, function()
            if value ~= opt then
                api:Set(opt)
            end
        end)
    end
    function api:Set(v, silent)
        if not table.find(options, v) then
            return
        end
        value = v
        api.Value = v
        SetFlag(o, v)
        place(true)
        paint()
        if not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    Hook(function()
        paint()
    end)
    api.Value = value
    place(false)
    paint()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Keybind: a key chip; click it and press a key to change it
---------------------------------------------------------------------
function Section:Keybind(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local key = o.Default
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 140, SubRight = 110, Kind = "Keybind" })
    local chip = New("TextButton", {
        Name = "Key",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, self.Sub and 24 or 28),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
    Bind(chip, { BackgroundColor3 = "Control" })
    New("UISizeConstraint", { MinSize = Vector2.new(self.Sub and 0 or 112, 0), Parent = chip })
    local edge = Stroke(Theme.T.Track, 0, 1, chip)
    UI.Shape(chip, "cut")
    local label = Bind(Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        TextSize = 12,
        FontFace = S.MonoBold,
        ZIndex = 3,
        Parent = chip,
    }), { TextColor3 = "Text" })
    UI.Press(chip)
    local api = { Type = "Keybind" }
    local function display()
        -- "RightShift" -> "RIGHT SHIFT"
        Track(label, key and string.upper((string.gsub(key.Name, "(%l)(%u)", "%1 %2"))) or "NONE")
    end
    function api:Set(k, silent)
        if type(k) == "string" then
            k = Enum.KeyCode[k]
        end
        key = k
        api.Value = k
        SetFlag(o, k)
        display()
        if not silent and o.Changed then
            task.spawn(o.Changed, k)
        end
    end
    W:_on(chip.MouseButton1Click, function()
        if W._binding then
            return
        end
        W._binding = true
        Track(label, "PRESS A KEY")
        edge.Color, edge.Transparency = Theme.T.A, 0
        local cn
        cn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            cn:Disconnect()
            edge.Color, edge.Transparency = Theme.T.Track, 0
            if input.KeyCode == Enum.KeyCode.Escape then
                display()
            elseif input.KeyCode == Enum.KeyCode.Backspace then
                api:Set(nil)
            else
                api:Set(input.KeyCode)
            end
            task.defer(function()
                W._binding = false
            end)
        end)
    end)
    W:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or W._binding then
            return
        end
        if key and input.KeyCode == key and o.Callback then
            task.spawn(o.Callback)
        end
    end)
    api.Value = key
    display()
    Flag(o, api, key)
    return api
end

---------------------------------------------------------------------
-- Input: a text field on the right
---------------------------------------------------------------------
function Section:Input(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Placeholder = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local sub = self.Sub
    -- rows sit in half-width columns: the field leaves the name and description about 170 px
    local bw = 150
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = bw + 14, SubRight = bw + 10, Kind = "Input" })
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(bw, sub and 28 or 32),
        Text = tostring(o.Default or ""),
        PlaceholderText = o.Placeholder or "",
        TextSize = 13,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = o.ClearOnFocus == true,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.R.Field), Pad(0, 12, 0, 12) })
    Bind(box, { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local edge = Bind(Stroke(WHITE, 0, 1, box), { Color = "FieldLine" })
    UI.Shape(box, "cut")
    local api = { Type = "Input", Value = box.Text, Box = box }
    function api:Set(t, silent)
        box.Text = tostring(t or "")
        api.Value = box.Text
        SetFlag(o, api.Value)
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    W:_on(box.Focused, function()
        Tween(edge, 0.15, { Color = Theme.T.A })
    end)
    W:_on(box.FocusLost, function(enter)
        Tween(edge, 0.25, { Color = Theme.T.FieldLine })
        local t = box.Text
        if o.Numeric then
            t = string.gsub(t, "[^%d%.%-]", "")
            box.Text = t
        end
        api.Value = t
        SetFlag(o, t)
        if o.Callback then
            task.spawn(o.Callback, t, enter)
        end
    end)
    if o.Numeric then
        W:_on(box:GetPropertyChangedSignal("Text"), function()
            local clean = string.gsub(box.Text, "[^%d%.%-]", "")
            if clean ~= box.Text then
                box.Text = clean
            end
        end)
    end
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Label and Paragraph
---------------------------------------------------------------------
function Section:Label(a)
    local o = type(a) == "table" and a or { Text = a }
    local row, _, _, px = Row(self, { Auto = true, Kind = "Label", SearchName = o.Text })
    local label = Bind(Text({
        Name = "Text",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Text or ""),
        TextSize = 13,
        FontFace = F(W_MED),
        TextWrapped = true,
        Parent = row,
    }, { Pad(self.Sub and 6 or 13, px, self.Sub and 6 or 13, px) }), { TextColor3 = "Label" })
    return {
        Type = "Label",
        Label = label,
        Set = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

function Section:Paragraph(a, b)
    local o = type(a) == "table" and a or { Title = a, Content = b }
    local row, _, _, px = Row(self, { Auto = true, Kind = "Paragraph", SearchName = o.Title })
    local box = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(3), Pad(13, px, 14, px) })
    local title = Bind(Text({
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Title or ""),
        TextSize = 15,
        FontFace = F(W_BOLD),
        TextWrapped = true,
        LayoutOrder = 1,
        Parent = box,
    }), { TextColor3 = "Text" })
    local content = Bind(Text({
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Content or ""),
        TextSize = 13,
        FontFace = F(W_MED),
        TextWrapped = true,
        Visible = (o.Content or "") ~= "",
        LayoutOrder = 2,
        Parent = box,
    }), { TextColor3 = "Sub" })
    return {
        Type = "Paragraph",
        Set = function(_, t, c)
            if t ~= nil then
                title.Text = tostring(t)
            end
            if c ~= nil then
                content.Text = tostring(c)
                content.Visible = tostring(c) ~= ""
            end
        end,
    }
end

---------------------------------------------------------------------
-- KeyStatus: tier, time left, expiry, masked key and a copy button
---------------------------------------------------------------------
function Section:KeyStatus(o)
    o = o or {}
    local W = self.Window
    local info = o.Info or W.KeyInfo or SlimeUI.KeyInfo
    if type(info) ~= "table" or type(info.Key) ~= "string" then
        local empty = self:Label(o.EmptyText or "No key info: this script was started without the key system.")
        return { Type = "KeyStatus", Refresh = function() end, TimeLeft = function() return nil end, Label = empty }
    end
    local startedAt = os.time()
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and startedAt + tonumber(info.Remaining)) or nil
    local function mask(k)
        if #k <= 8 then
            return string.rep("•", #k)
        end
        return string.sub(k, 1, 4) .. string.rep("•", math.min(10, #k - 8)) .. string.sub(k, -4)
    end
    local function left(s)
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        if d > 0 then
            return d .. "d " .. h .. "h"
        elseif h > 0 then
            return h .. "h " .. m .. "m"
        end
        return math.max(1, m) .. "m"
    end
    self:Label("Type: " .. (info.Tier == "premium" and "Premium" or "Free"))
    local status = self:Label("Status: Active")
    local leftL = self:Label("Time left: …")
    self:Label("Expires: " .. (expiresAt and os.date("%Y-%m-%d %H:%M", expiresAt) or "Never (lifetime)"))
    if o.ShowKey ~= false then
        self:Label("Key: " .. mask(info.Key))
    end
    local api = { Type = "KeyStatus" }
    function api:TimeLeft()
        return expiresAt and math.max(0, expiresAt - os.time()) or nil
    end
    function api:Refresh()
        local s = api:TimeLeft()
        if not s then
            leftL:Set("Time left: Lifetime")
        elseif s <= 0 then
            status:Set("Status: Expired")
            leftL:Set("Time left: 0m (get a new key to keep playing)")
        else
            status:Set(s <= 3600 and "Status: Expiring soon" or "Status: Active")
            leftL:Set("Time left: " .. left(s))
        end
    end
    if o.CopyButton ~= false then
        self:Button({
            Name = "Copy Key",
            Description = "Copy your key to the clipboard",
            ButtonText = "Copy",
            ButtonIcon = "copy",
            Callback = function()
                local ok = type(setclipboard) == "function" and pcall(setclipboard, info.Key)
                W:Notify({ Title = o.Title or W.Title, Content = ok and "Key copied to clipboard!" or "Could not copy the key.", Ok = ok == true, Duration = 3 })
            end,
        })
    end
    api:Refresh()
    task.spawn(function()
        while W.Gui and W.Gui.Parent do
            task.wait(30)
            pcall(api.Refresh, api)
        end
    end)
    return api
end

for _, n in ipairs(ElementNames) do
    Section["Add" .. n] = Section[n]
end
Section.Textbox = Section.Input
Section.AddTextbox = Section.Input

-- >>> Island.lua
---------------------------------------------------------------------
-- Island (top pill), its feature panel, notifications and the sidebar key card
---------------------------------------------------------------------

-- "23 days left" / "5h 12m left" / "Lifetime" / "Expired", plus how full the meter is (0..1)
function UI.KeyLeft(info)
    local premium = info.Tier == "premium"
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and (info._t0 or os.time()) + tonumber(info.Remaining)) or nil
    if not expiresAt then
        return 1, "Lifetime", premium
    end
    local rem = expiresAt - os.time()
    if rem <= 0 then
        return 0, "Expired", premium
    end
    local d, h, m = math.floor(rem / 86400), math.floor(rem % 86400 / 3600), math.floor(rem % 3600 / 60)
    local text
    if d > 0 then
        text = d .. (d == 1 and " day left" or " days left")
    elseif h > 0 then
        text = string.format("%dh %dm left", h, m)
    else
        text = string.format("%dm left", math.max(1, m))
    end
    return math.clamp(rem / (premium and 30 * 86400 or 72 * 3600), 0.08, 1), text, premium, rem
end

---------------------------------------------------------------------
-- Sidebar access summary.
-- Without key info, show the player.
---------------------------------------------------------------------
function UI.KeyCard(side, W)
    local S = W.S
    local info = W.KeyInfo
    if type(info) == "table" then
        info._t0 = info._t0 or os.time()
    end
    local card = UI.Card(side, {
        Name = "KeyCard",
        Size = UDim2.new(1, -28, 0, type(info) == "table" and 57 or 66),
        Fill = "Plate",
        Brackets = false,
        Clip = true,
        Shape = "cf",
    })
    card.AnchorPoint = Vector2.new(0, 1)
    card.Position = UDim2.new(0, 14, 1, -14)
    card.ZIndex = 3
    if type(info) ~= "table" then
        -- the player: avatar, display name, @name
        local av = New("ImageLabel", {
            Name = "Avatar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(40, 40),
            BackgroundTransparency = 0,
            ZIndex = 4,
            Parent = card,
        }, { Corner(2) })
        Bind(av, { BackgroundColor3 = "Control" })
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and av.Parent then
                av.Image = img
            end
        end)
        Bind(Text({
            Position = UDim2.fromOffset(62, 20),
            Size = UDim2.new(1, -70, 0, 18),
            Text = LocalPlayer.DisplayName,
            TextSize = 14,
            FontFace = F(W_BOLD),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = card,
        }), { TextColor3 = "Text" })
        Bind(Text({
            Position = UDim2.fromOffset(62, 40),
            Size = UDim2.new(1, -70, 0, 14),
            Text = "@" .. LocalPlayer.Name,
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 4,
            Parent = card,
        }), { TextColor3 = "Sub" })
        return card
    end

    local head = New("Frame", {
        Position = UDim2.fromOffset(14, 11),
        Size = UDim2.new(1, -28, 0, 14),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = card,
    })
    local crown = Icon("crown", { Size = UDim2.fromOffset(13, 13), ZIndex = 4, Parent = head })
    local tierL = Text({
        Position = UDim2.fromOffset(19, 0),
        Size = UDim2.new(1, -19, 1, 0),
        Text = "",
        TextSize = 11,
        FontFace = S.Title,
        ZIndex = 4,
        Parent = head,
    })
    local left = Bind(Text({
        Name = "Remaining", Position = UDim2.fromOffset(33, 29),
        Size = UDim2.new(1, -38, 0, 16), TextSize = 12,
        FontFace = F(W_MED), ZIndex = 4, Parent = card,
    }), { TextColor3 = "Sub" })
    local function paint()
        local _, text, premium = UI.KeyLeft(info)
        tierL.Text = premium and "Premium key" or "Free key"
        tierL.TextSize = 13
        tierL.TextColor3 = Theme.T.Text
        crown.ImageColor3 = Theme.T.Sub
        crown.Image = GetIcon(premium and "crown" or "key") or crown.Image
        left.Text = text
    end
    Hook(paint)
    task.spawn(function()
        while card.Parent do
            task.wait(30)
            pcall(paint)
        end
    end)
    return card
end

---------------------------------------------------------------------
-- Island: idle (logo, title, toggle key) and note (notifications). Drag the grip to move it left or right.
---------------------------------------------------------------------
local Island = {}
Island.__index = Island

function UI.Island(W)
    local S = W.S
    local H, NH = 48, 64
    local isl = setmetatable({ W = W, Queue = {}, H = H, NH = NH, Top = 16, Mode = nil, Width = 0, Height = 0, X = 0 }, Island)

    local root = New("Frame", {
        Name = "Island",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, isl.Top),
        Size = UDim2.fromOffset(300, H),
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 45,
        Parent = W.Gui,
    }, { Corner(6) })
    Bind(root, { BackgroundColor3 = "Island" })
    Bind(Stroke(WHITE, 0, 1, root), { Color = "Border" })
    root.UICorner.CornerRadius = UDim.new(0, 16)
    isl.Root = root
    isl.Scale = New("UIScale", { Parent = root })

    local function layer(name)
        return New("CanvasGroup", {
            Name = name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            ZIndex = 46,
            Parent = root,
        })
    end
    isl.Layers = { idle = layer("Idle"), note = layer("Note") }
    local L = isl.Layers

    -- idle: [grip] [logo TITLE | RSHIFT]   (1 px border + 16 px padding on the left, 12 + 10 on the right)
    local grip = New("TextButton", {
        Name = "Grip",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 0.5, 0),
        Size = UDim2.fromOffset(24, 32),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 47,
        Parent = L.idle,
    }, { Corner(2) })
    Bind(grip, { BackgroundColor3 = "Hover" })
    UI.Shape(grip, "cut")
    for r = 0, 2 do
        for c = 0, 1 do
            Bind(New("Frame", {
                Position = UDim2.fromOffset(7 + c * 6, 8 + r * 6),
                Size = UDim2.fromOffset(3, 3),
                BorderSizePixel = 0,
                ZIndex = 48,
                Parent = grip,
            }), { BackgroundColor3 = "Sub" })
        end
    end
    UI.Hover(grip, grip, 1, 0)
    isl.Grip = grip
    local body = New("TextButton", {
        Name = "Open",
        Position = UDim2.fromOffset(41, 0),
        Size = UDim2.new(1, -41 - 11, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 47,
        Parent = L.idle,
    })
    isl.Body = body
    -- an 18 px diamond (25 px box) with a 7 px hole, 8 px in
    isl.Logo = UI.Logo(body, W, UDim2.fromOffset(25, 25), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 17, 0.5, 0), ZIndex = 48, Hole = "Island" })
    isl.IdleTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 36, 0.5, 0),
        Size = UDim2.fromOffset(120, 22),
        Text = W.Title,
        TextSize = 16,
        FontFace = S.TitleItalic,
        ZIndex = 48,
        Parent = body,
    }), { TextColor3 = "Text" })
    isl.Divider = Bind(New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(1, 18),
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = body,
    }), { BackgroundColor3 = "Edge" })
    isl.KeyCap = New("Frame", {
        Name = "Key",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(48, 19),
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = body,
    })
    Bind(isl.KeyCap, { BackgroundColor3 = "Control" })
    isl.KeyText = Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 10,
        FontFace = S.MonoBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 49,
        Parent = isl.KeyCap,
    }), { TextColor3 = "Label" })

    -- dashed rail across the screen, shown while dragging
    isl.Rail = New("ImageLabel", {
        Name = "IslandRail",
        Position = UDim2.new(0, 40, 0, isl.Top + H / 2 - 1),
        Size = UDim2.new(1, -80, 0, 1),
        BackgroundTransparency = 1,
        Image = UI.DashImage() or "",
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(14, 1),
        ImageTransparency = 1,
        Visible = false,
        ZIndex = 43,
        Parent = W.Gui,
    })
    Bind(isl.Rail, { ImageColor3 = "A" })

    -- note: icon tile, title, text and a draining bar
    isl.NoteScale = New("UIScale", { Parent = L.note })
    -- a solid accent tile; done notes get a drawn check, others an icon
    isl.NoteIcon = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(3) })
    UI.Shape(isl.NoteIcon, "cut")
    isl.NoteGlyph = Icon("check", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(17, 17),
        Visible = false,
        ZIndex = 48,
        Parent = isl.NoteIcon,
    })
    isl.NoteCheck, isl.NoteCheckColor = UI.CheckMark(isl.NoteIcon, { Size = 20, Thickness = 2.6, ZIndex = 48 })
    isl.NoteX = 63
    isl.NoteTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(isl.NoteX, 13),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 20),
        Text = "",
        TextSize = 15,
        FontFace = F(W_BOLD),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Text" })
    isl.NoteSub = Bind(Text({
        Name = "Content",
        Position = UDim2.fromOffset(isl.NoteX, 35),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 16),
        Text = "",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Label" })
    local drainTrack = New("Frame", {
        Name = "Drain",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = UDim2.fromOffset(52, 4),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.note,
    })
    Bind(drainTrack, { BackgroundColor3 = "Track" })
    isl.Drain = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = drainTrack,
    })
    AccentGradient(isl.Drain, 0)
    Hook(function()
        isl:_paintNote()
    end)

    -- open / close the hub
    W:_on(body.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)
    -- clicking a notification also opens the hub
    local noteHit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 50, Parent = L.note })
    W:_on(noteHit.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)

    -- drag left / right by the grip; near the middle it snaps back to the centre
    W:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        isl._drag = { sx = input.Position.X, x0 = isl.X }
        isl:_dragLook(true)
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                isl._drag = nil
                isl:_dragLook(false)
                if math.abs(isl.X) < 24 then
                    isl:SetX(0, true)
                end
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if isl._drag and IsMove(input) then
            isl:SetX(isl._drag.x0 + (input.Position.X - isl._drag.sx), false)
        end
    end)

    task.spawn(function()
        while root.Parent do
            task.wait(0.25)
            if root.Visible then
                pcall(isl.Refresh, isl)
            end
        end
    end)
    return isl
end

-- while dragging: a wider glow and a dashed rail across the screen
function Island:_dragLook(on)
    if self.DragGlow then
        Tween(self.DragGlow, 0.2, { ImageTransparency = on and 0.6 or 1 })
    end
    if self.Glow then
        Tween(self.Glow, 0.2, { ImageTransparency = on and 1 or 0.6 })
    end
    local rail = self.Rail
    if on then
        rail.Visible = true
    end
    Tween(rail, 0.2, { ImageTransparency = on and 0.4 or 1 })
    if not on then
        task.delay(0.21, function()
            if not self._drag then
                rail.Visible = false
            end
        end)
    end
end

-- horizontal offset from the centre, kept on screen
function Island:SetX(x, animated)
    local vp = self.W.Gui.AbsoluteSize
    local limit = math.max(0, vp.X / 2 - self.Root.Size.X.Offset / 2 - 12)
    self.X = math.clamp(x, -limit, limit)
    local pos = UDim2.new(0.5, self.X, 0, self.Top)
    if animated then
        Tween(self.Root, 0.35, { Position = pos }, Enum.EasingStyle.Quint)
    else
        self.Root.Position = pos
    end
end

function Island:_paintNote()
    local T = Theme.T
    local o = self.Note
    local kind = o and o.Kind
    local check = false
    if kind == "Error" or kind == "Warning" then
        self.NoteIcon.BackgroundColor3 = kind == "Error" and RED or AMBER
        self.NoteGlyph.ImageColor3 = kind == "Error" and WHITE or T.YellowInk
    elseif o and o.Ok == false then
        self.NoteIcon.BackgroundColor3 = T.Control
        self.NoteGlyph.ImageColor3 = T.Label
    else
        self.NoteIcon.BackgroundColor3 = T.A
        self.NoteGlyph.ImageColor3 = T.Ink
        self.NoteCheckColor(T.Ink)
        check = not (o and o.Icon and o.Icon ~= "check" and GetIcon(o.Icon))
    end
    self.NoteCheck.Visible = check
    self.NoteGlyph.Visible = not check
end

function Island:_want()
    if self.Note then
        return "note"
    end
    return "idle"
end

function Island:Refresh(force)
    local W = self.W

    -- idle: [grip] [logo TITLE | RSHIFT]; x is measured inside the body (which starts at 41)
    local title = W.Title
    if self.IdleTitle:GetAttribute("PlainText") ~= title then
        Track(self.IdleTitle, title)
    end
    local tw = TextWidth(title, 16, "title", 0.05)
    self.IdleTitle.Size = UDim2.fromOffset(tw + 4, 22)
    local x = 36 + tw + 10
    self.Divider.Position = UDim2.new(0, x, 0.5, 0)
    local key = UI.KeyShort(W.ToggleKey)
    self.KeyText.Text = key
    self.KeyCap.Visible = key ~= ""
    self.Divider.Visible = key ~= ""
    if key ~= "" then
        x += 11
        local kw = TextWidth(key, 10, "mono") + 12
        self.KeyCap.Size = UDim2.fromOffset(kw, 19)
        self.KeyCap.Position = UDim2.new(0, x, 0.5, 0)
        x += kw
    else
        x -= 10
    end
    local idleW = 41 + x + 12 + 11

    local mode = self:_want()
    if mode ~= self.Mode or force then
        self.Mode = mode
        for name, l in pairs(self.Layers) do
            l.Visible = true
            if name == mode then
                task.delay(0.06, function()
                    if self.Mode == name then
                        Tween(l, 0.3, { GroupTransparency = 0 })
                    end
                end)
            else
                Tween(l, 0.15, { GroupTransparency = 1 })
                task.delay(0.16, function()
                    if self.Mode ~= name then
                        l.Visible = false
                    end
                end)
            end
        end
        if mode == "note" then
            self.NoteScale.Scale = 0.92
            Tween(self.NoteScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    local w, h
    if mode == "note" then
        w, h = self.NoteW or 392, self.NH
    else
        w, h = idleW, self.H
    end
    if w ~= self.Width or h ~= self.Height then
        self.Width, self.Height = w, h
        Tween(self.Root, 0.45, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Quint)
        task.delay(0.46, function()
            if not self._drag then
                self:SetX(self.X, true)
            end
        end)
    end
end

function Island:_next()
    local o = table.remove(self.Queue, 1)
    if not o then
        self.Note = nil
        self:Refresh()
        return
    end
    self.Note = o
    local token = {}
    self._tok = token
    self.NoteTitle.Text = o.Title or self.W.Title
    self.NoteSub.Text = o.Content or ""
    local glyph = (o.Icon and GetIcon(o.Icon))
        or (o.Kind == "Error" and GetIcon("x"))
        or (o.Kind == "Warning" and GetIcon("alert-triangle"))
        or (o.Ok == false and GetIcon("minus"))
        or GetIcon("check")
    self.NoteGlyph.Image = glyph or ""
    self:_paintNote()
    local tw = math.max(TextWidth(self.NoteTitle.Text, 15, "bold"), TextWidth(self.NoteSub.Text, 11, "mono"))
    self.NoteW = math.clamp(self.NoteX + tw + 16 + 52 + 17, 392, 560)
    local dur = math.clamp(tonumber(o.Duration) or 2.6, 1.2, 10)
    if #self.Queue > 0 then
        dur = math.min(dur, 1.6)
    end
    self.Drain.Size = UDim2.fromScale(1, 1)
    Tween(self.Drain, dur, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    self:Refresh()
    task.delay(dur, function()
        if self._tok == token then
            self:_next()
        end
    end)
end

-- o = { Title, Content, Ok, Kind = "Error" | "Warning", Icon, Duration }
function Island:Notify(o)
    table.insert(self.Queue, o)
    while #self.Queue > 4 do
        table.remove(self.Queue, 1)
    end
    if not self.Root.Visible then
        return -- shown once the island appears
    end
    if not self.Note then
        self:_next()
    elseif #self.Queue == 1 then
        local token = {}
        self._tok = token
        task.delay(0.9, function()
            if self._tok == token then
                self:_next()
            end
        end)
    end
end

-- First appearance: extends from a thin line
function Island:Bud()
    local root = self.Root
    root.Visible = true
    self:Refresh(true)
    root.Size = UDim2.fromOffset(self.Width * 0.06, 2)
    Tween(root, 0.5, { Size = UDim2.fromOffset(self.Width, self.Height) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    if #self.Queue > 0 and not self.Note then
        task.delay(0.6, function()
            if not self.Note then
                self:_next()
            end
        end)
    end
end

-- Taking in / giving back the window
function Island:Gulp()
    if not self.Root.Visible then
        return
    end
    Tween(self.Scale, 0.14, { Scale = 1.08 }, Enum.EasingStyle.Quad)
    task.delay(0.14, function()
        Tween(self.Scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
end

---------------------------------------------------------------------
-- Notifications: through the island, or a toast when the island is off
---------------------------------------------------------------------
function Window:Notify(a, b, c)
    local o = type(a) == "table" and a or { Title = a, Content = b, Duration = c }
    local n = {
        Title = o.Title or self.Title,
        Content = o.Content or o.Text,
        Ok = o.Ok,
        Kind = (o.Type == "Error" or o.Type == "Warning") and o.Type or nil,
        Icon = o.Icon,
        Duration = o.Duration,
    }
    if self.Island then
        self.Island:Notify(n)
        return
    end
    -- toast in the top right
    local S, T = self.S, Theme.T
    self._toasts = self._toasts or New("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 16),
        Size = UDim2.new(0, 340, 1, -32),
        BackgroundTransparency = 1,
        Parent = self.Gui,
    }, { List(10) })
    local toast = UI.Card(self._toasts, { Height = 64, Fill = "Card" })
    toast.LayoutOrder = -os.clock() * 1000
    local sc = New("UIScale", { Scale = 0.9, Parent = toast })
    Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
    Text({ Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), Text = n.Title, TextColor3 = T.Text, TextSize = 15, FontFace = F(W_BOLD), TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    Text({ Position = UDim2.fromOffset(16, 34), Size = UDim2.new(1, -32, 0, 16), Text = n.Content or "", TextColor3 = T.Label, TextSize = 12, FontFace = S.Mono, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    task.delay(math.clamp(tonumber(n.Duration) or 3, 1, 10), function()
        Tween(sc, 0.25, { Scale = 0.9 })
        Tween(toast, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.26, function()
            toast:Destroy()
        end)
    end)
end

-- A feature toggle was flipped by the user: say so in the island
function Window:_feature(tab, o, on)
    if tab.IsSettings then
        return
    end
    if self._log then
        self._log:Log((o.Name or "Feature") .. (on and " enabled" or " disabled"))
    end
    if not self.Island or self.IslandNotify == false then
        return
    end
    self.Island:Notify({
        Title = (o.Name or "Feature") .. (on and " on" or " off"),
        Content = on and (o.Description or "Running") or "Stopped",
        Ok = on,
        Duration = 2.6,
    })
end

-- >>> Widgets.lua
---------------------------------------------------------------------
-- Widgets: columns, status tiles, "Turned on", "What's new", Task (kept, draws nothing),
-- session chart, counters, session goal, activity log, places and Discord.
-- Every widget can go in a tab or in a column: Tab:Columns(2) returns columns
-- that take the same calls as a tab. Columns stack when the window is compact.
---------------------------------------------------------------------

-- local left, right = Tab:Columns(2)
-- Widths can be weighted: Tab:Columns({ 1.35, 1 }) makes the left column 1.35 times as wide.
-- o = { Gap = 14 }
function Tab:Columns(n, o)
    o = o or {}
    local weights
    if type(n) == "table" then
        weights = {}
        for _, v in ipairs(n) do
            table.insert(weights, math.max(0.05, tonumber(v) or 1))
        end
        n = math.max(1, #weights)
    else
        n = math.max(1, math.floor(tonumber(n) or 2))
    end
    local sum = 0
    for i = 1, n do
        sum += weights and weights[i] or 1
    end
    local W = self.Window
    local gap = tonumber(o.Gap) or 14
    local function width(i)
        local f = (weights and weights[i] or 1) / sum
        return UDim2.new(f, -math.ceil(gap * (n - 1) * f), 0, 0)
    end
    local row = New("Frame", {
        Name = "Columns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local layout = New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, gap),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = row,
    })
    local frames, cols = {}, {}
    for i = 1, n do
        local f = New("Frame", {
            Name = "Column" .. i,
            Size = width(i),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = i,
            Parent = row,
        }, { List(gap) })
        frames[i] = f
        cols[i] = setmetatable({ Tab = self, Frame = f }, {
            __index = function(_, k)
                local fn = Tab[k]
                if type(fn) ~= "function" then
                    return nil
                end
                return function(col, ...)
                    local tab = col.Tab
                    local oldCol, oldSec = tab._column, tab._section
                    tab._column, tab._section = col.Frame, rawget(col, "_section")
                    local res = table.pack(pcall(fn, tab, ...))
                    rawset(col, "_section", tab._section)
                    tab._column, tab._section = oldCol, oldSec
                    if not res[1] then
                        error(res[2], 2)
                    end
                    return table.unpack(res, 2, res.n)
                end
            end,
        })
    end
    local entry = { Frame = row, Stacked = false }
    function entry.Apply(compact)
        local stack = compact == true and n > 1
        entry.Stacked = stack
        layout.FillDirection = stack and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
        for i, f in ipairs(frames) do
            f.Size = stack and UDim2.new(1, 0, 0, 0) or width(i)
        end
    end
    entry.Apply(W.Compact)
    table.insert(W._columns, entry)
    return table.unpack(cols)
end

---------------------------------------------------------------------
-- Status tiles: name + diamond, a big number with its unit, 8 cells.
-- No items: FPS, Ping, Key and Executor, kept up to date.
-- Tab:Stats({ { Name = "Coins", Value = "1.2M", Unit = "", Bar = 0.6, Color = "B" } }) -> api:Set(name, props)
---------------------------------------------------------------------
function Tab:Stats(items)
    local S, W = Theme.Style, self.Window
    local auto = items == nil
    if auto then
        items = {
            { Name = "FPS", Value = "60", Color = "A" },
            { Name = "Ping", Value = "0", Unit = "ms", Color = "B" },
            { Name = "Key", Value = "-", Color = "Yellow" },
            { Name = "Executor", Value = "-", Color = "A" },
        }
    end
    local n = #items
    local h = 92
    local holder = New("Frame", {
        Name = "Stats",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local statsGrid = New("UIGridLayout", {
        CellPadding = UDim2.fromOffset(12, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local function layoutStats()
        local width = W.Base.X - (W.Compact and 60 or W.S.SideW) - 44
        local cols = math.max(1, math.min(n, math.floor((width + 12) / 148)))
        local rows = math.ceil(n / cols)
        statsGrid.CellSize = UDim2.new(1 / cols, -math.ceil(12 * (cols - 1) / cols), 0, h)
        holder.Size = UDim2.new(1, 0, 0, math.max(0, rows * (h + 12) - 12))
    end
    table.insert(W._columns, { Apply = layoutStats })
    layoutStats()
    local tiles = {}
    for i, it in ipairs(items) do
        local tile = UI.Card(holder, { Name = "Tile", LayoutOrder = i, Radius = S.R.Tile })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(14, 13),
            Size = UDim2.new(1, -44, 0, 14),
            Text = string.upper(it.Name or ""),
            TextSize = 11,
            FontFace = S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Label" })
        local value = Bind(Text({
            Name = "Value",
            Position = UDim2.fromOffset(14, 32),
            Size = UDim2.new(1, -28, 0, 30),
            Text = tostring(it.Value or ""),
            TextSize = 28,
            FontFace = S.TitleItalic,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Text" })
        local unit = Bind(Text({
            Name = "Unit",
            Position = UDim2.fromOffset(14, 44),
            Size = UDim2.fromOffset(60, 14),
            Text = it.Unit or "",
            TextSize = 12,
            FontFace = S.MonoBold,
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local _, cells = UI.Cells(tile, 8, nil, nil, 2, { Name = "Bar", Position = UDim2.new(0, 14, 1, -20), Size = UDim2.new(1, -26, 0, 7) })
        local t = { Frame = tile, Item = it, Value = value, Unit = unit, Cells = cells }
        function t.paint()
            local T = Theme.T
            local key = t.Item.Color or "A"
            local col = typeof(key) == "Color3" and key or T[key] or T.A
            if t.Item.Good == false then
                col = T.DangerText
            end
            UI.PaintCells(cells, tonumber(t.Item.Bar) or 0, col, T.Track)
            local css = #value.Text > 6 and 21 or 28
            value.TextSize = Fonts.Px(css, value.FontFace)
            value.Position = UDim2.fromOffset(14, #value.Text > 6 and 36 or 32)
            local w = TextWidth(value.Text, css, "title")
            unit.Position = UDim2.fromOffset(14 + w + 5, 46)
        end
        Hook(t.paint)
        tiles[i] = t
        tiles[it.Name or i] = t
    end
    local api = { Tiles = tiles }
    function api:Set(which, props)
        local t = tiles[which]
        if not t then
            return
        end
        for k, v in pairs(props) do
            t.Item[k] = v
        end
        if props.Value ~= nil then
            t.Value.Text = tostring(props.Value)
        end
        if props.Unit ~= nil then
            t.Unit.Text = tostring(props.Unit)
        end
        t.paint()
    end
    if auto then
        task.spawn(function()
            local frames, last = 0, os.clock()
            local conn = RunService.Heartbeat:Connect(function()
                frames += 1
            end)
            local exec
            pcall(function()
                if identifyexecutor then
                    exec = tostring((identifyexecutor()))
                end
            end)
            while holder.Parent do
                task.wait(1)
                local now = os.clock()
                local fps = math.floor(frames / math.max(0.001, now - last) + 0.5)
                frames, last = 0, now
                api:Set("FPS", { Value = tostring(fps), Bar = fps / 60, Good = fps >= 30, Sub = fps >= 55 and "Smooth" or "A bit slow" })
                local ping
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                end)
                if ping then
                    api:Set("Ping", { Value = tostring(ping), Bar = math.clamp(1 - ping / 150, 0.125, 1), Good = ping < 250, Sub = ping < 120 and "Stable" or "High" })
                end
                local info = W.KeyInfo
                if type(info) == "table" then
                    local frac, _, premium, rem = UI.KeyLeft(info)
                    local val, u = "Lifetime", ""
                    if rem then
                        if rem >= 86400 then
                            val, u = tostring(math.floor(rem / 86400)), "days"
                        elseif rem >= 3600 then
                            val, u = tostring(math.floor(rem / 3600)), "hours"
                        else
                            val, u = tostring(math.floor(rem / 60)), "min"
                        end
                    end
                    api:Set("Key", { Value = val, Unit = u, Bar = frac, Good = frac > 0.05, Sub = premium and "Premium" or "Free" })
                else
                    api:Set("Key", { Value = "None", Unit = "", Bar = 0, Sub = "No key system" })
                end
                api:Set("Executor", { Value = exec or "Unknown", Bar = exec and 1 or 0.25, Sub = exec or "Unknown" })
            end
            conn:Disconnect()
        end)
    end
    return api
end

---------------------------------------------------------------------
-- "Turned on": every feature that is on right now, with the tab it lives in.
-- Tab:TurnedOn({ Max = 6 }). The header button jumps to the tab with the most features on.
---------------------------------------------------------------------
function Tab:TurnedOn(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local max = o.Max or 6
    local card = UI.Card(self:_host(), { Name = "TurnedOn", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_next() })
    List(0).Parent = card
    local head = New("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 0, Parent = card })
    Bind(Text({ Name = "Title", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -172, 1, 0), Text = string.upper(o.Title or "Turned on"), TextSize = 13, FontFace = S.Title, Parent = head }), { TextColor3 = "Heading" })
    local jump = New("TextButton", {
        Name = "Open",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        Parent = head,
    }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
    Bind(jump, { BackgroundColor3 = "Chip" })
    UI.Shape(jump, "cut")
    local jumpText = Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "", TextSize = 11, FontFace = S.Title, Parent = jump }), { TextColor3 = "AText" })
    UI.Press(jump)
    UI.HoverColor(jump, jump, "Chip", "Hover")
    local api = { Rows = {} }
    local target
    W:_on(jump.MouseButton1Click, function()
        if target then
            W:SelectTab(target)
        end
    end)
    local function row(i, t)
        local r = New("Frame", { Name = "Item", Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, LayoutOrder = i, Parent = card })
        Bind(New("Frame", { Name = "Sep", Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = r }), { BackgroundColor3 = "RowLine" })
        Bind(Text({ Name = "Num", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 22, 1, 0), Text = string.format("%02d", i), TextSize = 11, FontFace = S.MonoBold, Parent = r }), { TextColor3 = "AText" })
        local o2 = t.Opts or {}
        local hasDesc = o2.Description and o2.Description ~= ""
        -- the text takes the room left of the tab chip (12 px gap), as the mockup's flex row
        local tabName = string.upper(t.Tab.Name or "")
        local reserve = 46 + 12 + 20 + math.ceil(TextWidth(tabName, 10, "title", 0.12)) + 16
        Bind(Text({ Name = "Name", Position = UDim2.fromOffset(46, hasDesc and 11 or 0), Size = UDim2.new(1, -reserve, 0, hasDesc and 17 or 54), Text = o2.Name or t.Api.Name or "Feature", TextSize = 14, FontFace = F(W_BOLD), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }), { TextColor3 = "Text" })
        if hasDesc then
            Bind(Text({ Name = "Desc", Position = UDim2.fromOffset(46, 29), Size = UDim2.new(1, -reserve, 0, 15), Text = o2.Description, TextSize = 12.5, FontFace = F(W_MED), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r }), { TextColor3 = "Sub" })
        end
        local chip = New("Frame", { Name = "Tab", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, Parent = r }, { Corner(S.R.Chip), Pad(0, 10, 0, 10) })
        UI.Shape(chip, "para")
        Bind(chip, { BackgroundColor3 = "Chip" })
        Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = tabName, TextSize = 10, FontFace = S.Title, Parent = chip }), { TextColor3 = "Label" })
        return r
    end
    function api:Refresh()
        for _, r in ipairs(self.Rows) do
            r:Destroy()
        end
        table.clear(self.Rows)
        local on, perTab = {}, {}
        for _, t in ipairs(W._toggles) do
            if t.Api.Value and not t.Sub and not t.Tab.IsSettings then
                table.insert(on, t)
                perTab[t.Tab] = (perTab[t.Tab] or 0) + 1
            end
        end
        target = nil
        local best = 0
        for tab, c in pairs(perTab) do
            if c > best or (c == best and target and tab.Order < target.Order) then
                target, best = tab, c
            end
        end
        jump.Visible = target ~= nil
        Track(jumpText, target and ("OPEN " .. string.upper(target.Name) .. " →") or "")
        for i, t in ipairs(on) do
            if i > max then
                break
            end
            table.insert(self.Rows, row(i, t))
        end
        if #on == 0 or #on > max then
            local r = New("Frame", { Name = "Empty", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 99, Parent = card })
            Bind(New("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = r }), { BackgroundColor3 = "RowLine" })
            Bind(Text({ Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), Text = #on == 0 and (o.Empty or "Nothing is turned on yet") or ("+" .. (#on - max) .. " more"), TextSize = 12, FontFace = S.Mono, Parent = r }), { TextColor3 = "Sub" })
            table.insert(self.Rows, r)
        end
        self.Count = #on
    end
    W._countHooks = W._countHooks or {}
    table.insert(W._countHooks, function()
        if card.Parent then
            api:Refresh()
        end
    end)
    task.defer(function()
        api:Refresh()
    end)
    return api
end

---------------------------------------------------------------------
-- "What's new": Tab:Changelog({ Version = "V2.4", Items = { "+ Auto Rebirth", "~ Auto Sell keeps Epic items" } })
-- A leading + is new, ~ is changed, - is removed.
---------------------------------------------------------------------
function Tab:Changelog(o)
    o = o or {}
    local S = Theme.Style
    local items = o.Items or {}
    local card = UI.Card(self:_host(), { Name = "Changelog", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_next() })
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
    Pad(14, 16, 15, 16).Parent = card
    -- head: 19 px of content plus 4, so the 6 px list gap makes the 10 px space before the items
    local head = New("Frame", { Name = "Head", Size = UDim2.new(1, 0, 0, 23), BackgroundTransparency = 1, LayoutOrder = 0, Parent = card })
    Bind(Text({ Name = "Title", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -72, 0, 19), Text = string.upper(o.Title or "What's new"), TextSize = 13, FontFace = S.Title, Parent = head }), { TextColor3 = "Heading" })
    if o.Version then
        local chip = New("Frame", { Name = "Version", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(0, 19), AutomaticSize = Enum.AutomaticSize.X, Parent = head }, { Corner(S.R.Chip), Pad(0, 10, 0, 10) })
        UI.Shape(chip, "para")
        Bind(chip, { BackgroundColor3 = "Yellow" })
        Bind(Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = string.upper(tostring(o.Version)), TextSize = 11, FontFace = S.MonoBold, Parent = chip }), { TextColor3 = "YellowInk" })
    end
    local marks = { ["+"] = "AText", ["~"] = "Yellow", ["-"] = "DangerText" }
    for i, line in ipairs(items) do
        line = tostring(line)
        local mark, rest = string.match(line, "^%s*([%+~%-])%s*(.*)$")
        mark = mark or "+"
        rest = rest or line
        local r = New("Frame", { Name = "Item", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i + 1, Parent = card })
        Bind(Text({ Name = "Mark", Size = UDim2.fromOffset(14, 16), Text = mark, TextSize = 13, FontFace = F(W_BOLD), Parent = r }), { TextColor3 = marks[mark] })
        Bind(Text({ Name = "Text", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, Text = rest, TextSize = 13, FontFace = F(W_MED), TextWrapped = true, Parent = r }), { TextColor3 = "Body" })
    end
    return card
end

---------------------------------------------------------------------
-- Task: nothing is drawn any more (the island has no live view). Kept so scripts that call
-- Tab:Task({ Title, Steps }) and its api (SetStep, SetText, SetProgress, SetRunning, SetPaused, Done) still run.
-- Done() still counts for the Session chart.
---------------------------------------------------------------------
function Tab:Task(o)
    o = o or {}
    local W = self.Window
    local api = { Title = o.Title or self.Name, Steps = o.Steps or {}, Step = 1, Progress = 0, Running = true, Paused = false, Cycles = 0, Text = o.Text or "" }
    function api:SetStep(i, newText)
        self.Step = math.max(1, tonumber(i) or 1)
        if newText then
            self.Text = tostring(newText)
        end
    end
    function api:SetText(t)
        self.Text = tostring(t or "")
    end
    function api:SetProgress(p)
        self.Progress = math.clamp(tonumber(p) or 0, 0, 1)
    end
    function api:SetRunning(on)
        self.Running = on and true or false
        if not self.Running then
            self.Paused = false
            self.Progress = 0
        end
    end
    function api:SetPaused(on)
        self.Paused = on and true or false
    end
    function api:Done()
        self.Cycles += 1
        W._activity += 1
    end
    return api
end

---------------------------------------------------------------------
-- Session: time in the game + an activity chart. api:Push(0..100), api:SetNote(text)
---------------------------------------------------------------------
function Tab:Session(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local h = o.Height or 138
    local card = UI.Card(self:_host(), { Name = "Session", Height = h, LayoutOrder = self:_next(), Clip = true })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(18, 15),
        Size = UDim2.new(1, -36, 0, 16),
        Text = string.upper(o.Title or "Session"),
        TextSize = 12,
        FontFace = S.Title,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local note = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 15),
        Size = UDim2.fromOffset(220, 16),
        Text = o.Note or ((#Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players")),
        TextSize = 11,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    }), { TextColor3 = "Faint" })
    local clock = Bind(Text({
        Name = "Clock",
        Position = UDim2.fromOffset(18, 37),
        Size = UDim2.new(1, -36, 0, 40),
        Text = "00:00:00",
        TextSize = 34,
        FontFace = S.Mono,
        Parent = card,
    }), { TextColor3 = "Text" })
    -- activity as rounded bars (a smooth line can't be drawn cleanly with frames)
    local CH = 52
    local chart = New("Frame", {
        Name = "Chart",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -36, 0, CH),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local N = 24
    local values = {}
    for i = 1, N do
        values[i] = (o.Values and tonumber(o.Values[i])) or 6
    end
    local bars = {}
    for i = 1, N do
        bars[i] = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / N, 0, 1, 0),
            Size = UDim2.new(1 / N, -4, 0, 4),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = chart,
        }, { Corner(2), New("UIGradient", { Rotation = 90 }) })
    end
    local api = { Values = values }
    local function render(animated)
        local T = Theme.T
        for i, b in ipairs(bars) do
            local h = math.max(4, math.clamp(values[i], 0, 100) / 100 * CH)
            local col = T.A:Lerp(T.B, (i - 1) / (N - 1))
            b.UIGradient.Color = ColorSequence.new(col, col:Lerp(T.Card, 0.35))
            b.BackgroundTransparency = i == N and 0 or (0.15 + 0.5 * (1 - i / N))
            local size = UDim2.new(1 / N, -4, 0, h)
            if animated then
                Tween(b, 0.5, { Size = size }, Enum.EasingStyle.Back)
            else
                b.Size = size
            end
        end
    end
    function api:Push(v)
        table.remove(values, 1)
        table.insert(values, math.clamp(tonumber(v) or 0, 0, 100))
        render(true)
    end
    function api:SetNote(t)
        note.Text = tostring(t)
    end
    Hook(function()
        render(false)
    end)
    task.spawn(function()
        local tick = 0
        while card.Parent do
            -- time() is how long this client has been in the game; o.Start = an os.time() to count from instead
            local e = o.Start and math.max(0, math.floor(os.time() - o.Start)) or math.floor(time())
            clock.Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60)
            tick += 1
            if not o.Note and tick % 5 == 0 then
                note.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players"
            end
            if o.Auto ~= false and tick % 3 == 0 then
                local ev = W._activity
                W._activity = 0
                local running = W:_runningCount()
                local level = 8 + running * 9 + ev * 14
                if running > 0 then
                    level += math.random(-4, 4)
                end
                api:Push(math.clamp(level, 3, 96))
            end
            task.wait(1)
        end
    end)
    return api
end

---------------------------------------------------------------------
-- Counters side by side: Tab:Counters({ { Name = "Tasks done" }, { Name = "Money earned", Format = "short" } })
-- returns apis: api:Set(v), api:Add(n), api.Value. The rate line works itself out.
---------------------------------------------------------------------
function Tab:Counters(list)
    list = list or {}
    local S, W = Theme.Style, self.Window
    local h = list.Height or 138
    local n = math.max(1, #list)
    local holder = New("Frame", {
        Name = "Counters",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local apis = {}
    for i, it in ipairs(list) do
        local card = UI.Card(holder, { Name = "Counter", LayoutOrder = i })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(16, 15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = string.upper(it.Name or ""),
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Sub" })
        local value = Bind(Text({
            Name = "Value",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 4),
            Size = UDim2.new(1, -24, 0, 40),
            Text = "0",
            TextSize = 30,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Text" })
        local vs = New("UIScale", { Parent = value })
        local rate = Text({
            Name = "Rate",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 16, 1, -15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = "",
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })
        local api = { Value = tonumber(it.Value) or 0, Name = it.Name, _hist = {} }
        local function rateText()
            local now = os.clock()
            local hist = api._hist
            while #hist > 1 and now - hist[1][1] > 60 do
                table.remove(hist, 1)
            end
            local first = hist[1]
            if not first or now - first[1] < 4 then
                return it.Hint or ("WAITING"), false
            end
            local per = (api.Value - first[2]) / (now - first[1]) * 60
            if per <= 0 then
                return "PAUSED", false
            end
            return "+" .. FormatNumber(per, "short") .. (" / min"), true
        end
        local function paintRate()
            local text, good = rateText()
            rate.Text = text
            rate.TextColor3 = good and Theme.T.AText or (Theme.T.Faint)
        end
        local function show(pop)
            if type(it.Format) == "function" then
                value.Text = tostring(it.Format(api.Value))
            else
                value.Text = FormatNumber(api.Value, it.Format)
            end
            if pop then
                vs.Scale = 1.16
                Tween(vs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end
        function api:Set(v)
            v = tonumber(v) or 0
            local changed = v ~= self.Value
            self.Value = v
            table.insert(self._hist, { os.clock(), v })
            show(changed)
            paintRate()
            if changed then
                W._activity += 1
            end
        end
        function api:Add(d)
            self:Set(self.Value + (tonumber(d) or 1))
        end
        table.insert(api._hist, { os.clock(), api.Value })
        Hook(function()
            paintRate()
        end)
        show(false)
        task.spawn(function()
            while card.Parent do
                task.wait(2)
                pcall(paintRate)
            end
        end)
        apis[i] = api
        apis[it.Name or i] = api
    end
    return apis
end

function Tab:Counter(o)
    return self:Counters({ o or {} })[1]
end

---------------------------------------------------------------------
-- Session goal: a ring of 40 ticks.
-- Tab:Goal({ Title = "Finish 10 tasks", Max = 10, Repeat = true }) -> api:Add(1), api:Set(n)
---------------------------------------------------------------------
function Tab:Goal(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local card = UI.Card(self:_host(), { Name = "Goal", Height = o.Height or 108, LayoutOrder = self:_next() })
    local x = 116
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, 24),
        Size = UDim2.new(1, -x - 110, 0, 16),
        Text = string.upper(o.Label or "Session goal"),
        TextSize = 11,
        FontFace = S.Mono,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local title = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(x, 46),
        Size = UDim2.new(1, -x - (18), 0, 22),
        Text = o.Title or "Finish 10 tasks",
        TextSize = 15,
        FontFace = F(W_SEMI),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local noteL = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, 72),
        Size = UDim2.new(1, -x - 18, 0, 16),
        Text = o.Note or "Each game decides what a task is",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local api = { Value = 0, Max = math.max(1, tonumber(o.Max) or 10), Done = 0 }
    local count, cs, fill, ticks
    local ring = New("Frame", {
        Name = "Ring",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(80, 80),
        BackgroundTransparency = 1,
        Parent = card,
    })
    ticks = {}
    for i = 0, 39 do
        local a = i / 40 * math.pi * 2 - math.pi / 2
        local r = 35 / 88 * 80
        ticks[i + 1] = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r),
            Size = UDim2.fromOffset(7, 2),
            Rotation = math.deg(a),
            BackgroundColor3 = Theme.T.Track,
            BorderSizePixel = 0,
            Parent = ring,
        }, { Corner(1) })
    end
    count = Bind(Text({
        Name = "Count",
        Size = UDim2.fromScale(1, 1),
        Text = "0/10",
        TextSize = 15,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = ring,
    }), { TextColor3 = "Text" })
    cs = New("UIScale", { Parent = count })
    local function show(pop)
        local shown = api.Value
        if o.Repeat ~= false then
            shown = api.Value % api.Max
        end
        count.Text = shown .. "/" .. api.Max
        if fill then
            Tween(fill, 0.7, { Size = UDim2.fromScale(math.max(0.08, shown / api.Max), 1) }, Enum.EasingStyle.Back)
        end
        if ticks then
            local lit = math.floor(shown / api.Max * 40 + 0.5)
            for i, t in ipairs(ticks) do
                Tween(t, 0.3, { BackgroundColor3 = i <= lit and Theme.T.A or Theme.T.Track })
            end
        end
        if pop then
            cs.Scale = 1.2
            Tween(cs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    function api:Set(v)
        local before = math.floor(self.Value / self.Max)
        self.Value = math.max(0, tonumber(v) or 0)
        local after = math.floor(self.Value / self.Max)
        show(true)
        W._activity += 1
        if after > before then
            self.Done += after - before
            if W.Island and W.IslandNotify ~= false then
                W.Island:Notify({ Title = "Goal reached", Content = title.Text, Ok = true, Duration = 2.6 })
            end
            if o.Reached then
                task.spawn(o.Reached, self.Done)
            end
        end
    end
    function api:Add(d)
        self:Set(self.Value + (tonumber(d) or 1))
    end
    function api:SetMax(m)
        self.Max = math.max(1, tonumber(m) or self.Max)
        show(false)
    end
    function api:SetTitle(t)
        title.Text = tostring(t)
    end
    Hook(function()
        show(false)
    end)
    return api
end

---------------------------------------------------------------------
-- Activity log: newest line at the bottom, older lines fade out at the top.
-- api:Log(text). Toggles flipped by the user are logged too.
---------------------------------------------------------------------
function Tab:Activity(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local card = UI.Card(self:_host(), { Name = "Activity", Height = o.Height or 128, LayoutOrder = self:_next() })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(1, -32, 0, 14),
        Text = "ACTIVITY",
        TextSize = 12,
        FontFace = S.Title,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local box = New("CanvasGroup", {
        Name = "Lines",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 1, -48),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.45, 0), NSK(1, 0) }), Parent = box })
    local list = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = box,
    }, { List(5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom) })
    local api = { Lines = {} }
    local n = 0
    function api:Log(text)
        n += 1
        local e = math.floor(time())
        local line = New("Frame", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            LayoutOrder = n,
            Parent = list,
        })
        Text({
            Size = UDim2.fromOffset(62, 15),
            Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = Theme.T.Faint,
            Parent = line,
        })
        local t = Text({
            Position = UDim2.fromOffset(68, 0),
            Size = UDim2.new(1, -68, 1, 0),
            Text = tostring(text),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = Theme.T.Label,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = line,
        })
        t.TextTransparency = 1
        t.Position = UDim2.fromOffset(68, 8)
        Tween(t, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(68, 0) })
        table.insert(self.Lines, line)
        while #self.Lines > 8 do
            table.remove(self.Lines, 1):Destroy()
        end
    end
    W._log = W._log or api
    if o.Welcome ~= false then
        api:Log("Session started")
    end
    return api
end

---------------------------------------------------------------------
-- Places (teleport list): compact cards with a GO button.
-- Tab:Places({ Items = { { Name = "Starter Island", Sub = "Lv 1" }, ... }, Current = 1, Callback = function(item, i) end })
---------------------------------------------------------------------
function Tab:Places(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local items = o.Items or {}
    local api = { Current = o.Current or 1, Items = items }
    local cards, mapDots = {}, {}
    local host = self:_host()

    local marker

    local grid = New("Frame", {
        Name = "Places",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = host,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -7, 0, 58),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local function paint()
        local T = Theme.T
        for i, c in ipairs(cards) do
            local here = i == api.Current
            c.BtnText.Text = here and ("HERE") or ("GO")
            if here then
                c.Grad.Enabled = false
                c.Btn.BackgroundColor3 = T.A
                c.Btn.BackgroundTransparency = 0.88
                c.Edge.Color, c.Edge.Transparency = T.A, 0.66
                c.BtnText.TextColor3 = T.AText
            else
                c.Grad.Enabled = false
                c.Btn.BackgroundTransparency = 1
                c.Edge.Color, c.Edge.Transparency = WHITE, 0.9
                c.BtnText.TextColor3 = T.Label
            end
            if c.Here then
                c.Here.Visible = here
            end
        end
        for i, d in ipairs(mapDots) do
            d.BackgroundColor3 = i == api.Current and T.A or T.Track
        end
        if marker and api._spots[api.Current] then
            local m = api._spots[api.Current]
            Tween(marker, 0.6, { Position = UDim2.fromScale(m[1] / 100, m[2] / 100) }, Enum.EasingStyle.Back)
        end
        for i, c in ipairs(cards) do
            c.Btn.Size = UDim2.fromOffset(TextWidth(c.BtnText.Text, 11, "mono") + (22), 28)
        end
    end
    for i, it in ipairs(items) do
        local card = UI.Card(grid, { Name = "Place", LayoutOrder = i, Clip = false })
        local c = {}
        Bind(Text({ Position = UDim2.fromOffset(12, 11), Size = UDim2.new(1, -90, 0, 18), Text = it.Name, TextSize = 14, FontFace = F(W_SEMI), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
        Bind(Text({ Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -90, 0, 14), Text = it.Sub or "", TextSize = 11, FontFace = S.Mono, Parent = card }), { TextColor3 = "Sub" })
        local btn = New("TextButton", {
            Name = "Go",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(52, 28),
            AutoButtonColor = false,
            Text = "",
            Parent = card,
        }, { Corner(S.R.Button) })
        c.Grad = AccentGradient(btn, 0)
        c.Edge = Stroke(WHITE, 1, 1, btn)
        UI.Shape(btn, "cut")
        c.BtnText = Text({ Size = UDim2.fromScale(1, 1), Text = "Go", TextSize = 11, FontFace = S.Mono, TextXAlignment = Enum.TextXAlignment.Center, Parent = btn })
        c.Btn = btn
        UI.Press(btn)
        W:_on(btn.MouseButton1Click, function()
            if api.Current == i then
                return
            end
            api:Set(i)
            if o.Callback then
                task.spawn(o.Callback, it, i)
            end
        end)
        cards[i] = c
    end
    function api:Set(i)
        if type(i) == "string" then
            for k, it in ipairs(items) do
                if it.Name == i then
                    i = k
                end
            end
        end
        self.Current = tonumber(i) or self.Current
        paint()
    end
    Hook(function()
        paint()
    end)
    return api
end

---------------------------------------------------------------------
-- Discord card: "COMMUNITY / Join the Discord", a line about it and COPY INVITE.
-- Copy puts the invite on the clipboard and asks the Discord app (if it's open) to show it.
-- Tab:Discord({ Invite = "https://discord.gg/xxxx", Name = "Community", Title = "Join the Discord", Text = "Keys, updates and new games first." })
---------------------------------------------------------------------
function Tab:Discord(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local BLURPLE = RGB(88, 101, 242)
    local invite = tostring(o.Invite or "")
    local code = string.match(invite, "discord%.gg/([%w%-]+)") or string.match(invite, "invite/([%w%-]+)") or invite
    local card = New("Frame", {
        Name = "Discord",
        Size = UDim2.new(1, 0, 0, 145),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    }, {
        Corner(S.R.Card),
        New("UIGradient", { Rotation = 35, Color = ColorSequence.new({ CSK(0, RGB(35, 42, 94)), CSK(0.7, RGB(21, 27, 58)), CSK(1, RGB(21, 27, 58)) }) }),
    })
    Stroke(RGB(62, 72, 150), 0.5, 1, card)
    UI.Shape(card, "cut")
    Icon("discord-lg", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 16, 1, 24),
        Size = UDim2.fromOffset(118, 118),
        Rotation = -12,
        ImageColor3 = WHITE,
        ImageTransparency = 0.93,
        Parent = card,
    })
    local tile = New("Frame", {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = BLURPLE,
        Parent = card,
    }, { Corner(S.R.Tile) })
    UI.Shape(tile, "cut")
    Icon("discord", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(24, 24),
        ImageColor3 = WHITE,
        Parent = tile,
    })
    Text({
        Name = "Label",
        Position = UDim2.fromOffset(70, 17),
        Size = UDim2.new(1, -86, 0, 14),
        Text = string.upper(o.Name or "Community"),
        TextSize = 11,
        FontFace = S.Title,
        TextColor3 = RGB(185, 195, 255),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Text({
        Name = "Title",
        Position = UDim2.fromOffset(70, 33),
        Size = UDim2.new(1, -86, 0, 22),
        Text = o.Title or "Join the Discord",
        TextSize = 19,
        FontFace = S.TitleItalic,
        TextColor3 = Theme.T.Text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Text({
        Name = "Text",
        Position = UDim2.fromOffset(16, 67),
        Size = UDim2.new(1, -32, 0, 16),
        Text = o.Text or "Keys, updates and new games first.",
        TextSize = 13,
        FontFace = F(W_MED),
        TextColor3 = RGB(195, 203, 230),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    local btn = New("TextButton", {
        Name = "Join",
        Position = UDim2.fromOffset(16, 95),
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = RGB(124, 140, 255),
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(S.R.Button), Pad(0, 18, 0, 18), List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
    UI.Shape(btn, "para")
    Icon("copy", { Size = UDim2.fromOffset(15, 15), ImageColor3 = RGB(10, 14, 24), LayoutOrder = 1, Parent = btn })
    Text({
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = string.upper(o.ButtonText or "Copy invite"),
        TextSize = 12,
        FontFace = S.Title,
        TextColor3 = RGB(10, 14, 24),
        LayoutOrder = 2,
        Parent = btn,
    })
    UI.Press(btn)
    UI.Hover(btn, btn, 0, 0.12)
    local api = { Invite = invite, Frame = card }
    function api:Join()
        local copied = type(setclipboard) == "function" and pcall(setclipboard, "https://discord.gg/" .. code)
        -- ask a running Discord app to open the invite (does nothing if Discord is closed)
        task.spawn(function()
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if type(req) == "function" then
                pcall(req, {
                    Url = "http://127.0.0.1:6463/rpc?v=1",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                    Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
                })
            end
        end)
        W:Notify({
            Title = copied and "Discord invite copied" or "Join our Discord",
            Content = copied and "Paste it in your browser to join" or ("discord.gg/" .. code),
            Icon = "discord",
            Ok = true,
        })
        if o.Callback then
            task.spawn(o.Callback)
        end
    end
    W:_on(btn.MouseButton1Click, function()
        api:Join()
    end)
    table.insert(W._cmds, { Title = "Join Discord", Group = self.Name, Rank = 2, Right = function()
        return "Copy"
    end, Run = function()
        api:Join()
    end })
    return api
end

-- >>> Extras.lua
---------------------------------------------------------------------
-- Extras: text scramble and the command palette
---------------------------------------------------------------------

-- Letters resolve from random glyphs into the real text
function UI.Scramble(label, text, duration)
    local glyphs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/<>#_"
    local token = {}
    UI._scramble = UI._scramble or setmetatable({}, { __mode = "k" })
    UI._scramble[label] = token
    task.spawn(function()
        local start = os.clock()
        while UI._scramble[label] == token do
            local p = math.clamp((os.clock() - start) / (duration or 0.4), 0, 1)
            local shown = math.floor(#text * p)
            local out = string.sub(text, 1, shown)
            for i = shown + 1, #text do
                local ch = string.sub(text, i, i)
                if ch == " " then
                    out ..= " "
                else
                    local r = math.random(1, #glyphs)
                    out ..= string.sub(glyphs, r, r)
                end
            end
            label.Text = out
            if p >= 1 then
                break
            end
            task.wait(0.03)
        end
        if UI._scramble[label] == token then
            label.Text = text
        end
    end)
end

-- Kept for older scripts: the HUD look has no backdrop
function Window:SetBackdrop(on)
    self.BackdropOn = on and true or false
end

---------------------------------------------------------------------
-- Command palette (Search / Ctrl+K): find toggles, buttons and tabs and run them
---------------------------------------------------------------------
function UI.CommandPalette(W)
    local S = W.S
    local pal = { Open = false, Sel = 1, Items = {}, Rows = {} }
    local overlay = New("TextButton", {
        Name = "Search",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = RGB(5, 7, 13),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        ZIndex = 40,
        Parent = W.Main,
    })
    local panel = New("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 34),
        Size = UDim2.fromOffset(480, 66),
        ClipsDescendants = true,
        ZIndex = 41,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Bind(panel, { BackgroundColor3 = "Card" })
    local pedge = Stroke(WHITE, 0, 1, panel)
    local pg = New("UIGradient", { Rotation = 20, Parent = pedge })
    Hook(function(T)
        pg.Color = ColorSequence.new({ CSK(0, T.A), CSK(0.3, T.Border), CSK(0.7, T.Border), CSK(1, T.B) })
    end)
    UI.Shape(panel, "cut", { C = 16, Corners = "tr bl" })
    local psc = New("UIScale", { Parent = panel })
    Bind(Icon("search", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0, 27),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 42,
        Parent = panel,
    }), { ImageColor3 = "Sub" })
    local box = New("TextBox", {
        Name = "Query",
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -110, 0, 54),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search features, tabs, places",
        TextSize = 15,
        FontFace = F(W_SEMI),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 42,
        Parent = panel,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
    local esc = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, 27),
        Size = UDim2.fromOffset(34, 20),
        ZIndex = 42,
        Parent = panel,
    }, { Corner(2) })
    Bind(esc, { BackgroundColor3 = "Chip" })
    Bind(Text({ Size = UDim2.fromScale(1, 1), Text = "ESC", TextSize = 10, FontFace = S.MonoBold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 43, Parent = esc }), { TextColor3 = "Label" })
    Bind(New("Frame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 42, Parent = panel }), { BackgroundColor3 = "RowLine" })
    local list = New("Frame", {
        Name = "Results",
        Position = UDim2.fromOffset(6, 60),
        Size = UDim2.new(1, -12, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 42,
        Parent = panel,
    }, { List(2) })
    local empty = Bind(Text({
        Position = UDim2.fromOffset(18, 60),
        Size = UDim2.new(1, -36, 0, 44),
        Text = "Nothing matches that.",
        TextSize = 13,
        FontFace = F(W_MED),
        Visible = false,
        ZIndex = 42,
        Parent = panel,
    }), { TextColor3 = "Sub" })

    local function paintSel()
        for i, r in ipairs(pal.Rows) do
            r.BackgroundTransparency = i == pal.Sel and 0 or 1
        end
    end
    local function build()
        for _, r in ipairs(pal.Rows) do
            r:Destroy()
        end
        table.clear(pal.Rows)
        local q = string.lower(Trim(box.Text))
        local sorted = table.clone(W._cmds)
        for i, c in ipairs(sorted) do
            c._i = c._i or i
        end
        table.sort(sorted, function(a, b)
            if (a.Rank or 9) ~= (b.Rank or 9) then
                return (a.Rank or 9) < (b.Rank or 9)
            end
            return a._i < b._i
        end)
        local out = {}
        for _, c in ipairs(sorted) do
            if q == "" or string.find(string.lower(c.Title), q, 1, true) then
                table.insert(out, c)
            end
            if (q == "" and #out >= 6) or #out >= 7 then
                break
            end
        end
        pal.Items = out
        pal.Sel = math.clamp(pal.Sel, 1, math.max(1, #out))
        local T = Theme.T
        for i, c in ipairs(out) do
            local r = New("TextButton", {
                Name = "Result",
                Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = T.MenuSel,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 43,
                Parent = list,
            }, { Corner(2) })
            Text({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -170, 1, 0), Text = c.Title, TextSize = 14, FontFace = F(W_BOLD), TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 44, Parent = r })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -54, 0, 0),
                Size = UDim2.fromOffset(110, 42),
                Text = string.upper(c.Group or ""),
                TextSize = 11,
                FontFace = S.Title,
                TextColor3 = T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(36, 42),
                Text = c.Right and string.upper(c.Right()) or "",
                TextSize = 11,
                FontFace = S.MonoBold,
                TextColor3 = (c.Hot and c.Hot()) and T.AText or T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            r.MouseEnter:Connect(function()
                pal.Sel = i
                paintSel()
            end)
            r.MouseButton1Click:Connect(function()
                pal:Run(c)
            end)
            pal.Rows[i] = r
        end
        empty.Visible = #out == 0
        Tween(panel, 0.25, { Size = UDim2.fromOffset(480, 60 + (#out == 0 and 48 or #out * 44) + 6) })
        paintSel()
    end
    function pal:Run(c)
        self:Close()
        task.spawn(function()
            pcall(c.Run)
        end)
    end
    function pal:Show()
        if self.Open then
            return
        end
        if not W.Visible then
            W:SetVisible(true)
        end
        self.Open = true
        box.Text = ""
        self.Sel = 1
        overlay.Visible = true
        overlay.BackgroundTransparency = 1
        Tween(overlay, 0.25, { BackgroundTransparency = 0.28 })
        psc.Scale = 0.92
        Tween(psc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        build()
        task.defer(function()
            box:CaptureFocus()
        end)
    end
    function pal:Close()
        if not self.Open then
            return
        end
        self.Open = false
        box:ReleaseFocus()
        Tween(overlay, 0.2, { BackgroundTransparency = 1 })
        Tween(psc, 0.2, { Scale = 0.95 })
        task.delay(0.2, function()
            if not self.Open then
                overlay.Visible = false
            end
        end)
    end
    overlay.MouseButton1Click:Connect(function()
        pal:Close()
    end)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if pal.Open then
            pal.Sel = 1
            build()
        end
    end)
    box.FocusLost:Connect(function(enter)
        if enter and pal.Open and pal.Items[pal.Sel] then
            pal:Run(pal.Items[pal.Sel])
        end
    end)
    W:_on(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local k = input.KeyCode
        if pal.Open then
            if k == Enum.KeyCode.Escape then
                pal:Close()
            elseif k == Enum.KeyCode.Down then
                pal.Sel = math.min(pal.Sel + 1, #pal.Items)
                paintSel()
            elseif k == Enum.KeyCode.Up then
                pal.Sel = math.max(pal.Sel - 1, 1)
                paintSel()
            end
        elseif k == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            pal:Show()
        end
    end)
    pal.Box = box
    return pal
end

function Window:OpenSearch()
    if self.Cmd then
        self.Cmd:Show()
    end
end

-- >>> Settings.lua
---------------------------------------------------------------------
-- Built-in Settings tab in two columns: Appearance + About on the left,
-- Behaviour + Config on the right. Columns stack when the window is compact.
---------------------------------------------------------------------

-- "Hub colour": one card per palette, the picked one has a gradient edge and a check
function Section:Swatches()
    local S, W = Theme.Style, self.Window
    local set = SlimeUI.Palettes
    local row = UI.Row(self, {
        Name = "Hub colour",
        Description = "Tints tabs, toggles, bars and the island",
        Height = 120,
        Right = 16,
        Kind = "Swatches",
    })
    local grid = New("Frame", {
        Name = "Swatches",
        Position = UDim2.fromOffset(16, 62),
        Size = UDim2.new(1, -32, 0, 44),
        BackgroundTransparency = 1,
        Parent = row,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -6, 1, 0),
        CellPadding = UDim2.fromOffset(8, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local buttons = {}
    local api = { Buttons = buttons }
    local function paint()
        local T = Theme.T
        for name, b in pairs(buttons) do
            local on = W.Palette == name
            b.Grad.Enabled = on
            b.Stroke.Color = on and WHITE or T.Track
            b.Label.TextColor3 = on and T.Text or T.Sub
            b.Check.Visible = on
        end
    end
    for i, name in ipairs(set.Order) do
        local p = set[name]
        local b = New("TextButton", {
            Name = name,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            Parent = grid,
        }, { Corner(S.R.Field) })
        Bind(b, { BackgroundColor3 = "Field" })
        local st = Stroke(WHITE, 0, 1, b)
        local grad = New("UIGradient", { Color = ColorSequence.new(p.A, p.B), Parent = st })
        UI.Shape(b, "cut")
        UI.Shape(New("Frame", {
            Name = "Bar",
            Position = UDim2.fromOffset(8, 7),
            Size = UDim2.new(1, -16, 0, 12),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = b,
        }, { Corner(2), New("UIGradient", { Color = ColorSequence.new(p.A, p.B) }) }), "para")
        local label = Text({
            Name = "Label",
            Position = UDim2.fromOffset(8, 23),
            Size = UDim2.new(1, -30, 0, 14),
            Text = name,
            TextSize = 11,
            FontFace = S.Title,
            Parent = b,
        })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 23),
            Size = UDim2.fromOffset(13, 13),
            ImageColor3 = p.A,
            Visible = false,
            Parent = b,
        })
        UI.Press(b)
        buttons[name] = { Frame = b, Stroke = st, Grad = grad, Label = label, Check = check or New("Frame", { Visible = false }) }
        W:_on(b.MouseButton1Click, function()
            api:Set(name)
        end)
    end
    function api:Set(name)
        if W.Palette == name or not W:SetPalette(name) then
            return
        end
        if W.Island then
            W.Island:Notify({ Title = "Colour: " .. name, Content = "Applied to every control", Ok = true })
        end
    end
    Hook(function()
        paint()
    end)
    return api
end

-- Config name field, SAVE / LOAD, the saved configs as chips and a status line
function Section:ConfigBox()
    local S, W = Theme.Style, self.Window
    local sec = self
    local row = UI.Row(self, { Height = 134, Kind = "Config", SearchName = "Config name save load" })
    Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(16, 13),
        Size = UDim2.new(1, -32, 0, 14),
        Text = "CONFIG NAME",
        TextSize = 11,
        FontFace = S.Title,
        Parent = row,
    }), { TextColor3 = "Label" })
    local field = New("Frame", {
        Name = "Field",
        Position = UDim2.fromOffset(16, 33),
        Size = UDim2.new(1, -32 - 156, 0, 36),
        Parent = row,
    }, { Corner(S.R.Field) })
    Bind(field, { BackgroundColor3 = "Field" })
    local fst = Stroke(WHITE, 0, 1, field)
    UI.Shape(field, "cut")
    local box = New("TextBox", {
        Name = "Box",
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        BackgroundTransparency = 1,
        Text = "default",
        PlaceholderText = "default",
        ClearTextOnFocus = false,
        TextSize = 14,
        FontFace = F(W_SEMI),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = field,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local function button(name, x, primary)
        local b = New("TextButton", {
            Name = name,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, x, 0, 33),
            Size = UDim2.fromOffset(72, 36),
            AutoButtonColor = false,
            Text = "",
            Parent = row,
        }, { Corner(S.R.Button) })
        local label = Text({
            Size = UDim2.fromScale(1, 1),
            Text = name,
            TextSize = 12,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = b,
        })
        UI.Shape(b, "para")
        if primary then
            b.BackgroundColor3 = WHITE
            AccentGradient(b, 0)
            Bind(label, { TextColor3 = "Ink" })
        else
            Bind(b, { BackgroundColor3 = "Button" })
            Bind(label, { TextColor3 = "Heading" })
            UI.HoverColor(b, b, "Button", "Hover")
        end
        UI.Press(b)
        return b
    end
    local saveBtn = button("Save", -16 - 78, true)
    local loadBtn = button("Load", -16, false)
    local chips = New("Frame", {
        Name = "Saved",
        Position = UDim2.fromOffset(16, 79),
        Size = UDim2.new(1, -32, 0, 20),
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(5, Enum.FillDirection.Horizontal) })
    local note = Text({
        Name = "Note",
        Position = UDim2.fromOffset(16, 109),
        Size = UDim2.new(1, -32, 0, 14),
        Text = "Stores every option that has a flag",
        TextSize = 11,
        FontFace = S.Mono,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    })
    local api = { Box = box, SaveButton = saveBtn, LoadButton = loadBtn, Note = note, Saved = {} }
    local noteKind = "idle"
    local function paint()
        local T = Theme.T
        local col = noteKind == "ok" and T.AText or (noteKind == "bad" and T.DangerText or T.Sub)
        note.TextColor3 = col
        fst.Color = box:IsFocused() and T.A or T.FieldLine
        for _, c in ipairs(chips:GetChildren()) do
            if c:IsA("TextButton") then
                local on = c.Name == box.Text
                c.BackgroundColor3 = on and T.MenuSel or T.Control
                c.Label.TextColor3 = on and T.AText or T.Label
            end
        end
    end
    local function setNote(text, kind)
        note.Text = text
        noteKind = kind or "idle"
        paint()
    end
    local function name()
        local n = Trim(box.Text)
        n = string.gsub(n, "[^%w%s%-_]", "")
        return n ~= "" and n or "default"
    end
    function api:Refresh()
        for _, c in ipairs(chips:GetChildren()) do
            if c:IsA("TextButton") then
                c:Destroy()
            end
        end
        table.clear(self.Saved)
        if typeof(listfiles) == "function" then
            local ok, files = pcall(listfiles, SlimeUI.Folder .. "/configs")
            if ok and type(files) == "table" then
                for _, f in ipairs(files) do
                    local n = string.match(tostring(f), "([^/\\]+)%.json$")
                    if n then
                        table.insert(self.Saved, n)
                    end
                end
            end
        end
        table.sort(self.Saved)
        for i, n in ipairs(self.Saved) do
            if i > 5 then
                break
            end
            local c = New("TextButton", {
                Name = n,
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                Parent = chips,
            }, { Corner(S.R.Chip), Pad(0, 12, 0, 12) })
            UI.Shape(c, "para")
            Text({ Name = "Label", Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = n, TextSize = 12, FontFace = F(W_SEMI), Parent = c })
            W:_on(c.MouseButton1Click, function()
                box.Text = n
                paint()
            end)
        end
        sec:SetChip(#self.Saved .. " SAVED")
        paint()
    end
    function api:Save()
        local n = name()
        local ok = W:SaveConfig(n)
        setNote(ok and ("Saved \"" .. n .. "\"") or ("Couldn't save \"" .. n .. "\""), ok and "ok" or "bad")
        self:Refresh()
        return ok
    end
    function api:Load()
        local n = name()
        local ok = W:LoadConfig(n)
        setNote(ok and ("Loaded \"" .. n .. "\"") or ("No config called \"" .. n .. "\""), ok and "ok" or "bad")
        return ok
    end
    W:_on(saveBtn.MouseButton1Click, function()
        api:Save()
    end)
    W:_on(loadBtn.MouseButton1Click, function()
        api:Load()
    end)
    W:_on(box.Focused, paint)
    W:_on(box.FocusLost, paint)
    W:_on(box:GetPropertyChangedSignal("Text"), paint)
    Hook(function()
        paint()
    end)
    api:Refresh()
    return api
end

function Window:_buildSettings()
    local tab = self:Tab({
        Name = "Settings",
        Icon = "sliders-horizontal",
        _order = 1e6,
        _settings = true,
    })
    self.SettingsTab = tab
    local left, right = tab:Columns(2)

    local look = left:Section("Appearance", { Color = "A" })
    self.Swatches = look:Swatches()
    look:Slider({
        Name = "UI scale",
        Description = "100 % fits the screen",
        Min = 60,
        Max = 130,
        Increment = 5,
        Default = 100,
        Suffix = "%",
        Callback = function(v)
            self:SetScale(v / 100)
        end,
    })
    look:Toggle({
        Name = "Background blur",
        Description = "Blur the game behind the window",
        Default = self.BlurEnabled,
        Callback = function(v)
            self:SetBlur(v)
        end,
    })
    Hook(function()
        look:SetChip(string.upper(self.Palette or Theme.Palette))
    end)

    local about = left:Section("About", { Color = "DangerText", Chip = "V" .. tostring(SlimeUI.Version) })
    about:Button({
        Name = "Unload",
        Description = "Close the hub and stop every feature",
        ButtonText = "Unload",
        Style = "Danger",
        Callback = function()
            self:Destroy()
        end,
    })

    local beh = right:Section("Behaviour", { Color = "B" })
    beh:Toggle({
        Name = "Island notifications",
        Description = "Show feature changes in the top pill",
        Default = self.IslandNotify,
        Callback = function(v)
            self.IslandNotify = v
            self:_saveLook()
            if v and self.Island then
                self.Island:Notify({ Title = "Notifications on", Content = "Changes show up here", Ok = true })
            end
        end,
    })
    beh:Keybind({
        Name = "Show / hide key",
        Description = "Opens and closes the window",
        Default = self.ToggleKey,
        Changed = function(k)
            self.ToggleKey = k
        end,
    })
    beh:Button({
        Name = "Intro",
        Description = "Play the opening animation again",
        ButtonText = "Replay",
        ButtonIcon = "rotate-ccw",
        Callback = function()
            self:ReplayIntro()
        end,
    })

    if typeof(writefile) == "function" then
        local cfg = right:Section("Config", { Color = "Yellow", Chip = "0 SAVED" })
        self.ConfigBox = cfg:ConfigBox()
    end
end

---------------------------------------------------------------------
-- Config: every option with a Flag is saved as JSON in <Folder>/configs/<name>.json
---------------------------------------------------------------------
function Window:SaveConfig(name)
    if typeof(writefile) ~= "function" then
        return false
    end
    local data = {}
    for flag, api in pairs(SlimeUI.Options) do
        local v = api.Value
        if typeof(v) == "EnumItem" then
            v = { __enum = "KeyCode", name = v.Name }
        end
        if v ~= nil then
            data[flag] = v
        end
    end
    return WriteJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json", data)
end

function Window:LoadConfig(name)
    local data = ReadJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json")
    if not data then
        return false
    end
    for flag, v in pairs(data) do
        local api = SlimeUI.Options[flag]
        if api and api.Set then
            if type(v) == "table" and v.__enum == "KeyCode" then
                v = Enum.KeyCode[v.name]
            end
            pcall(api.Set, api, v)
        end
    end
    return true
end

-- >>> Intro.lua
---------------------------------------------------------------------
-- Startup and the intro (mockup "Intro khi load hub"): the logo, the hub name, one thin
-- progress line and a line of text saying what is loading. Then it fades out, the window
-- fades in (98 % -> 100 %) and the island slides down at the top.
---------------------------------------------------------------------
-- GameThumbnail takes a thumbnail asset ID. GameIcon takes a universe ID.
-- These are the same Roblox covers used by the public game catalogue.
local GameCovers = {
    [10774046818] = 111586037938295, -- OPERATION Z DAY
    [10769787444] = 105832401252201, -- ABOVE
    [7174773198] = 109706495243749, -- VOX SEAS
    [10769552054] = 103181961895045, -- URBAN RELOAD
    [10775182046] = 127404800948559, -- THROW A SEED
    [10766972131] = 76537057650530, -- Throw Food For Animals
    [10767494536] = 71911313431340, -- HIKE FOR EGGS
    [10776692342] = 90527012180156, -- Snipe For Animals
    [10778033190] = 127188506239162, -- Anime Champions X
    [10774784939] = 114467920967424, -- Shoot Arrows For Animals
    [10772281976] = 111819220426735, -- Unstable SMP FFA
    [10761799890] = 110635973111972, -- Anime Zombie Arena
    [10774948213] = 136110851988496, -- Zombie Castle Defense
    [7671049560] = 136227430289952, -- The Forge
    [1153781324] = 129832527774587, -- Adventure Up!
    [10774649708] = 126812373893549, -- Chop a Tree and Grow an Egg
    [10774764208] = 83382979551553, -- Anime Pixel Legends
    [10779790917] = 109962604909145, -- Arrow a Dragon
}

local function CoverImage(opts)
    if opts.CoverImage then return opts.CoverImage end
    local id = GameCovers[game.GameId]
    if id then return "rbxthumb://type=GameThumbnail&id=" .. id .. "&w=768&h=432" end
    return "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=512&h=512"
end

-- The hub owns its welcome page. Game scripts keep their Home tab and all of its widgets.
function Window:_buildWelcome()
    local tab = self:Tab({ Name = "Hub", _display = "Home", Icon = "home", _order = -1e6 })
    self.Welcome = tab
    self:SelectTab(tab)
    self:_layoutPage()
    local page = tab.Page
    local function label(parent, name, value, size, x, y, color, weight)
        return Bind(Text({
            Name = name, Text = value, TextSize = size, FontFace = F(weight or W_MED),
            Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -x - 12, 0, size + 6),
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = parent,
        }), { TextColor3 = color })
    end
    local function button(parent, name, title, callback, primary)
        local b = New("TextButton", {
            Name = name, Text = title, TextSize = 14, FontFace = F(W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false,
            BorderSizePixel = 0, ZIndex = 4, Parent = parent,
        }, { Corner(8) })
        local base = primary and "Text" or "Button"
        Bind(b, { BackgroundColor3 = base, TextColor3 = primary and "Window" or "Text" })
        UI.HoverColor(b, b, base, primary and "Heading" or "Hover")
        self:_on(b.Activated, callback)
        return b
    end
    local hero = New("CanvasGroup", {
        Name = "Welcome", Size = UDim2.new(1, 0, 0, 208), BackgroundColor3 = RGB(15, 53, 89),
        LayoutOrder = 1, Parent = page,
    }, { Corner(12) })
    New("ImageLabel", {
        Name = "Cover", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Image = CoverImage(self.Opts),
        ScaleType = Enum.ScaleType.Crop, Parent = hero,
    })
    New("Frame", {
        Name = "Shade", BackgroundColor3 = RGB(6, 15, 34), BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = hero,
    }, { New("UIGradient", {
        Transparency = NumberSequence.new({ NSK(0, 0.01), NSK(0.37, 0.11), NSK(1, 0.77) }),
    }) })
    local dot = New("Frame", { Position = UDim2.fromOffset(24, 28), Size = UDim2.fromOffset(8, 8), ZIndex = 3, Parent = hero }, { Corner("full") })
    Bind(dot, { BackgroundColor3 = "A" })
    label(hero, "Game", self.Subtitle, 14, 40, 22, "Heading")
    local title = label(hero, "Brand", string.upper(self.Title), 48, 22, 49, "Text", Enum.FontWeight.Heavy)
    label(hero, "Greeting", "Welcome back, " .. LocalPlayer.DisplayName .. ".", 15, 24, 106, "Heading")
    local primary
    local launch = button(hero, "Open", "", function()
        if primary then self:SelectTab(primary) else self:OpenSearch() end
    end, true)
    launch.Position = UDim2.fromOffset(24, 145)
    launch.Size = UDim2.fromOffset(145, 39)
    local replay = button(hero, "ReplayIntro", "", function() self:ReplayIntro() end)
    replay.Position = UDim2.fromOffset(179, 145)
    replay.Size = UDim2.fromOffset(39, 39)
    Icon("refresh-cw", { Position = UDim2.fromOffset(11, 11), Size = UDim2.fromOffset(17, 17), ZIndex = 5, Parent = replay })

    local function section(order, text, action, callback)
        local line = New("Frame", { LayoutOrder = order, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 31), Parent = page })
        label(line, "Title", text, 16, 0, 7, "Text", W_SEMI)
        local link = button(line, "Link", action, callback)
        link.BackgroundTransparency = 1
        link.TextXAlignment = Enum.TextXAlignment.Right
        link.Position = UDim2.new(1, -110, 0, 3)
        link.Size = UDim2.fromOffset(110, 30)
        Bind(link, { TextColor3 = "Label" })
        return link
    end
    section(2, "Quick access", "All features  ↗", function() self:OpenSearch() end)
    local grid = New("Frame", { Name = "Shortcuts", LayoutOrder = 3, BackgroundTransparency = 1, Parent = page })
    local shortcuts = {}
    for i = 1, 4 do
        local b = button(grid, "Shortcut", "", function()
            local target = shortcuts[i].Target
            if target then self:SelectTab(target) end
        end)
        Bind(Stroke(WHITE, 0, 1, b), { Color = "CardLine" })
        local glyph = Icon("home", { Position = UDim2.fromOffset(14, 17), Size = UDim2.fromOffset(18, 18), ZIndex = 5, Parent = b })
        Bind(glyph, { ImageColor3 = "Label" })
        local text = label(b, "Title", "", 15, 42, 15, "Text", W_SEMI)
        text.ZIndex = 5
        shortcuts[i] = { Button = b, Glyph = glyph, Label = text }
    end
    local activity = section(4, "Session overview", "View activity  ↗", function()
        if self.SessionTab then self:SelectTab(self.SessionTab) end
    end)
    local summary = UI.Card(page, { LayoutOrder = 5, Height = 82 })
    local fields = {}
    for i, name in ipairs({ "Time played", "Features on", "Game tabs", "Access" }) do
        local item = New("Frame", { BackgroundTransparency = 1, Parent = summary })
        label(item, "Label", name, 13, 15, 12, "Sub")
        fields[i] = label(item, "Value", "", 18, 15, 34, "Text", W_SEMI)
    end
    local function refresh()
        local seconds = math.floor(time())
        fields[1].Text = string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
        fields[2].Text = tostring(self:_runningCount())
        fields[4].Text = type(self.KeyInfo) == "table" and select(2, UI.KeyLeft(self.KeyInfo)) or "Standard"
    end
    self._layoutWelcome = function()
        local targets = {}
        for _, t in ipairs(self.Tabs) do
            if t ~= tab and t ~= self.SessionTab and not t.IsSettings then
                table.insert(targets, t)
            end
        end
        fields[3].Text = tostring(#targets)
        activity.Visible = self.SessionTab ~= nil
        primary = targets[1] or self.SessionTab
        launch.Text = primary and ("Open " .. primary.DisplayName .. "  ↗") or "All features  ↗"
        if #targets > 1 then table.remove(targets, 1) end
        if #targets < 4 and self.SettingsTab then table.insert(targets, self.SettingsTab) end
        local narrow = self.Base.X - (self.Compact and 60 or self.S.SideW) < 630
        title.TextSize = narrow and 34 or 48
        local cols = narrow and 2 or 4
        summary.Size = UDim2.new(1, 0, 0, narrow and 144 or 80)
        for i, field in ipairs(fields) do
            field.Parent.Size = UDim2.new(1 / cols, 0, 0, 72)
            field.Parent.Position = UDim2.new(((i - 1) % cols) / cols, 0, 0, math.floor((i - 1) / cols) * 68)
        end
        local count = math.min(4, #targets)
        cols = math.max(1, math.min(cols, count))
        grid.Size = UDim2.new(1, 0, 0, math.max(0, math.ceil(count / cols) * 62 - 10))
        for i, item in ipairs(shortcuts) do
            local target = targets[i]
            item.Target, item.Button.Visible = target, target ~= nil
            if target then
                item.Glyph.Image = GetIcon(target.Icon) or GetIcon("home")
                item.Label.Text = target.DisplayName
                local x = ((i - 1) % cols) / cols
                item.Button.Position = UDim2.new(x, 10 * x, 0, math.floor((i - 1) / cols) * 62)
                item.Button.Size = UDim2.new(1 / cols, 10 / cols - 10, 0, 52)
            end
        end
        refresh()
    end
    self._layoutWelcome()
    task.spawn(function()
        while not self.Destroyed and page.Parent do
            if self.Visible and page.Visible then refresh() end
            task.wait(1)
        end
    end)
end

function Window:_start()
    local opts = self.Opts
    if opts.Island ~= false then
        self.Island = UI.Island(self)
    end
    self.Cmd = UI.CommandPalette(self)
    table.insert(self._cmds, {
        Title = "Replay intro",
        Group = "Look",
        Rank = 4,
        Run = function()
            self:ReplayIntro()
        end,
    })
    task.defer(function()
        if not self.Current then
            local first
            for _, t in ipairs(self.Tabs) do
                if not first or t.Order < first.Order then
                    first = t
                end
            end
            if first then
                self:SelectTab(first)
            end
        end
    end)
    if opts.Intro == false or opts.Loader == false then
        task.defer(function()
            self:_open(false)
        end)
    else
        task.defer(function()
            self:_intro()
        end)
    end
end

function Window:_open(fromIntro)
    if self.Destroyed then
        return
    end
    if self.Welcome and not self._openedOnce then
        self._openedOnce = true
        self:SelectTab(self.Welcome)
    end
    self._introShow = fromIntro
    self:SetVisible(true)
    self._introRunning = false
    self:_afterOpen()
end

-- after the window is up: cards slide in, the island appears
function Window:_afterOpen()
    task.delay(0.1, function()
        if self.Current and not self.Destroyed then
            UI.Pop(self.Current.Page)
            end
    end)
    if self.Island then
        task.delay(0.6, function()
            if self.Destroyed then
                return
            end
            if self.Island.Root.Visible then
                self.Island:Gulp()
                self.Island:Refresh()
            else
                self.Island:Bud()
            end
        end)
    end
end

function Window:_intro()
    if self.Destroyed then return end
    self._introRunning = true
    self:_blur(self.BlurEnabled)
    local cx, cy, width, height, scale = self:_screenRect()
    local root = New("CanvasGroup", {
        Name = "Intro", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy),
        Size = UDim2.fromOffset(width, height), GroupTransparency = 1, BackgroundTransparency = 1,
        ZIndex = 60, Parent = self.Gui,
    }, { Corner(14) })
    New("Frame", {
        Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 0, Parent = root,
    }, { New("UIGradient", { Rotation = 30, Color = ColorSequence.new(RGB(7, 39, 66), RGB(9, 9, 15)) }) })
    self.IntroLoader = root
    local brand = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(310, 60), BackgroundTransparency = 1, Parent = root,
    }, { New("UIScale", { Scale = math.min(scale, width / 340) }) })
    local mark = UI.Logo(brand, self, UDim2.fromOffset(54, 54), {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    })
    local name = Text({
        Name = "Title", Text = string.upper(self.Title), TextSize = 44, FontFace = F(Enum.FontWeight.Heavy),
        TextColor3 = WHITE, TextTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(72, 0), Parent = brand,
    })
    local skip = New("TextButton", {
        Name = "Skip", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -10),
        Size = UDim2.fromOffset(80, 38), Text = "Skip  →", TextSize = 14, FontFace = F(W_MED),
        TextColor3 = Theme.T.Label, BackgroundTransparency = 1, Parent = root,
    })
    local function finish()
        if self.Destroyed or self.IntroLoader ~= root then return end
        self.IntroLoader = nil
        Tween(root, 0.25, { GroupTransparency = 1 })
        self:_fadeOpen()
        task.delay(0.3, function() root:Destroy() end)
    end
    skip.Activated:Connect(finish)
    Tween(root, 0.25, { GroupTransparency = 0 })
    task.delay(0.43, function()
        if self.IntroLoader ~= root or self.Destroyed then return end
        Tween(mark, 0.46, { Position = UDim2.new(0, 34, 0.5, 0) })
        task.wait(0.22)
        if self.IntroLoader == root and not self.Destroyed then Tween(name, 0.36, { TextTransparency = 0 }) end
    end)
    task.delay(1.65, finish)
end


-- first open after the intro: the window fades in while it grows from 98 % to full size
function Window:_fadeOpen()
    if self.Destroyed then
        return
    end
    self:_open(true)
    local token = {}
    self._visToken = token
    self._animating = true
    local Main = self.Main
    local _, s = self:_metrics()
    self.Holder.Size = UDim2.fromOffset(self.Base.X, self.Base.Y)
    self.Scale.Scale = s * 0.98
    Main.GroupTransparency = 1
    self.Flash.BackgroundTransparency = 1
    Tween(self.Scale, 0.35, { Scale = s }, Enum.EasingStyle.Quint)
    Tween(Main, 0.3, { GroupTransparency = 0 })
    task.delay(0.4, function()
        if self._visToken == token then
            self._animating = false
            self:_applyLayout(false)
        end
    end)
end

function Window:ReplayIntro()
    if self._introRunning or self.Destroyed then
        return
    end
    if self.Cmd then
        self.Cmd:Close()
    end
    self._visToken = {}
    self.Visible = false
    self._collapsed = false
    self._animating = false
    self.Holder.Visible = false
    self.Main.GroupTransparency = 1
    if self.Island then
        self.Island:Refresh()
    end
    self:_intro()
end

-- where the window will sit on screen (absolute pixels)
function Window:_screenRect()
    local _, s = self:_metrics()
    local vp = self.Gui.AbsoluteSize
    local pos = self._restore or UDim2.fromScale(0.5, 0.5)
    local cx = vp.X * pos.X.Scale + pos.X.Offset
    local cy = vp.Y * pos.Y.Scale + pos.Y.Offset
    local w, h = self.Base.X * s, self.Base.Y * s
    return cx, cy, w, h, s
end

-- >>> KeySystem.lua
---------------------------------------------------------------------
-- Key system: the key check (local list, key server or your own Validate)
-- and the key screen from the mockup.
-- SlimeUI:KeySystem({ Title, Game, Key = { ... } | Api = url | Validate = fn, Link, Discord, Premium, SaveKey, FileName })
-- returns true, info when the key is good, false when the player closed the screen
-- or cancelled() turned true (CreateWindow uses it when a newer run takes over).
---------------------------------------------------------------------
function SlimeUI:KeySystem(o, cancelled)
    o = o or {}
    local file = o.FileName or (SlimeUI.Folder .. "/key.txt")
    local keys = o.Key or o.Keys
    if type(keys) == "string" then
        keys = { keys }
    end
    local apiUrl, apiHwid, apiTimeout = nil, nil, 10
    if type(o.Api) == "string" then
        apiUrl = o.Api
    elseif type(o.Api) == "table" then
        apiUrl, apiHwid = o.Api.Url, o.Api.Hwid
        apiTimeout = tonumber(o.Api.Timeout) or apiTimeout
    end
    if type(apiUrl) == "string" then
        apiUrl = string.gsub(apiUrl, "/+$", "")
    else
        apiUrl = nil
    end
    local NETWORK = "Couldn't reach the key server. Try again."
    local WRONG = "This key is not valid or has expired"
    local info

    local function hwid()
        if type(apiHwid) == "function" then
            local ok, h = pcall(apiHwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        if typeof(gethwid) == "function" then
            local ok, h = pcall(gethwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        local ok, id = pcall(function()
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end)
        return ok and id or "unknown"
    end

    -- returns valid, message, networkError
    local function remote(k)
        local url = apiUrl .. "/verify?key=" .. HttpService:UrlEncode(k) .. "&hwid=" .. HttpService:UrlEncode(hwid())
        local finished, ok, body = false, false, nil
        task.spawn(function()
            ok, body = pcall(function()
                return game:HttpGet(url)
            end)
            finished = true
        end)
        local started = os.clock()
        while not finished and os.clock() - started < apiTimeout do
            task.wait(0.05)
        end
        if not finished or not ok or type(body) ~= "string" then
            return false, NETWORK, true
        end
        local decoded, data = pcall(function()
            return HttpService:JSONDecode(body)
        end)
        if not decoded or type(data) ~= "table" then
            return false, NETWORK, true
        end
        if data.valid == true then
            info = { Key = data.key or k, Tier = data.tier or "free", ExpiresAt = tonumber(data.expiresAt), Remaining = tonumber(data.remaining) }
            return true
        end
        return false, type(data.message) == "string" and data.message or WRONG
    end

    local function check(k)
        k = Trim(k)
        if k == "" then
            return false, "Paste a key first."
        end
        if o.Validate then
            local ok, res, msg = pcall(o.Validate, k)
            if not ok then
                return false, "Couldn't check the key. Try again."
            end
            if res then
                return true
            end
            return false, msg or WRONG
        end
        if apiUrl then
            return remote(k)
        end
        for _, v in ipairs(keys or {}) do
            if Trim(v) == k then
                return true
            end
        end
        return false, WRONG
    end

    -- a key saved last time skips the screen
    local savedKey, savedMsg
    if o.SaveKey ~= false and typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, saved = pcall(function()
            return isfile(file) and readfile(file) or nil
        end)
        if ok and saved and Trim(saved) ~= "" then
            local valid, msg = check(saved)
            if valid then
                SlimeUI.KeyInfo = info
                return true, info
            end
            savedKey, savedMsg = Trim(saved), msg
        end
    end
    Fonts.Load(o)
    if cancelled and cancelled() then
        return false
    end

    local look = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(look.Palette or o.Palette)

    local screen = {
        o = o,
        S = Styles.HUD,
        Check = check,
        Info = function()
            return info
        end,
        File = file,
        SavedKey = savedKey,
        SavedMsg = savedMsg,
        Result = nil,
    }
    local gui = NewScreenGui("SlimeUIKey", 10000)
    screen.Gui = gui
    screen.Conns = {}
    UI.KeyScreen(screen)
    while screen.Result == nil do
        if cancelled and cancelled() then
            screen.Result = false
            gui:Destroy()
        else
            task.wait(0.05)
        end
    end
    for _, c in ipairs(screen.Conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    SlimeUI._KeyScreen = nil
    if screen.Result then
        SlimeUI.KeyInfo = info
    end
    return screen.Result, screen.Result and info or nil
end

---------------------------------------------------------------------
-- pieces of the key screen
---------------------------------------------------------------------
local function KeyOn(screen, sig, fn)
    local c = sig:Connect(fn)
    table.insert(screen.Conns, c)
    return c
end

-- copy a link and say so
local function KeyCopy(screen, url, title, sub)
    local ok = false
    if type(setclipboard) == "function" and type(url) == "string" then
        ok = pcall(setclipboard, url)
    end
    screen.Toast(ok and title or "Couldn't copy the link", ok and sub or tostring(url or ""))
end

-- runs the check; 3 wrong keys in a row lock Verify for 5 seconds
local function KeyVerify(screen, key, onResult)
    if screen.Busy then
        return
    end
    if screen.LockedUntil and os.clock() < screen.LockedUntil then
        onResult(false, string.format("Too many tries. Wait %ds.", math.ceil(screen.LockedUntil - os.clock())), false)
        return
    end
    screen.Busy = true
    task.spawn(function()
        local started = os.clock()
        local ok, msg, network = screen.Check(key)
        local minTime = 1.3
        if os.clock() - started < minTime then
            task.wait(minTime - (os.clock() - started))
        end
        screen.Busy = false
        if ok then
            screen.Fails = 0
            if screen.o.SaveKey ~= false and typeof(writefile) == "function" then
                pcall(function()
                    local folder = string.match(screen.File, "^(.*)/[^/]+$")
                    if folder then
                        EnsureFolder(folder)
                    end
                    writefile(screen.File, Trim(key))
                end)
            end
        else
            screen.Fails = (screen.Fails or 0) + 1
            if screen.Fails >= 3 then
                screen.Fails = 0
                screen.LockedUntil = os.clock() + 5
            end
        end
        onResult(ok, msg, network)
    end)
end

local function KeyClose(screen, result, delay)
    task.delay(delay or 0, function()
        screen.Result = result
        task.delay(0.4, function()
            screen.Gui:Destroy()
        end)
    end)
end

-- link buttons under the form (Discord, Premium)
local function KeyLinks(screen)
    local o, list = screen.o, {}
    if type(o.Discord) == "string" and o.Discord ~= "" then
        table.insert(list, { Text = "Discord", Icon = "discord", Color = RGB(124, 140, 255), TextColor = RGB(179, 188, 255), Url = o.Discord, Title = "Discord invite copied", Sub = "Paste it in your browser to join" })
    end
    if type(o.Premium) == "string" and o.Premium ~= "" then
        table.insert(list, { Text = "Premium", Icon = "crown", Color = RGB(255, 210, 63), TextColor = RGB(255, 210, 63), Url = o.Premium, Title = "Premium link copied", Sub = "Premium keys never expire" })
    end
    return list
end

---------------------------------------------------------------------
-- Key screen (mockup "Màn nhập key"): logo and name, YOUR KEY field, a status line,
-- CHECK KEY, Get key / Discord, and a Premium strip. A good key says so and opens the hub.
---------------------------------------------------------------------
function UI.KeyScreen(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local links = KeyLinks(screen)
    local discord, premium
    for _, l in ipairs(links) do
        if l.Icon == "discord" then
            discord = l
        else
            premium = l
        end
    end
    -- read (or download) the logo before anything is drawn
    local LW = { Opts = o }
    LW._logoImage = UI.LogoImage(o) or false
    local W0, PX = 376, 28
    local IW = W0 - PX * 2
    local yLinks = 244
    local H0 = (premium and 298 + 34 or yLinks + 38) + 22

    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(5, 6, 8), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.3 })
    local fit = math.min(1, (vp.Y - 60) / H0, (vp.X - 24) / W0)
    local holder = New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 10), Size = UDim2.fromOffset(W0, H0), BackgroundTransparency = 1, Parent = gui })
    New("UIScale", { Scale = fit, Parent = holder })
    local card = New("CanvasGroup", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Window, GroupTransparency = 1, Parent = holder }, { Corner(6) })
    Stroke(T.Border, 0, 1, card)
    card.UICorner.CornerRadius = UDim.new(0, 16)
    Tween(holder, 0.45, { Position = UDim2.fromScale(0.5, 0.5) })
    Tween(card, 0.35, { GroupTransparency = 0 })

    -- header: logo, name, game, close, then a 1 px line with a sweep
    local head = New("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 89), BackgroundTransparency = 1, Parent = card })
    UI.Logo(head, LW, UDim2.fromOffset(44, 44), { AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(PX, 26), ZIndex = 2 })
    Text({ Name = "Title", Position = UDim2.fromOffset(PX + 56, 25), Size = UDim2.new(1, -(PX + 56) - 52, 0, 32), Text = o.Title or "Slime Hub", TextSize = 22, FontFace = S.TitleItalic, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
    local gameName = o.Game or o.Subtitle or "Key system"
    Text({ Name = "Game", Position = UDim2.fromOffset(PX + 56, 56), Size = UDim2.new(1, -(PX + 56) - 24, 0, 14), Text = gameName, TextSize = 13, FontFace = S.Title, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 16), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = T.Button, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = head }, { Corner(2) })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), ImageColor3 = T.Sub, Parent = close })
    UI.Hover(close, close, 1, 0)
    local line = New("Frame", { Name = "Line", Position = UDim2.fromOffset(PX, 88), Size = UDim2.new(1, -PX * 2, 0, 1), BackgroundColor3 = T.SideLine, BorderSizePixel = 0, Parent = head })

    -- form
    local form = New("Frame", { Name = "Form", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = card })
    Text({ Name = "Label", Position = UDim2.fromOffset(PX, 106), Size = UDim2.fromOffset(IW, 14), Text = "Your key", TextSize = 11, FontFace = S.Title, TextColor3 = T.Label, Parent = form })
    local field = New("Frame", { Name = "Field", Position = UDim2.fromOffset(PX, 126), Size = UDim2.fromOffset(IW, 40), BackgroundColor3 = T.Field, Parent = form }, { Corner(2) })
    local fieldEdge = Stroke(T.FieldLine, 0, 1, field)
    UI.Shape(field, "cut")
    Icon("key", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(15, 15), ImageColor3 = T.Sub, Parent = field })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(35, 0),
        Size = UDim2.new(1, -47, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "SLIME-XXXX-XXXX-XXX",
        PlaceholderColor3 = T.Faint,
        TextColor3 = T.Text,
        TextSize = 13.5,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = field,
    })
    local note = Text({ Name = "Note", Position = UDim2.fromOffset(PX, 172), Size = UDim2.fromOffset(IW, 18), Text = "", TextSize = 12, FontFace = F(W_MED), TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = form })

    local verify = New("TextButton", { Name = "Verify", Position = UDim2.fromOffset(PX, 196), Size = UDim2.fromOffset(IW, 40), BackgroundColor3 = WHITE, AutoButtonColor = false, Text = "", Parent = form }, { Corner(2) })
    verify.BackgroundColor3 = T.Text
    UI.Shape(verify, "plate", { S = 14 })
    local vin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = verify }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local spinner = Icon("loader-2", { Size = UDim2.fromOffset(14, 14), ImageColor3 = T.Ink, Visible = false, LayoutOrder = 1, Parent = vin })
    Scroll(spinner, 0.8, { Rotation = 360 })
    local vtext = Text({ Name = "Label", Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Check key", TextSize = 13, FontFace = S.Title, TextColor3 = T.Ink, LayoutOrder = 2, Parent = vin })
    UI.Press(verify, 0.97)

    local function linkButton(name, x, w, text, icon, color, textColor, tint)
        local b = New("TextButton", { Name = name, Position = UDim2.fromOffset(x, yLinks), Size = UDim2.fromOffset(w, 38), BackgroundColor3 = color, BackgroundTransparency = tint and 0.87 or 0, AutoButtonColor = false, Text = "", Parent = form }, { Corner(2) })
        local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
        Icon(icon, { Size = UDim2.fromOffset(15, 15), ImageColor3 = textColor, LayoutOrder = 1, Parent = inner })
        Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = text, TextSize = 11.5, FontFace = S.Title, TextColor3 = textColor, LayoutOrder = 2, Parent = inner })
        UI.Shape(b, "cut")
        if tint then
            UI.Hover(b, b, 0.87, 0.78)
        else
            UI.HoverColor(b, b, "Button", "Hover")
        end
        UI.Press(b, 0.97)
        return b
    end
    local half = (IW - 8) / 2
    local getKey = linkButton("GetKey", PX, discord and half or IW, "Get key", "link", T.Button, T.Heading, false)
    if discord then
        local b = linkButton("Discord", PX + half + 8, half, "Discord", "discord", discord.Color, discord.TextColor, true)
        KeyOn(screen, b.MouseButton1Click, function()
            KeyCopy(screen, discord.Url, discord.Title, discord.Sub)
        end)
    end
    if premium then
        local strip = New("TextButton", { Name = "Premium", Position = UDim2.fromOffset(PX, 298), Size = UDim2.fromOffset(IW, 34), BackgroundColor3 = RGB(20, 19, 15), AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = form }, { Corner(2) })
        UI.Shape(strip, "cut")
        Icon("crown", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(13, 13), ImageColor3 = T.Yellow, Parent = strip })
        Text({ Position = UDim2.fromOffset(33, 0), Size = UDim2.new(1, -140, 1, 0), Text = "Premium skips the link steps.", TextSize = 12, FontFace = F(W_MED), TextColor3 = T.Body, TextTruncate = Enum.TextTruncate.AtEnd, Parent = strip })
        Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(100, 34), Text = "GET PREMIUM", TextSize = 11, FontFace = S.Title, TextColor3 = T.Yellow, TextXAlignment = Enum.TextXAlignment.Right, Parent = strip })
        KeyOn(screen, strip.MouseButton1Click, function()
            KeyCopy(screen, premium.Url, premium.Title, premium.Sub)
        end)
    end

    -- toast at the bottom of the screen
    local toast = New("CanvasGroup", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(320, 52), BackgroundColor3 = T.Card, GroupTransparency = 1, Visible = false, Parent = gui }, { Corner(3) })
    Stroke(T.CardLine, 0, 1, toast)
    UI.Shape(toast, "cut", { C = 10, Corners = "tr bl" })
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.Control, Parent = toast }, { Corner(3) })
    UI.Shape(tIcon, "cut")
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(15, 15), ImageColor3 = T.A, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(54, 9), Size = UDim2.new(1, -68, 0, 17), Text = "", TextSize = 13.5, FontFace = F(W_BOLD), TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    local tSub = Text({ Position = UDim2.fromOffset(54, 27), Size = UDim2.new(1, -68, 0, 15), Text = "", TextSize = 12, FontFace = F(W_MED), TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    local toastToken
    function screen.Toast(t1, t2)
        tTitle.Text, tSub.Text = t1, t2 or ""
        local tok = {}
        toastToken = tok
        toast.Visible = true
        toast.Position = UDim2.new(0.5, 0, 1, 2)
        Tween(toast, 0.3, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 1, -22) }, Enum.EasingStyle.Quint)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toast, 0.2, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 1, -10) })
            end
        end)
    end

    local phase = "idle"
    local IDLE = screen.o.SaveKey == false and "Paste the key from the key page" or "Your key is saved, so you only enter it once."
    -- why the key screen opened (the hub loader passes the server's refusal, e.g. an expired key);
    -- shown in red until the player types
    local reason = type(o.Note) == "string" and o.Note ~= "" and o.Note or nil
    local function paintField()
        local focused = box:IsFocused()
        local bad = phase == "bad"
        field.BackgroundColor3 = bad and T.Danger or T.Field
        fieldEdge.Color = bad and RED or (focused and T.A or T.FieldLine)
    end
    local function setPhase(p, msg)
        phase = p
        local checking = p == "checking"
        spinner.Visible = checking
        Track(vtext, checking and "Checking" or (p == "bad" and "Try again" or (p == "ok" and "Opening hub" or "Check key")))
        if p == "bad" then
            note.Text, note.TextColor3 = msg or "This key is not valid or has expired", T.DangerText
            local base = UDim2.fromScale(0.5, 0.5)
            task.spawn(function()
                for _, dx in ipairs({ -7, 6, -4, 2, 0 }) do
                    Tween(holder, 0.07, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.07)
                end
                holder.Position = base
            end)
        elseif checking then
            note.Text, note.TextColor3 = "Checking...", T.Sub
        elseif p == "ok" then
            local i = screen.Info() or {}
            local tier = i.Tier == "premium" and "Premium" or "Free"
            local _, left = UI.KeyLeft(i)
            note.Text = "Key accepted · " .. tier .. ((i.ExpiresAt or i.Remaining) and (", " .. left) or "")
            note.TextColor3 = T.AText
        else
            note.Text, note.TextColor3 = reason or IDLE, reason and T.DangerText or T.Sub
        end
        paintField()
    end

    function screen.Finish(ok)
        if screen.Closing then
            return
        end
        screen.Closing = true
        Tween(holder, 0.25, { Position = UDim2.new(0.5, 0, 0.5, ok and -10 or 10) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(card, 0.25, { GroupTransparency = 1 })
        Tween(dim, 0.3, { BackgroundTransparency = 1 })
        Tween(toast, 0.2, { GroupTransparency = 1 })
        KeyClose(screen, ok, 0.3)
    end

    local function doVerify()
        if phase == "checking" or phase == "ok" or screen.Closing then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            setPhase("bad", "Paste a key first")
            return
        end
        setPhase("checking")
        KeyVerify(screen, k, function(ok, msg)
            if not ok then
                setPhase("bad", msg or "This key is not valid or has expired")
                return
            end
            setPhase("ok")
            task.wait(0.9)
            if screen.Result == nil then
                screen.Finish(true)
            end
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        paintField()
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box.Focused, paintField)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        local up = string.upper(box.Text)
        if up ~= box.Text then
            box.Text = up
            return
        end
        if reason and box:IsFocused() then
            reason = nil
            setPhase("idle")
            return
        end
        if phase == "bad" then
            setPhase("idle")
        else
            paintField()
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser and finish the steps")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        screen.Finish(false)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Saved key failed: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = {
        Gui = gui,
        KeyBox = box,
        Verify = doVerify,
        Close = function()
            screen.Finish(false)
        end,
        Phase = function()
            return phase
        end,
        Note = note,
        Button = vtext,
    }
end

-- >>> Init.lua
---------------------------------------------------------------------
-- Library entry
---------------------------------------------------------------------
SlimeUI.Theme = Theme
SlimeUI._UI = UI
SlimeUI._Fonts = Fonts
SlimeUI._Shapes = Shapes
SlimeUI._TextWidth = TextWidth
env.SlimeUI2 = SlimeUI
return SlimeUI

]===], "=SlimeUI2")() end)
if not _okUi or type(SlimeUI)~="table" then
warn("[ZDay] Failed to load embedded SlimeUI: "..tostring(SlimeUI))
_i.__SlimeZDayBusy=nil
return
end
local _h="https://discord.gg/byCb2j9Ren"
local _n="Operation Z-Day Missions"
local _okW,_N=pcall(function() return SlimeUI:CreateWindow({
Title="Slime Hub",
Subtitle=_n,
Palette="Slime",
Folder="SlimeHub",
ToggleKey=Enum.KeyCode.RightShift,
}) end)
if not _okW then
warn("[ZDay] Window failed: "..tostring(_N))
_i.__SlimeZDayBusy=nil
return
end
if type(_N)~="table" or not rawget(_N,"Gui")then _i.__SlimeZDayBusy=nil return end
_i.__SlimeZDayBusy=nil
_i.__ZDayStandalone=true
local _x=game:GetService("Players")
local LocalPlayer=_x.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local _B=game:GetService("RunService")
local _r=game:GetService("HttpService")
local _a=game:GetService("CollectionService")
local _u=game:GetService("PathfindingService")
local _F=game:GetService("TweenService")
local _D=game:GetService("StarterGui")
local _s=game:GetService("Lighting")
local _L=game:GetService("VirtualUser")
local _k=Vector3.new(1,0,1)
local _I=Vector3.new(0,3,0)
local _J=Vector3.new(0,4,0)
local _K=Vector3.new(0,8,0)
local _H=Vector3.new(0,25,0)
local _e=Vector3.new(0,-12,0)
local _f=Vector3.new(0,-24,0)
local _g=Vector3.new(0,-80,0)
local _d,_c,DIRS16={},{},{}
for k=0,7 do
local a=k*math.pi/4
_d[k+1]=Vector3.new(-math.sin(a),0,-math.cos(a))
end
for k=0,11 do
local a=k*math.pi/6
_c[k+1]=Vector3.new(-math.sin(a),0,-math.cos(a))
end
for k=0,15 do
local a=k*math.pi/8
DIRS16[k+1]=Vector3.new(-math.sin(a),0,-math.cos(a))
end
local _l,FLEE_SIN={},{}
for i,deg in{0,35,-35,70,-70,110,-110,145,-145,180}do
local r=math.rad(deg)
_l[i],FLEE_SIN[i]=math.cos(r),math.sin(r)
end
local _O={}
local function _M(name)
local v=_O[name]
if v and v.Parent==workspace then return v end
v=workspace:FindFirstChild(name)
_O[name]=v
return v
end
local _z=RS:FindFirstChild("Remotes")
local State={
SilentAim=true,
AutoShoot=false,
AutoADS=false,
AimPart="Mixed",
HeadshotChance=65,
AimSmooth=55,
HitChance=88,
ReactionMs=110,
WallCheck=true,
MaxDist=300,
UseFov=true,
ShowFov=false,
FovRadius=150,
Priority="Crosshair",
AutoReload=true,
InstaReload=false,
RapidFire=false,
RapidFireTime=1,
RecoilControl=60,
SpreadControl=60,
AutoQ=true,
AutoE=true,
AutoGadget=true,
SkillRange=60,
AutoPick=true,
AutoReplay=false,
ReplayDelay=3,
AutoContinue=false,
AutoGym=false,
AutoRebirth=false,
AutoFarm=false,
FarmMission="IRONGATE",
FarmLevel="Normal",
FarmDist=50,
DetourFarm=true,
CornerEscape=true,
AntiStun=false,
InstantRevive=false,
InstantEvac=true,
FarmEnd="Replay",
AutoRevive=true,
AutoDodge=true,
AutoLoot=true,
AutoSprint=true,
AutoBlade=false,
AutoDaily=true,
AutoQuest=true,
AutoGuild=true,
AutoGuildInvite=false,
AutoEvent=true,
AutoGift=true,
AutoFastForward=false,
AutoOpen=false,
AutoBuy=false,
BuyCrate="Standard",
KeepCredits=5000,
AutoAccept=false,
AutoJoinPlayer=false,
JoinWho="",
ESP=false,
AntiAfk=true,
MoveSpeed=100,
CamFov=78,
CamZoom=0,
CamMax=26,
BoostFps=false,
FpsCap=60,
No3D=false,
AutoSave=true,
AutoLoad=true,
}
local Z={Running=true,Fired=false,Status="Idle",Esp={},LastQ=0,LastE=0,LastG=0,LastRest=0,
ReplayFor=nil,Picks=0,Replays=0,SprintSpeed=22,_zomBuf={},_espBuf={},_espKeep={},
Aim={
Target=nil,TargetId=nil,Bone="Head",BoneAt=0,AcquireAt=0,FireReadyAt=0,ReleaseAt=0,
LastStep=0,Dir=nil,MissUntil=0,MissOffset=Vector3.zero,MissNext=0,Seed=math.random()*100,
},
}
getgenv().SlimeZDay={State=State,Z=Z}
function Z.ResetAim()
local a=Z.Aim
Z.Target=nil
a.Target,a.TargetId,a.Dir,a.ReleaseAt=nil,nil,nil,0
a.MissUntil,a.MissOffset=0,Vector3.zero
if Z.W and Z.Fired then
Z.W.autoFire=false
Z.Fired=false
end
if Z.Cam and Z.Cam.assist~=nil then
Z.Cam.assist=Vector2.zero
end
Z.Ads(false)
end
function Z.Alive()
local _cN=rawget(_N,"Gui")
return _cN~=nil and _cN.Parent~=nil
end
function Z.Load()
if Z.W then return true end
local ok=pcall(function()
local C=LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client",20)
Z.W=require(C:WaitForChild("WeaponController"))
Z.Cam=require(C:WaitForChild("CameraController"))
Z.Zom=require(C:WaitForChild("ZombieRenderer"))
Z.AA=require(C:WaitForChild("AimAssist"))
Z.VI=require(C:WaitForChild("VirtualInput"))
Z.Up=require(C:WaitForChild("Upgrades"))
Z.Hud=require(C:WaitForChild("Hud"))
Z.Rar=require(RS:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Upgrades")).Rarities
Z.Abil=require(RS.Shared.Config.Abilities)
end)
if not ok or type(Z.W)~="table" or type(Z.AA)~="table" then
Z.W=nil
return false
end
Z.Ray=RaycastParams.new()
Z.Ray.FilterType=Enum.RaycastFilterType.Exclude
Z.Ray.CollisionGroup="Bullets"
return true
end
function Z.Root()
local c=LocalPlayer.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
if not h or h.Health<=0 then return nil end
return c:FindFirstChild("HumanoidRootPart")
end
function Z.InMission()
local p=workspace:GetAttribute("ZY_Phase")
return p~=nil and p~="Over" and p~="Lobby" and workspace:GetAttribute("ZY_Map")~="Lobby" and not(Z.Cam and Z.Cam.lobby)
end
function Z.IsShielded(z)
if not z then return false end
local boss=z.body and z.body.boss
if type(boss)=="table" and typeof(boss.shield)=="Instance" and boss.shield.Parent and boss.shield.Transparency<0.95 then
return true
end
return false
end
function Z.IsPod(z)
local cfg=z and z.cfg
return type(cfg)=="table" and(cfg.Name=="MutantPod" or cfg.Drawer=="MutantPod")
end
function Z.IsStaggered(z)
local boss=z and z.body and z.body.boss
return type(boss)=="table" and type(boss.staggerUntil)=="number" and os.clock()<boss.staggerUntil
end
function Z.SpecialPoint(z,_eI,checkWall)
if not z then return nil,nil end
local parts=z.body and z.body.parts
if Z.IsPod(z)then
local p=(parts and parts.Torso and parts.Torso.Position)or(z.position+Vector3.new(0,3,0))
return p,"Pod"
end
if z.cfg and z.cfg.Name=="Progenitor" then
local boss=z.body and z.body.boss
local function _di(pt)
if not checkWall or not _eI then return true end
local hit=workspace:Raycast(_eI,pt-_eI,Z.Ray)
if not hit then return true end
local _eJ=Z.Zom.identify(hit.Instance)
return _eJ==z or(_eJ and z.id~=nil and _eJ.id==z.id)
end
if Z.IsStaggered(z)then
local core=(parts and parts.Core)or(type(boss)=="table" and boss.core)
if typeof(core)=="Instance" and core:IsA("BasePart")and _di(core.Position)then
return core.Position,"Core"
end
end
if type(boss)=="table" and type(boss.cysts)=="table" then
local _az,bestD2
for _dq,c in boss.cysts do
if type(c)=="table" and c.state=="exposed" then
local cp=(typeof(c.part)=="Instance" and c.part)
or(parts and parts[_dq])
or(parts and parts["Weak"..tostring(_dq)])
if typeof(cp)=="Instance" and cp:IsA("BasePart")and _di(cp.Position)then
if not _eI then return cp.Position,"Weak" end
local d=cp.Position-_eI
local d2=d.X*d.X+d.Y*d.Y+d.Z*d.Z
if not bestD2 or d2<bestD2 then _az,bestD2=cp.Position,d2 end
end
end
end
if _az then return _az,"Weak" end
end
end
return nil,nil
end
function Z.PointFor(z,bone)
local sp=Z.SpecialPoint(z)
if sp then return sp end
local parts=z.body and z.body.parts
local _fJ=(z.cfg and z.cfg.Scale)or 1
if bone=="Body" then
local t=parts and(parts.UpperTorso or parts.Torso)
if t then return t.Position end
return z.position+Vector3.new(0,1.8*_fJ,0)
end
if parts and parts.Head then
return parts.Head.Position
end
return z.position+Vector3.new(0,3.2*_fJ,0)
end
function Z.Point(z)
return Z.PointFor(z,State.AimPart=="Body" and "Body" or "Head")
end
function Z.BossView(_eI,z,bone)
local sp=Z.SpecialPoint(z,_eI,true)
if sp then return sp,false end
local function _hd(p)
local hit=workspace:Raycast(_eI,p-_eI,Z.Ray)
if not hit then return true end
local _eJ=Z.Zom.identify(hit.Instance)
return _eJ==z or(_eJ and z.id~=nil and _eJ.id==z.id)
end
local b=bone or(State.AimPart=="Body" and "Body" or "Head")
local _eX=Z.PointFor(z,b)
if _hd(_eX)then return _eX,false end
local parts=z.body and z.body.parts
if parts then
local alt=b=="Head" and(parts.UpperTorso or parts.Torso)or parts.Head
if alt and alt.Position~=_eX and _hd(alt.Position)then return alt.Position,true end
end
return nil
end
Z.Targets=function(_eI,_fh,_he,fov,_dR,farming)
local _aH=Z._zomBuf
table.clear(_aH)
local raw=Z.Zom.targets(_aH)
local ox,oy,oz=_eI.X,_eI.Y,_eI.Z
local _fi=_fh*_fh
local _aM=workspace.CurrentCamera
local vp=_aM.ViewportSize
local cx,cy=vp.X*0.5,vp.Y*0.5
local _cy=fov and(fov*fov)or nil
local _gW=fov and State.Priority=="Crosshair"
if not _he and _dR==1 then
local bz,bp,bd2,_aF,bkey
bkey=math.huge
for _,z in raw do
if not z.thrall and(z.health==nil or z.health>0)then
local p=Z.Point(z)
local dx,dy,dz=p.X-ox,p.Y-oy,p.Z-oz
local d2=dx*dx+dy*dy+dz*dz
if d2>1 and d2<=_fi then
local seen,px2=true,0
if _cy then
local sp,onScreen=_aM:WorldToViewportPoint(p)
local sx,sy=sp.X-cx,sp.Y-cy
px2=sx*sx+sy*sy
seen=onScreen and sp.Z>0 and px2<=_cy
end
if seen then
local _dq=_gW and px2 or d2
if _dq<bkey then
bz,bp,bd2,_aF,bkey=z,p,d2,px2,_dq
end
end
end
end
end
if not bz then return{}end
return{{z=bz,p=bp,d=math.sqrt(bd2),px=_cy and math.sqrt(_aF)or 0}}
end
local cz,cp,_aT,_bl,ckey={},{},{},{},{}
local n=0
for _,z in raw do
if not z.thrall and(z.health==nil or z.health>0)then
local p=Z.Point(z)
local dx,dy,dz=p.X-ox,p.Y-oy,p.Z-oz
local d2=dx*dx+dy*dy+dz*dz
if d2>1 and d2<=_fi then
local seen,px2=true,0
if _cy then
local sp,onScreen=_aM:WorldToViewportPoint(p)
local sx,sy=sp.X-cx,sp.Y-cy
px2=sx*sx+sy*sy
seen=onScreen and sp.Z>0 and px2<=_cy
end
if seen then
n+=1
cz[n],cp[n],_aT[n],_bl[n]=z,p,d2,px2
ckey[n]=_gW and px2 or d2
end
end
end
end
if n==0 then return{}end
if _he then
Z.Ray.FilterDescendantsInstances={_aM,_M("ZY_Effects"),LocalPlayer.Character}
end
local _eK={}
local function _al(i)
local p,alt=cp[i],false
local z=cz[i]
if _he then
if farming and z.cfg and z.cfg.Boss then
p,alt=Z.BossView(_eI,z)
if not p or(p-_eI).Magnitude>_fh then return end
else
local hit=workspace:Raycast(_eI,p-_eI,Z.Ray)
if hit and not Z.Zom.identify(hit.Instance)then return end
end
end
table.insert(_eK,{z=z,p=p,alternate=alt,d=alt and(p-_eI).Magnitude or math.sqrt(_aT[i]),px=_cy and math.sqrt(_bl[i])or 0})
end
if _dR and _dR<=6 then
for _=1,n do
local bi,bk=0,math.huge
for i=1,n do
local k=ckey[i]
if k<bk then bk,bi=k,i end
end
if bi==0 then break end
ckey[bi]=math.huge
_al(bi)
if#_eK>=_dR then break end
end
return _eK
end
local _dd={}
for i=1,n do _dd[i]=i end
table.sort(_dd,function(a,b)return ckey[a]<ckey[b]end)
for _,i in _dd do
_al(i)
if _dR and#_eK>=_dR then break end
end
return _eK
end
function Z.FovTick()
local _fV=State.ShowFov and State.UseFov and(State.SilentAim or State.AutoShoot)
if not Z.Circle and _fV then
local g=Instance.new("ScreenGui")
g.Name="SlimeZDayFov"
g.IgnoreGuiInset=true
g.ResetOnSpawn=false
g.DisplayOrder=50
local f=Instance.new("Frame")
f.AnchorPoint=Vector2.new(0.5,0.5)
f.BackgroundTransparency=1
f.Parent=g
Instance.new("UICorner",f).CornerRadius=UDim.new(1,0)
local s=Instance.new("UIStroke",f)
s.Color=Color3.fromRGB(120,255,150)
s.Thickness=1.5
g.Parent=(gethui and gethui())or game:GetService("CoreGui")
Z.Circle={Gui=g,Frame=f}
end
local c=Z.Circle
if not c then return end
if not Z.Running then
c.Gui:Destroy()
Z.Circle=nil
return
end
local _aU=workspace.CurrentCamera.ViewportSize/2
c.Gui.Enabled=_fV
c.Frame.Position=UDim2.fromOffset(_aU.X,_aU.Y)
c.Frame.Size=UDim2.fromOffset(State.FovRadius*2,State.FovRadius*2)
end
function Z.ReloadTick()
local _hf=State.InstaReload and Z.Running
if _hf then
if LocalPlayer:GetAttribute("ReloadMul")~=0.005 then
Z.OldReloadMul=Z.OldReloadMul or{LocalPlayer:GetAttribute("ReloadMul")}
LocalPlayer:SetAttribute("ReloadMul",0.005)
end
elseif Z.OldReloadMul then
LocalPlayer:SetAttribute("ReloadMul",Z.OldReloadMul[1])
Z.OldReloadMul=nil
end
end
function Z.AntiStunTick()
if State.AntiStun and Z.Running then
if not Z.OldSteadfast then
Z.OldSteadfast={LocalPlayer:GetAttribute("Steadfast")}
end
if LocalPlayer:GetAttribute("Steadfast")~=true then
LocalPlayer:SetAttribute("Steadfast",true)
end
if not Z.KdConns and getconnections then
local _fp=RS:FindFirstChild("Remotes")
local _eR=_fp and _fp:FindFirstChild("PlayerFx")
if _eR then
Z.KdConns={}
for _,c in getconnections(_eR.OnClientEvent)do
local fn=c.Function
if fn and tostring(debug.info(fn,"s")):find("Knockdown")then
table.insert(Z.KdConns,c)
pcall(c.Disable,c)
end
end
end
end
if LocalPlayer:GetAttribute("Floored")then
LocalPlayer:SetAttribute("Floored",nil)
end
if Z.Cam and Z.Cam.floored then
Z.Cam.floored=false
end
local c=LocalPlayer.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
local r=c and c:FindFirstChild("HumanoidRootPart")
if h and h.Health>0 then
if h.PlatformStand then
h.PlatformStand=false
end
local st=h:GetState()
if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.FallingDown or st==Enum.HumanoidStateType.Ragdoll then
pcall(h.ChangeState,h,Enum.HumanoidStateType.GettingUp)
end
if r and r.AssemblyAngularVelocity.Magnitude>5 then
r.AssemblyAngularVelocity=Vector3.zero
end
end
local _ed=LocalPlayer:GetAttribute("SpeedMul")
if type(_ed)=="number" and _ed<1 then
Z.OldSpeedMul=Z.OldSpeedMul or{_ed}
LocalPlayer:SetAttribute("SpeedMul",1)
end
else
if Z.OldSteadfast then
LocalPlayer:SetAttribute("Steadfast",Z.OldSteadfast[1])
Z.OldSteadfast=nil
end
if Z.OldSpeedMul then
LocalPlayer:SetAttribute("SpeedMul",Z.OldSpeedMul[1])
Z.OldSpeedMul=nil
end
if Z.KdConns then
for _,c in Z.KdConns do
pcall(c.Enable,c)
end
Z.KdConns=nil
end
end
end
function Z.Ads(on)
if on then
if not Z.AdsHeld or os.clock()-(Z.AdsAt or 0)>0.4 then
Z.AdsAt=os.clock()
Z.AdsHeld=true
pcall(Z.VI.press,Enum.KeyCode.ButtonL2)
end
elseif Z.AdsHeld then
Z.AdsHeld=false
pcall(Z.VI.release,Enum.KeyCode.ButtonL2)
end
end
function Z.RollBone()
if State.AimPart=="Head" then return "Head" end
if State.AimPart=="Body" then return "Body" end
return math.random(100)<=State.HeadshotChance and "Head" or "Body"
end
function Z.PickTarget(list,_eI,_fh,_he,fov,_co)
local _gY={}
for _,e in list do
if not Z.IsShielded(e.z)then
table.insert(_gY,e)
end
end
if#_gY==0 then return nil end
local a=Z.Aim
local cur=a.Target
local _cW=_co and Z.Prefer and not Z.IsShielded(Z.Prefer)and workspace:GetAttribute("ZY_Phase")=="Hive"
if _cW and _gY[1].d>=14 then
for _,e in _gY do
if e.z==Z.Prefer then return e end
end
end
if _co and _gY[1].d>=14 then
local _aA
for _,e in _gY do
if Z.IsPod(e.z)and(not _aA or e.d<_aA.d)then
_aA=e
end
end
if _aA then return _aA end
end
if _co and _gY[1].d>=12 then
for _,e in _gY do
if Z.IsStaggered(e.z)then return e end
end
end
if cur and not cur.thrall and not Z.IsShielded(cur)and(cur.health==nil or cur.health>0)and cur.position then
local _bp=(cur.position-_eI).Magnitude
local _gV=_co and((_gY[1].d<14 and _bp>20)or(_gY[1].d<10 and _gY[1].d<_bp-5))
if not _gV then
for _,e in _gY do
if e.z==cur then return e end
end
if fov then
local p=Z.PointFor(cur,a.Bone)
local d=(p-_eI).Magnitude
if d>1 and d<=_fh then
local _aM=workspace.CurrentCamera
local vp=_aM.ViewportSize
local sp,onScreen=_aM:WorldToViewportPoint(p)
local sx,sy=sp.X-vp.X*0.5,sp.Y-vp.Y*0.5
local _dc=fov*1.15
if onScreen and sp.Z>0 and(sx*sx+sy*sy)<=_dc*_dc then
local _hd=true
if _he then
Z.Ray.FilterDescendantsInstances={_aM,_M("ZY_Effects"),LocalPlayer.Character}
if cur.cfg and cur.cfg.Boss then
local bp,alt=Z.BossView(_eI,cur,a.Bone)
if bp and(bp-_eI).Magnitude<=_fh then
return{z=cur,p=bp,alternate=alt,d=(bp-_eI).Magnitude,px=math.sqrt(sx*sx+sy*sy)}
end
_hd=false
else
local hit=workspace:Raycast(_eI,p-_eI,Z.Ray)
_hd=not hit or Z.Zom.identify(hit.Instance)~=nil
end
end
if _hd then
return{z=cur,p=p,alternate=false,d=d,px=math.sqrt(sx*sx+sy*sy)}
end
end
end
end
end
end
if _co and#_gY>1 then
local look=Z.Cam and Z.Cam.aimCFrame and Z.Cam.aimCFrame.LookVector
local _ax,bestScore=_gY[1],math.huge
for _,e in _gY do
local _ge=type(e.z.speed)=="number" and e.z.speed or 0
local score
if e.d<20 then
score=e.d-(_ge>15 and 6 or 0)
else
local _aj=0
if look then
local _gF=(e.p-_eI)
if _gF.Magnitude>0.1 then
_aj=math.acos(math.clamp(look:Dot(_gF.Unit),-1,1))
end
end
score=e.d+_aj*10
end
if score<bestScore then
_ax,bestScore=e,score
end
end
return _ax
end
return _gY[1]
end
function Z.AimPoint(t,_eI,_he,now,dt)
local a=Z.Aim
local z=t.z
local _av,spLabel=Z.SpecialPoint(z,_eI,_he)
a.SpecialBone=spLabel
if not _av then
if t.alternate then
_av=t.p
elseif _he and z.cfg and z.cfg.Boss then
_av=Z.BossView(_eI,z,a.Bone)or t.p
else
_av=Z.PointFor(z,a.Bone)
end
end
local _ge=type(z.speed)=="number" and z.speed>0.5 and z.speed or 0
local yaw=type(z.yaw)=="number" and z.yaw or nil
if _ge>0 and yaw then
_av=_av+Vector3.new(-math.sin(yaw),0,-math.cos(yaw))*(_ge*0.04)
end
local s=now*3.1+a.Seed
local _gv=math.min(0.35,0.06+t.d*0.0025)
local _gu=Vector3.new(math.sin(s)*_gv,math.cos(s*1.37)*_gv*0.65,math.cos(s*0.83)*_gv)
if now>=a.MissNext then
a.MissNext=now+0.28+math.random()*0.18
local _bY=t.d<16 and math.min(96,State.HitChance+8)or State.HitChance
if math.random(100)>_bY then
a.MissUntil=now+0.14+math.random()*0.1
local _gG=(_av-_eI)
local _fW=_gG.Magnitude>0.1 and _gG.Unit:Cross(Vector3.new(0,1,0))or Vector3.new(1,0,0)
if _fW.Magnitude<0.05 then _fW=Vector3.new(1,0,0)else _fW=_fW.Unit end
local _dM=0.9+math.random()*0.8
a.MissTarget=_fW*(math.random(2)==1 and _dM or-_dM)+Vector3.new(0,(math.random()-0.5)*0.7,0)
end
end
local _cK=now<a.MissUntil and(a.MissTarget or Vector3.zero)or Vector3.zero
a.MissOffset=a.MissOffset:Lerp(_cK,1-math.exp(-14*dt))
return _av+_gu+a.MissOffset
end
function Z.SteerCamera(_bE,_gb,dt)
if type(Z.Cam.angles)~="function" then return end
local _br,curPitch=Z.Cam.angles()
local _cM=math.atan2(-_bE.X,-_bE.Z)
local _cL=math.clamp(math.asin(math.clamp(_bE.Y,-1,1)),-1.15,1.15)
local dy=math.atan2(math.sin(_cM-_br),math.cos(_cM-_br))
local dp=_cL-curPitch
local _gS=3.5+_gb*8.5
local _ai=1-math.exp(-_gS*dt)
local _dT=_gS*dt
Z.Cam.assist=Vector2.new(
math.clamp(dy*_ai,-_dT,_dT),
math.clamp(dp*_ai,-_dT*0.75,_dT*0.75)
)
end
Z.Step=function()
if not Z.InMission()or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")or Z.W.blocked or Z.W.sheathed then
Z.ResetAim()
return
end
local now=os.clock()
local a=Z.Aim
local dt=math.clamp(now-(a.LastStep>0 and a.LastStep or now),0.001,0.1)
a.LastStep=now
local aim=Z.Cam.aimCFrame
local _eI,look=aim.Position,aim.LookVector
local wp=Z.W.weapon()
local _fh=math.min(State.MaxDist,(wp and wp.Range)or 300)
local _co=State.AutoFarm and Z.InMission()
local fov=(State.UseFov and not _co)and State.FovRadius or nil
local _he=State.WallCheck or _co
local _dR=(_co and Z.Prefer and workspace:GetAttribute("ZY_Phase")=="Hive")and nil or 6
local list=Z.Targets(_eI,_fh,_he,fov,_dR,_co)
local t=Z.PickTarget(list,_eI,_fh,_he,fov,_co)
if(t and t.z)~=a.Target then
a.Target=t and t.z or nil
a.TargetId=t and t.z.id or nil
a.AcquireAt=now
if t then
local _au=State.ReactionMs*((_co and t.d<16)and 0.55 or 1)
a.FireReadyAt=now+_au*(0.75+math.random()*0.5)*0.001
a.Bone=Z.RollBone()
a.BoneAt=now+1.1+math.random()*0.9
end
elseif t and State.AimPart=="Mixed" and now>=a.BoneAt then
a.Bone=Z.RollBone()
a.BoneAt=now+1.1+math.random()*0.9
end
if not t then
Z.Target=nil
a.Target,a.TargetId,a.Dir=nil,nil,nil
if Z.Cam.assist~=nil and _co then Z.Cam.assist=Vector2.zero end
if Z.Fired and now<a.ReleaseAt and(Z.Mag==nil or Z.Mag>0)then
return
end
if Z.Fired then
Z.W.autoFire=false
Z.Fired=false
end
Z.Ads(false)
return
end
local _ae=Z.AimPoint(t,_eI,_he,now,dt)
local _bE=(_ae-_eI).Unit
local _aN=math.acos(math.clamp(look:Dot(_bE),-1,1))
local _gb=math.clamp(State.AimSmooth,10,100)/100
if _co then
Z.SteerCamera(_bE,_gb,dt)
end
local _dQ=_co and math.rad(28)or math.rad(math.clamp(State.FovRadius*0.16,8,32))
local _bo=a.Dir or look
local _fZ=6+_gb*18
a.Dir=_bo:Lerp(_bE,math.min(1,1-math.exp(-_fZ*dt))).Unit
local _fY=math.acos(math.clamp(a.Dir:Dot(_bE),-1,1))
local _de=_aN<=_dQ
if(State.SilentAim or _co)and _de then
Z.Cam.aimCFrame=CFrame.lookAt(_eI,_eI+a.Dir*100)
end
t.bone=a.SpecialBone or a.Bone
t.turning=_co and not _de
Z.Target=t
local _ex
if State.SilentAim or _co then
_ex=_de and _fY<=math.rad(7)
else
Z.Ray.FilterDescendantsInstances={workspace.CurrentCamera,_M("ZY_Effects"),LocalPlayer.Character}
local hit=workspace:Raycast(_eI,look*_fh,Z.Ray)
_ex=hit~=nil and Z.Zom.identify(hit.Instance)~=nil
end
local _aO=(State.AutoShoot or _co)and _ex and now>=a.FireReadyAt
and(Z.Mag==nil or Z.Mag>0)and not Z.W.readying
if _aO then
Z.W.autoFire=true
Z.Fired=true
a.ReleaseAt=now+0.055+math.random()*0.065
Z.Ads(State.AutoADS and not Z.Fleeing)
return
end
if Z.Fired and now<a.ReleaseAt and(Z.Mag==nil or Z.Mag>0)and _de then
return
end
if Z.Fired then
Z.W.autoFire=false
Z.Fired=false
end
local _eW=State.AutoADS and not Z.Fleeing and(State.AutoShoot or _co)and _de and now>=a.FireReadyAt-0.06
Z.Ads(_eW)
end
function Z.Reload()
local _dM,size=Z.Mag,Z.MagSize
if type(_dM)~="number" or type(size)~="number" or size<=0 or _dM>=size then
Z.EmptyAt,Z.IdleReloadAt=nil,nil
return
end
if not Z.InMission()or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then
Z.EmptyAt,Z.IdleReloadAt=nil,nil
return
end
local now=os.clock()
if _dM<=0 then
Z.IdleReloadAt=nil
if State.InstaReload then
Z.EmptyAt=nil
if now-(Z.LastReload or 0)>0.06 then
Z.LastReload=now
Z.VI.tap(Enum.KeyCode.ButtonX)
end
return
end
Z.EmptyAt=Z.EmptyAt or(now+0.18+math.random()*0.14)
if now>=Z.EmptyAt and now-(Z.LastReload or 0)>0.8 then
Z.LastReload=now
Z.EmptyAt=nil
Z.VI.tap(Enum.KeyCode.ButtonX)
end
return
end
Z.EmptyAt=nil
if _dM<=math.floor(size*0.45)and not Z.Target and not Z.Fired and not Z.W.firing()and not Z.Near(25)then
Z.IdleReloadAt=Z.IdleReloadAt or(now+1.0+math.random()*0.5)
if now>=Z.IdleReloadAt and now-(Z.LastReload or 0)>1.5 then
Z.LastReload=now
Z.IdleReloadAt=nil
Z.VI.tap(Enum.KeyCode.ButtonX)
end
else
Z.IdleReloadAt=nil
end
end
function Z.SpeedUndo()
local h=Z.SpeedHum
if h and h.WalkSpeed==Z.SpeedOut then h.WalkSpeed=Z.SpeedBase end
Z.SpeedHum=nil
end
function Z.SpeedApply()
local c=LocalPlayer.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
if not h or h.Health<=0 then return end
local _ha=h.RootPart and h.RootPart.AssemblyLinearVelocity or Vector3.zero
local _ec=Vector3.new(_ha.X,0,_ha.Z).Magnitude>1
local _eQ=State.MoveSpeed
if Z.Boost or(State.AutoSprint and _ec)then _eQ=math.max(_eQ,160)end
if _eQ<=100 or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then return end
local _at=h.WalkSpeed
local _aS=Z.SprintSpeed*(LocalPlayer:GetAttribute("SpeedMul")or 1)
local _eK=math.min(_at*_eQ/100,_aS)
if _eK<=_at then return end
h.WalkSpeed=_eK
Z.SpeedHum,Z.SpeedBase,Z.SpeedOut=h,_at,h.WalkSpeed
end
function Z.Hook()
local _ce=getgenv()
_ce.__SlimeZDayWC=_ce.__SlimeZDayWC or Z.W.update
local _eH=_ce.__SlimeZDayWC
Z.W.update=function(...)
pcall(Z.SpeedUndo)
_eH(...)
if not Z.Running then
pcall(Z.AntiStunTick)
Z.W.update=_eH
return
end
pcall(Z.SpeedApply)
pcall(Z.AntiStunTick)
pcall(Z.FovApply)
end
_ce.__SlimeZDayAA=_ce.__SlimeZDayAA or Z.AA.update
local _eD=_ce.__SlimeZDayAA
Z.Orig=_eD
if Z.Hud and type(Z.Hud.setAmmo)=="function" then
_ce.__SlimeZDayAmmo=_ce.__SlimeZDayAmmo or Z.Hud.setAmmo
local _eE=_ce.__SlimeZDayAmmo
Z.Hud.setAmmo=function(_dM,reserve,size,...)
Z.Mag,Z.MagSize=_dM,size
return _eE(_dM,reserve,size,...)
end
Z.OrigAmmo=_eE
end
Z.AA.update=function(...)
_eD(...)
if not Z.Running then
Z.AA.update=_eD
if Z.OrigAmmo then Z.Hud.setAmmo=Z.OrigAmmo end
Z.ResetAim()
return
end
if State.AutoReload then pcall(Z.Reload)end
if Z.InMission()and(State.SilentAim or State.AutoShoot or State.AutoFarm)then
local ok=pcall(Z.Step)
if not ok then Z.ResetAim()end
else
Z.ResetAim()
end
end
end
function Z.CamHook()
local _ce=getgenv()
if type(Z.Cam.update)~="function" then return end
_ce.__SlimeZDayCam=_ce.__SlimeZDayCam or Z.Cam.update
local _eD=_ce.__SlimeZDayCam
pcall(function()
for _,v in debug.getupvalues(Z.Cam.pinch)do
if type(v)=="table" and v[1]==3.5 and type(v[2])=="number" then Z.CamLim=v end
end
end)
Z.CamRay=RaycastParams.new()
Z.CamRay.FilterType=Enum.RaycastFilterType.Exclude
Z.Cam.update=function(...)
_eD(...)
if not Z.Running then
Z.Cam.update=_eD
if Z.CamLim then Z.CamLim[2]=26 end
return
end
pcall(Z.CamAfter)
end
end
function Z.FovApply()
if State.CamFov==78 or not Z.Cam then return end
if not Z.Settings then
local m=LocalPlayer.PlayerScripts:FindFirstChild("Settings",true)
Z.Settings=m and m:IsA("ModuleScript")and require(m)or false
end
local _at=78
if Z.Settings and type(Z.Settings.get)=="function" then
local ok,v=pcall(Z.Settings.get,"FieldOfView")
if ok and type(v)=="number" then _at=v end
end
Z.Cam.fov+=State.CamFov-_at
end
function Z.CamAfter()
local C=Z.Cam
if Z.CamLim then Z.CamLim[2]=State.CamMax end
local extra=State.CamZoom
if extra<=0 or C.lobby or C.scene or C.view=="First" or C.scope then return end
extra=extra*(1-0.5*math.clamp(C.aim or 0,0,1))
local _aM=workspace.CurrentCamera
local cf=_aM.CFrame
Z.CamRay.FilterDescendantsInstances={LocalPlayer.Character,workspace:FindFirstChild("ZY_Zombies"),workspace:FindFirstChild("ZY_Effects"),workspace:FindFirstChild("ZY_Telegraphs"),_aM}
local _aq=-cf.LookVector
local hit=workspace:Raycast(cf.Position,_aq*(extra+0.8),Z.CamRay)
local d=hit and math.max(0,(hit.Position-cf.Position).Magnitude-0.8)or extra
if d<0.1 then return end
_aM.CFrame=cf+_aq*d
_aM.Focus=_aM.CFrame
end
function Z.Near(_fh,skipShield)
local _fC=Z.Root()
if not _fC then return nil end
local ok,list=pcall(Z.Targets,_fC.Position,_fh,false)
if not ok or not list then return nil end
if not skipShield then return list[1]end
for _,e in list do
if not Z.IsShielded(e.z)then return e end
end
return nil
end
function Z.Skills()
if not Z.InMission()or not Z.Root()then return end
if LocalPlayer:GetAttribute("Downed")then return end
local now=os.clock()
local _eg=Z.Near(State.SkillRange)
if not _eg then return end
if State.AutoQ and now-Z.LastQ>1.5 and workspace:GetServerTimeNow()>=(LocalPlayer:GetAttribute("AbilityQReady")or 0)then
Z.LastQ=now
pcall(Z.VI.tap,Enum.KeyCode.ButtonL1)
end
if State.AutoE and now-Z.LastE>2 then
local cfg=Z.Abil and Z.Abil[LocalPlayer:GetAttribute("AbilityE")or""]
local _ei=(type(cfg)=="table" and cfg.Charge)or 100
if(LocalPlayer:GetAttribute("AbilityCharge")or 0)>=_ei then
Z.LastE=now
pcall(Z.VI.tap,Enum.KeyCode.DPadUp)
end
end
if State.AutoGadget and now-Z.LastG>2 and(LocalPlayer:GetAttribute("GadgetCharges")or 0)>0 then
Z.LastG=now
pcall(Z.VI.press,Enum.KeyCode.ButtonR1)
task.wait(0.12)
pcall(Z.VI.release,Enum.KeyCode.ButtonR1)
end
end
Z.DpsCards={
Damage=30,FireRate=29,Pierce=28,Explosive=27,Lightning=26,
Headshot=25,Overdrive=24,Rampage=23,Volatile=22,Execute=21,
Focus=20,Fire=19,Static=18,Drone=17,Giant=16,
Magazine=15,Reload=14,Momentum=13,Blade=12,Gadget=11,
Speed=9,Frost=8,Leech=7,Vitality=5,Armor=4,LastStand=3,Scavenger=2,
}
function Z.OnDraft(id,choices,only)
if not(State.AutoPick or State.AutoFarm)or type(choices)~="table" then return end
local _ax,bestScore=nil,-1
if type(only)=="number" and choices[only]then
_ax=only
else
for i,c in choices do
local r=type(c)=="table" and Z.Rar and Z.Rar[c[2]]
local _eC=(r and r.Order)or 0
local _bN=type(c)=="table" and(Z.DpsCards[c[1]]or 0)or 0
local score=_eC*100+_bN
if score>bestScore then _ax,bestScore=i,score end
end
end
if not _ax then return end
task.wait(1.05)
local _gN=10
local _go=0.3
for _=1,_gN do
if not(State.AutoPick or State.AutoFarm)then return end
local ok=pcall(Z.Up.choose,_ax)
task.wait(_go)
if ok and not Z.Up.isOpen()then
Z.Picks+=1
return
end
end
end
function Z.Replay()
local m=LocalPlayer.PlayerGui:FindFirstChild("ZY_Mission")
local _fw=m and m:FindFirstChild("Results")
local _aG=_fw and _fw:FindFirstChild("Replay",true)
if workspace:GetAttribute("ZY_Phase")~="Over" then
Z.ReplayFor=nil
return
end
if not(_fw and _fw.Visible and _aG and _aG.Visible)then return end
Z.ReplayFor=Z.ReplayFor or os.clock()
local _bC=State.ReplayDelay
if Z.ReplayFor==true or os.clock()-Z.ReplayFor<_bC then return end
Z.ReplayFor=true
if firesignal then
pcall(firesignal,_aG.Activated)
else
for _,c in getconnections(_aG.Activated)do pcall(c.Fire,c)end
end
Z.Replays+=1
end
function Z.Continue()
if workspace:GetAttribute("ZY_Rest")~=true or os.clock()-Z.LastRest<2 then return end
local g=LocalPlayer.PlayerGui:FindFirstChild("ZY_Rest")
local f=g and g:FindFirstChildWhichIsA("GuiObject")
if f and f.Visible then
Z.LastRest=os.clock()
pcall(Z.VI.tap,Enum.KeyCode.Return)
end
end
function Z.EspTick()
local _do=Z._espKeep
table.clear(_do)
local n=0
if State.ESP and Z.InMission()then
local _fC=Z.Root()
local from=_fC and _fC.Position or workspace.CurrentCamera.CFrame.Position
local fx,fy,fz=from.X,from.Y,from.Z
local _aH=Z._espBuf
table.clear(_aH)
local _eg={}
for _,z in Z.Zom.targets(_aH)do
if z.model and z.position and(z.health==nil or z.health>0)then
local zp=z.position
local dx,dy,dz=zp.X-fx,zp.Y-fy,zp.Z-fz
table.insert(_eg,{m=z.model,d2=dx*dx+dy*dy+dz*dz})
end
end
if#_eg>30 then
table.sort(_eg,function(x,y)return x.d2<y.d2 end)
end
for i=1,math.min(#_eg,30)do _do[_eg[i].m]=true n+=1 end
end
for model,h in Z.Esp do
if not _do[model]or not model.Parent then
pcall(h.Destroy,h)
Z.Esp[model]=nil
end
end
for model in _do do
if not Z.Esp[model]then
local h=Instance.new("Highlight")
h.Name="SlimeZDayESP"
h.FillColor=Color3.fromRGB(255,60,60)
h.OutlineColor=Color3.fromRGB(255,255,255)
h.FillTransparency=0.6
h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
h.Adornee=model
h.Parent=model
Z.Esp[model]=h
end
end
Z.EspCount=n
end
function Z.Start()
local _gN=0
while Z.Running and not Z.Load()do
_gN+=1
Z.Status=string.format("Waiting for the game to load (%d)",_gN)
task.wait(2)
end
if not Z.Running then return end
Z.Hook()
pcall(Z.CamHook)
pcall(function()
Z.DraftConn=RS:WaitForChild("Remotes"):WaitForChild("UpgradeDraft").OnClientEvent:Connect(function(...)
Z.OnDraft(...)
end)
end)
Z.FloorConn=LocalPlayer:GetAttributeChangedSignal("Floored"):Connect(function()
if State.AntiStun and Z.Running then
pcall(Z.AntiStunTick)
end
end)
task.spawn(function()
while Z.Running do
pcall(Z.Skills)
if State.AutoReplay then pcall(Z.Replay)end
if State.AutoContinue then pcall(Z.Continue)end
local t=Z.Target
if not(State.SilentAim or State.AutoShoot or State.AutoFarm)then
Z.Status="Idle"
elseif t and t.z and t.z.cfg then
local name=tostring(t.z.cfg.Name or t.z.cfg.Kind or "Zombie")
Z.Status=t.turning
and string.format("Turning to %s (%d studs)",name,math.floor(t.d))
or string.format("Target: %s [%s] (%d studs)",name,tostring(t.bone or State.AimPart),math.floor(t.d))
else
Z.Status=Z.InMission()and "Searching for zombies" or "Waiting for a mission"
end
task.wait(0.25)
end
if Z.DraftConn then Z.DraftConn:Disconnect()end
if Z.FloorConn then Z.FloorConn:Disconnect()Z.FloorConn=nil end
end)
task.spawn(function()
while Z.Running do
pcall(Z.EspTick)
task.wait(0.3)
end
State.ESP=false
pcall(Z.EspTick)
end)
end
local Gym={Status="Idle",Taps=0,Rebirths=0,LastTap=0,LastPrompt=0,LastRebirth=0}
getgenv().SlimeZDay.Gym=Gym
function Gym.Char()
local c=LocalPlayer.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
local r=c and c:FindFirstChild("HumanoidRootPart")
if not h or not r or h.Health<=0 then return nil end
return c,h,r
end
function Gym.Info()
local s=LocalPlayer:GetAttribute("Strength")or 0
local _dL=LocalPlayer:GetAttribute("StrengthLevel")or 0
local at=LocalPlayer:GetAttribute("RebirthAt")or 10
local reb=LocalPlayer:GetAttribute("Rebirths")or 0
return s,_dL,at,reb
end
function Gym.Prompt(s)
local pa=s:FindFirstChild("PromptAt")
local tp=pa and pa:FindFirstChild("TrainPrompt")
if not tp or not tp.Enabled or tp.ActionText~="TRAIN" then return nil end
return tp,pa.WorldPosition
end
function Gym.Station(_fC)
local _ax,_aB,bestD
for _,s in _a:GetTagged("GymStation")do
local tp,pos=Gym.Prompt(s)
if tp then
local d=(pos-_fC.Position).Magnitude
if not bestD or d<bestD then _ax,_aB,bestD=tp,pos,d end
end
end
return _ax,_aB,bestD
end
function Gym.Train()
local c,h,r=Gym.Char()
if not c then Gym.Status="Waiting for your character" return end
if c:GetAttribute("Curling")==true then
local _,_dL,at=Gym.Info()
if _dL>=at then
Gym.Status="Strength maxed, rebirth to go on"
return
end
Gym.Status="Training"
local now=os.clock()
if now-Gym.LastTap>=0.17 then
Gym.LastTap=now
Z.VI.tap(Enum.KeyCode.ButtonA)
Gym.Taps+=1
end
return
end
local tp,pos=Gym.Station(r)
if not tp then Gym.Status="No free weights here (go to the HQ gym)" return end
local _cs=(pos-r.Position)*Vector3.new(1,0,1)
if _cs.Magnitude>5 then
Gym.Status="Moving to the weights"
local goal=CFrame.new(pos.X,r.Position.Y,pos.Z)*r.CFrame.Rotation
local tw=_F:Create(r,TweenInfo.new(_cs.Magnitude/60,Enum.EasingStyle.Linear),{CFrame=goal})
tw:Play()
local t0=os.clock()
while tw.PlaybackState==Enum.PlaybackState.Playing and os.clock()-t0<5 do
if not State.AutoGym or not Z.Running or h.Health<=0 then tw:Cancel()break end
task.wait(0.05)
end
r.AssemblyLinearVelocity=Vector3.zero
return
end
if os.clock()-Gym.LastPrompt<1.5 then return end
Gym.LastPrompt=os.clock()
Gym.Status="Starting a set"
if fireproximityprompt then
fireproximityprompt(tp)
else
tp:InputHoldBegin()
task.wait(0.1)
tp:InputHoldEnd()
end
end
function Gym.Button()
local g=LocalPlayer.PlayerGui:FindFirstChild("ZY_Gym")
if not g then return nil end
local _dI
for _,b in g:GetDescendants()do
if b:IsA("TextButton")then
local t=tostring(b.Text)
if(t=="REBIRTH!" or t=="CONFIRM?" or t:find("^REBIRTH"))and b.AbsoluteSize.X>=220 then
return b
end
if b.Size==UDim2.fromOffset(380,66)then _dI=_dI or b end
end
end
return _dI
end
function Gym.Press(b)
if firesignal then
firesignal(b.Activated)
else
for _,cn in getconnections(b.Activated)do cn:Fire()end
end
end
function Gym.Rebirth()
local _,_dL,at,reb=Gym.Info()
if _dL<at or reb>=120 or os.clock()-Gym.LastRebirth<6 then return end
local b=Gym.Button()
if not b then return end
Gym.LastRebirth=os.clock()
Gym.Status="Rebirthing"
Gym.Press(b)
task.wait(0.4)
Gym.Press(b)
local t=os.clock()
while os.clock()-t<5 and(LocalPlayer:GetAttribute("Rebirths")or 0)<=reb do task.wait(0.1)end
if(LocalPlayer:GetAttribute("Rebirths")or 0)>reb then Gym.Rebirths+=1 end
end
function Gym.Start()
task.spawn(function()
while Z.Running do
if State.AutoRebirth and Z.VI then pcall(Gym.Rebirth)end
if State.AutoGym and Z.VI then
local ok,err=pcall(Gym.Train)
if not ok then Gym.Status="Error: "..tostring(err)end
else
if not State.AutoRebirth then Gym.Status="Idle" end
end
task.wait(State.AutoGym and 0.02 or 0.1)
end
end)
end
local function _j(r,gp)
r.CFrame=CFrame.new(gp)*r.CFrame.Rotation
r.AssemblyLinearVelocity=Vector3.zero
end
local Farm={
Status="Idle",Extra="Idle",Joins=0,Boards=0,Ends=0,Revives=0,AllyRevives=0,Claims=0,Opened=0,Bought=0,
LastJoin=0,LastEnd=0,LastBoard=0,LastRevive=0,LastAllyRevive={},LastDaily=0,LastQuest=0,LastCrate=0,LastSwap=0,
Escapes=0,LastEscape=0,StrafeDir=1,
Nav={
Active=false,PathReq=0,Computing=false,Stage=0,GroundCache={},
Stats={Distance=0,Backwards=0,StuckSeconds=0,Paths=0,Resets=0,Changes=0,Reversals=0},
},
Missions={IRONGATE="Bunker",DEADWELL="Oilfield",WHITEOUT="Pass",MELTDOWN="Lab",CRADLE="Cradle",ERUPTION="Island",["THE GAUNTLET"]="Stadium"},
MissionNames={"IRONGATE","DEADWELL","WHITEOUT","MELTDOWN","CRADLE","ERUPTION","THE GAUNTLET"},
Obj={Advance=true,Plant=true,Override=true,Fuse=true,Hold=true,Hive=true,Sneak=true,Defend=true,Assault=true},
Evacs={Inbound=true,Board=true,Escape=true},
Plants=0,LastHold=0,
Levels={Normal=1,Hard=2,Nightmare=3,Extinction=4},
Kinds={"Standard","Military","Prototype","Mutagen","Mythic"},
Prices={Standard=1000,Military=2500,Prototype=6000,Mutagen=20000},
Fight={Prepare=true,Wave=true,Break=true,Advance=true,Fight=true,Hold=true,Boss=true},
Hazards={},Waves={},Gone={},Hurts={},HurtBy={},Dodges=0,Dodging=0,Looted=0,LootSkip={},
}
getgenv().SlimeZDay.Farm=Farm
function Farm.Remote(name)
local _aJ=Farm.RemCache and Farm.RemCache[name]
if _aJ and _aJ.Parent then return _aJ end
_z=_z or RS:WaitForChild("Remotes")
local r=_z:FindFirstChild(name)
if r then
Farm.RemCache=Farm.RemCache or{}
Farm.RemCache[name]=r
end
return r
end
function Farm.Phase()
return workspace:GetAttribute("ZY_Phase")
end
function Farm.InHq()
return Farm.Phase()=="Lobby"
end
function Farm.Press(b)
if firesignal then
firesignal(b.Activated)
else
for _,cn in getconnections(b.Activated)do cn:Fire()end
end
end
function Farm.Level(_eb)
local _hf=Farm.Levels[State.FarmLevel]or 1
local _bK=0
for part in string.gmatch(LocalPlayer:GetAttribute("Completed")or"","[^,]+")do
local k,v=string.match(part,"^(%w+)=(%d+)$")
if k==_eb then _bK=tonumber(v)end
end
local _dL=1
for l=2,_hf do
if _bK>=2^(l-2)and(l<4 or(LocalPlayer:GetAttribute("Level")or 0)>=10)then _dL=l end
end
return _dL
end
function Farm.MissionList()
local ok,M=pcall(function()return require(RS.Shared.Config.Missions)end)
if not ok or type(M)~="table" then return Farm.MissionNames end
local _bj={}
local _ev,Q=pcall(function()return require(RS.Shared.Config.Conquest)end)
if _ev and type(Q)=="table" and type(Q.Maps)=="table" then
for _,cid in Q.Maps do _bj[cid]=true end
end
local list,seen={},{}
for _,n in Farm.MissionNames do
local id=Farm.Missions[n]
if M[id]and not M[id].Off then table.insert(list,n)seen[id]=true end
end
for id,cfg in M do
if type(cfg)=="table" and not seen[id]and not cfg.Off and not cfg.Raid and cfg.Kind~="TUTORIAL"
and not _bj[id]and not(type(cfg.Words)=="table" and cfg.Words.Mode=="CONQUEST")
and type(cfg.Name)=="string" then
Farm.Missions[cfg.Name]=id
table.insert(list,cfg.Name)
end
end
return list
end
function Farm.OnScreen(g)
while g and g:IsA("GuiObject")do
if not g.Visible then return false end
g=g.Parent
end
return true
end
function Farm.SoloButton()
local g=LocalPlayer.PlayerGui:FindFirstChild("ZY_Play")
local list={}
for _,l in(g and g:GetDescendants()or{})do
if l:IsA("TextLabel")and l.Text=="PLAY SOLO" then
local b=l:FindFirstAncestorWhichIsA("TextButton")
if b and b.AbsoluteSize.X>120 and b.AbsoluteSize.X<1000 and Farm.OnScreen(b)and not table.find(list,b)then table.insert(list,b)end
end
end
table.sort(list,function(x,y)return x.AbsoluteSize.X>y.AbsoluteSize.X end)
Farm.Tries=(Farm.Tries or 0)+1
return list[(Farm.Tries-1)%math.max(#list,1)+1],#list
end
function Farm.Join()
if os.clock()-Farm.LastJoin<12 then return end
Farm.LastJoin=os.clock()
local _eb=Farm.Missions[State.FarmMission]or "Bunker"
if not Farm.MissionsCfg then
local _es,M=pcall(require,RS.Shared.Config.Missions)
if _es and type(M)=="table" then Farm.MissionsCfg=M end
end
local M=Farm.MissionsCfg
local cfg=M and M[_eb]or nil
local _gM=cfg and cfg.Trials
if cfg and cfg.MinLevel and(LocalPlayer:GetAttribute("Level")or 0)<cfg.MinLevel then
Farm.Status=string.format("%s needs level %d",State.FarmMission,cfg.MinLevel)
return
end
if cfg and cfg.Daily and(LocalPlayer:GetAttribute("Completed")or"")==""then
Farm.Status=State.FarmMission.." opens after you clear any mission"
return
end
local _dL=_gM and 1 or Farm.Level(_eb)
Farm.Status=string.format("Starting %s (level %d)",State.FarmMission,_dL)
Farm.PlayMod=Farm.PlayMod or require(LocalPlayer.PlayerScripts.Client.Play)
local Play=Farm.PlayMod
Play.open()
task.wait(0.4)
if _gM then Play.pick("Trials")else Play.pick(_eb,_dL)end
task.wait(0.5)
local _gc,n=Farm.SoloButton()
if not _gc then
Farm.Status="Play menu not found, retrying"
pcall(Play.close)
return
end
Farm.Press(_gc)
Farm.Joins+=1
Farm.Status=string.format("Waiting for the teleport (button %d/%d)",(Farm.Tries-1)%n+1,n)
end
function Farm.Char()
local c=LocalPlayer.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
local r=c and c:FindFirstChild("HumanoidRootPart")
if not h or not r or h.Health<=0 then return nil end
return h,r
end
function Farm.Params(extra)
local ch=LocalPlayer.Character
local _hp=_M("ZY_Zombies")
local fx=_M("ZY_Effects")
local tg=_M("ZY_Telegraphs")
local _aM=workspace.CurrentCamera
if not extra then
local p=Farm._rayParams
if not p then
p=RaycastParams.new()
p.FilterType=Enum.RaycastFilterType.Exclude
p.RespectCanCollide=true
Farm._rayParams=p
end
if Farm._rayCh~=ch or Farm._rayZom~=_hp or Farm._rayFx~=fx or Farm._rayTg~=tg or Farm._rayCam~=_aM then
Farm._rayCh,Farm._rayZom,Farm._rayFx,Farm._rayTg,Farm._rayCam=ch,_hp,fx,tg,_aM
p.FilterDescendantsInstances={ch,_hp,fx,tg,_aM}
end
return p
end
local p=RaycastParams.new()
p.FilterType=Enum.RaycastFilterType.Exclude
local list={ch,_hp,fx,tg,_aM}
for _,x in extra do table.insert(list,x)end
p.FilterDescendantsInstances=list
p.RespectCanCollide=true
return p
end
function Farm.FloorBelow(pos,maxUp,extra)
local p=Farm.Params(extra)
local hit=workspace:Raycast(pos+Vector3.new(0,maxUp or 4.5,0),Vector3.new(0,-60,0),p)
if not hit then
hit=workspace:Raycast(pos+Vector3.new(0,12,0),Vector3.new(0,-70,0),p)
end
return hit and(hit.Position+_I)or pos,hit
end
function Farm.Ground(pos,extra)
local gp=Farm.FloorBelow(pos,6,extra)
return gp
end
function Farm.CeilingClearance(pos,maxCheck)
local _dD=maxCheck or 30
local p=Farm.Params()
local _eI=pos+Vector3.new(0,1,0)
local dir=Vector3.new(0,_dD,0)
local ok,hit=pcall(workspace.Spherecast,workspace,_eI,0.9,dir,p)
if not ok then hit=workspace:Raycast(_eI,dir,p)end
return hit and math.max(0,hit.Position.Y-pos.Y)or _dD
end
function Farm.FlatSpotOk(gp)
local p=Farm.Params()
local _bM=Vector3.new(0,-7,0)
for _,o in{Vector3.new(1.5,0,0),Vector3.new(-1.5,0,0),Vector3.new(0,0,1.5),Vector3.new(0,0,-1.5)}do
local hit=workspace:Raycast(gp+o+Vector3.new(0,2,0),_bM,p)
if not hit or hit.Normal.Y<0.72 or math.abs((hit.Position.Y+3)-gp.Y)>1.2 then
return false
end
end
return true
end
function Farm.Clear(from,to)
local dx,dz=to.X-from.X,to.Z-from.Z
local _ct=dx*dx+dz*dz
if _ct<1 then return true end
local p=Farm.Params()
local dy=math.clamp(to.Y-from.Y,-3,3)
local dir=Vector3.new(dx,dy,dz)
local _dK=from+Vector3.new(0,-1.5,0)
local _eq,hit1=pcall(workspace.Spherecast,workspace,_dK,0.75,dir,p)
if not _eq then hit1=workspace:Raycast(_dK,dir,p)end
if hit1 then return false end
local _dU=from+Vector3.new(0,0.2,0)
local _er,hit2=pcall(workspace.Spherecast,workspace,_dU,1.0,dir,p)
if not _er then hit2=workspace:Raycast(_dU,dir,p)end
if hit2 then return false end
local _cv=math.sqrt(_ct)
if _cv>5 then
local _gr=math.min(4,math.max(1,math.floor(_cv/8)))
for i=1,_gr do
local t=i/(_gr+1)
local pt=from:Lerp(to,t)
local fl=workspace:Raycast(pt+Vector3.new(0,2.5,0),Vector3.new(0,-8,0),p)
if not fl or fl.Position.Y<pt.Y-6.5 or fl.Position.Y>pt.Y+2.2 then
return false
end
end
end
return true
end
function Farm.Route()
local _dN=workspace:FindFirstChild(tostring(workspace:GetAttribute("ZY_Map")))
if Farm.RouteMap==_dN and(Farm.RoutePts or os.clock()<(Farm.RouteCheck or 0))then return Farm.RoutePts end
Farm.RouteCheck=os.clock()+1
Farm.RouteMap,Farm.RoutePts=_dN,nil
local f=_dN and _dN:FindFirstChild("Route")
if not f then return nil end
local parts={}
for _,c in f:GetChildren()do
if c:IsA("BasePart")and tonumber(c.Name)then table.insert(parts,c)end
end
table.sort(parts,function(a,b)return tonumber(a.Name)<tonumber(b.Name)end)
if#parts<2 then return nil end
local pts,acc={},0
for i,c in parts do
if i>1 then acc+=(c.Position-parts[i-1].Position).Magnitude end
pts[i]={p=c.Position,s=acc}
end
Farm.RoutePts=pts
return pts
end
function Farm.RouteAt(pts,pos)
local _ay,bs=math.huge,0
local px,py,pz=pos.X,pos.Y,pos.Z
for i=1,#pts-1 do
local a,b=pts[i].p,pts[i+1].p
local _Q,abz=b.X-a.X,b.Z-a.Z
local _an,apz=px-a.X,pz-a.Z
local _dB=_Q*_Q+abz*abz
local t=_dB>0 and math.clamp((_an*_Q+apz*abz)/_dB,0,1)or 0
local dx,dz=_an-_Q*t,apz-abz*t
local dy=py-(a.Y+(b.Y-a.Y)*t)
local d2=dx*dx+dz*dz+dy*dy*4
if d2<_ay then _ay,bs=d2,pts[i].s+t*(pts[i+1].s-pts[i].s)end
end
return bs,math.sqrt(_ay)
end
function Farm.RoutePoint(pts,s)
for i=1,#pts-1 do
if s<=pts[i+1].s or i==#pts-1 then
local t=(s-pts[i].s)/math.max(pts[i+1].s-pts[i].s,0.01)
return pts[i].p:Lerp(pts[i+1].p,math.clamp(t,0,1))
end
end
return pts[1].p
end
do
local _ef=Farm.Nav
local eye=Vector3.new(0,1.5,0)
local _bM=Vector3.new(0,-9,0)
local function _cs(v)
return v*_k
end
local function _gJ(_bD)
local v=_cs(_bD)
return v.Magnitude>0.01 and v.Unit or nil
end
local function _aP()
_ef.PathReq+=1
Farm.Path=nil
_ef.Retry,_ef.Attempts=nil,0
end
local function _fx()
_aP()
_ef.Sub,_ef.LastDir,_ef.Side,_ef.LockUntil=nil,nil,nil,nil
_ef.LastPos,_ef.LastDistance,_ef.Waypoint=nil,nil,nil
_ef.NextPlan,_ef.NextSample,_ef.Stage=0,0,0
_ef.Best,_ef.BestPos,_ef.StallAt,_ef.LastSafe,_ef.Waiting=nil,nil,nil,nil,nil
_ef.Escape,_ef.NextEscape,_ef.Jump=nil,0,nil
_ef.Bad,_ef.GroundCache={},{}
end
function Farm.ResetNav()
_fx()
_ef.Trip,_ef.Root,_ef.RawGoal,_ef.Active=nil,nil,nil,false
_ef.Guide,_ef.Moving,_ef.Paused=nil,false,false
_ef.OriginGoal,_ef.Mode,_ef.Reason,_ef.LastPos=nil,nil,nil,nil
Farm.Sweep,Farm.ObjReachedAt,Farm.IdleObjAt=nil,nil,nil
Farm.LootFor,Farm.LootLimit=nil,nil
Farm.Kiting,Farm.AdvanceKite=false,false
end
local function ground(p,now)
local cache=_ef.GroundCache
if now>=(_ef.CacheUntil or 0)then
table.clear(cache)
_ef.CacheUntil=now+0.15
end
local q=cache[p]
if q then return q end
local gp,hit=Farm.FloorBelow(p,4)
if not hit or hit.Normal.Y<0.72 or math.abs(gp.Y-p.Y)>7 or Farm.InsideBounds(gp)then return nil end
cache[p]=gp
return gp
end
local function _bw(p,seconds)
return State.AutoDodge and Farm.Threat(p,2,seconds)
end
function Farm.WalkClear(a,b)
local d=_cs(b-a)
if d.Magnitude<0.1 then return math.abs(a.Y-b.Y)<=2 end
local _bX=Vector3.new(-d.Z,0,d.X).Unit*1.35
local _eO=Farm.Params()
local _dF=b-a
if workspace:Spherecast(a-eye,0.75,_dF,_eO)
or workspace:Spherecast(a+Vector3.new(0,0.6,0),1,_dF,_eO)then return false end
local _bk=math.ceil(d.Magnitude/4)
local y=a.Y
for i=1,_bk do
local p=a:Lerp(b,i/_bk)
for _fW=-1,1 do
local floor=workspace:Raycast(p+_bX*_fW+eye,_bM,_eO)
if not floor or floor.Normal.Y<0.72 or math.abs(floor.Position.Y+3-p.Y)>1.8 then return false end
if _fW==0 then
if math.abs(floor.Position.Y+3-y)>2.25 then return false end
y=floor.Position.Y+3
end
end
if _bw(p,1.5)then return false end
end
return true
end
local function _dm(pos,dir,now)
local fp=Farm.Params()
local _dJ=workspace:Raycast(pos-eye,dir*5,fp)
if not _dJ or _dJ.Normal.Y>0.6 then return nil end
local p=ground(pos+dir*(_dJ.Distance+4),now)
if not p or math.abs(p.Y-pos.Y)>2.5 or _bw(p,1.5)or not Farm.FlatSpotOk(p)then return nil end
if workspace:Raycast(pos,dir*(_dJ.Distance+1),fp)
or Farm.CeilingClearance(pos,8)<6 or Farm.CeilingClearance(p,8)<5
or workspace:Spherecast(pos+_I,1,p-pos,fp)then return nil end
return p
end
local function _gq(pos,dir)
if Farm.CeilingClearance(pos,8)<6 then return end
local fp=Farm.Params()
local _fW=Vector3.new(-dir.Z,0,dir.X)
for _,_cT in{dir,(dir+_fW*0.58).Unit,(dir-_fW*0.58).Unit,_fW,-_fW}do
for _,span in{5,7,8,11}do
local _go=_cT*span
local p,floor=Farm.FloorBelow(pos+_go,2)
local _bQ=pos.Y-p.Y
if not floor or floor.Normal.Y<0.72 or _bQ<1 or _bQ>10 then continue end
if Farm.InsideBounds(p)or not Farm.FlatSpotOk(p)or _bw(p,1.5)
or Farm.SpotClearance(p.X,p.Z)<7 then continue end
local _gH=pos+Vector3.new(0,2,0)
if workspace:Spherecast(_gH,1,_go,fp)or workspace:Spherecast(_gH+_go,0.9,p-(_gH+_go),fp)then continue end
local _gt=true
for i=1,3 do
local q=pos+_go*(i/4)
local _gT,hit=Farm.FloorBelow(q,2)
if not hit or pos.Y-_gT.Y>10 or _gT.Y-pos.Y>2.5 or _bw(_gT,1.5)then
_gt=false
break
end
end
if _gt then return p end
end
end
end
local function _fq(pos,now)
if not _ef.LastDir then return end
if#_ef.Bad>=8 then table.remove(_ef.Bad,1)end
table.insert(_ef.Bad,{pos=pos,dir=_ef.LastDir,expires=now+15})
end
local function failed(pos,dir,now)
for _,_as in _ef.Bad do
if now<_as.expires and(_as.pos-pos).Magnitude<8 and dir:Dot(_as.dir)>0.95 then return true end
end
return false
end
function Farm.RequestPath(start,goal)
local now=os.clock()
if _ef.Computing or now<(_ef.NextPath or 0)then return end
if _ef.Attempts>=3 then return end
_ef.Attempts+=1
_ef.Computing,_ef.NextPath,_ef.Retry=true,now+0.5,goal
_ef.PathReq+=1
local _fv=_ef.PathReq
_ef.Stats.Paths+=1
task.spawn(function()
local pf
local ok,pts=pcall(function()
pf=_u:CreatePath({AgentRadius=1.6,AgentHeight=5,AgentCanJump=true,WaypointSpacing=4})
pf:ComputeAsync(start,goal)
if pf.Status==Enum.PathStatus.Success then return pf:GetWaypoints()end
end)
if pf then pf:Destroy()end
_ef.Computing=false
if _fv~=_ef.PathReq or not _ef.Active then return end
if ok and pts and#pts>=2 and _cs(pts[#pts].Position-goal).Magnitude<=4
and math.abs(pts[#pts].Position.Y-goal.Y)<=5 then
Farm.Path={pts=pts,i=2,goal=goal}
_ef.Attempts,_ef.Retry=0,nil
else
Farm.PathFail=(Farm.PathFail or 0)+1
end
end)
end
local function _cx(pos)
local _eP=Farm.Path
if not _eP then return end
local pts=_eP.pts
while _eP.i<=#pts do
local wp=pts[_eP.i]
local p=wp.Position+_I
local _dn=wp.Action==Enum.PathWaypointAction.Jump
if _dn and not _eP.jumped then
if not _bw(p,1.5)and Farm.CeilingClearance(pos,8)>=5
and Farm.CeilingClearance(p,8)>=5 then
_eP.jumped=true
return p,"Jump",true
end
break
end
if _cs(p-pos).Magnitude>2.6 or math.abs(p.Y-pos.Y)>3.5 then
if _cs(p-pos).Magnitude<0.6 and not _dn and math.abs(p.Y-pos.Y)>3.5 then break end
if _bw(p,1.5)or _bw(pos:Lerp(p,0.5),1.5)then break end
for j=_eP.i+1,math.min(_eP.i+3,#pts)do
if pts[j].Action==Enum.PathWaypointAction.Jump then break end
local q=pts[j].Position+_I
if not Farm.WalkClear(pos,q)then break end
_eP.i,p=j,q
end
return p,"Path"
end
_eP.jumped=nil
_eP.i+=1
end
Farm.Path=nil
end
local function _gU(_gO,pos)
local pts=Farm.Route()
local remaining=_cs(_gO.goal-pos).Magnitude
local _bt,offset,goalS,gap
if pts then
_bt,offset=Farm.RouteAt(pts,pos)
goalS,gap=Farm.RouteAt(pts,_gO.goal)
end
if pts and gap<=60 and offset<=40 and math.abs(goalS-_bt)>3 and remaining>12 then
if not _gO.sign then _gO.sign=goalS>=_bt and 1 or-1 end
if(goalS-_bt)*_gO.sign>0 then
_gO.route,_gO.s,_gO.goalS=pts,_bt,goalS
_gO.furthest=math.max(_gO.furthest or-math.huge,_bt*_gO.sign)
remaining=(goalS-_bt)*_gO.sign+_cs(Farm.RoutePoint(pts,goalS)-_gO.goal).Magnitude
_gO.remaining=remaining
return
end
end
_gO.route,_gO.remaining=nil,remaining
end
local function _ab(pos,goal,_bH)
local _gO=_ef.Mode=="travel" and _ef.Trip or _ef.Guide
if _gO and _gO.route then
local sign=_gO.sign
local _at=math.max(_gO.s*sign,math.min(_gO.furthest-6,_gO.s*sign+6))
local s=sign*math.min(_at+_bH,_gO.goalS*sign)
return Farm.RoutePoint(_gO.route,s)+_I
end
local _bD=goal-pos
return pos:Lerp(goal,math.min(1,_bH/math.max(_cs(_bD).Magnitude,0.01)))
end
local function _cg(h,pos,dir,now)
if not State.CornerEscape or not _ef.Trip then return nil end
if now<_ef.NextEscape then
if _ef.Escape and not _bw(_ef.Escape,1.5)then return _ef.Escape end
return nil
end
_ef.NextEscape=now+0.2
local _eZ=_ef.Escape
_ef.Escape=nil
local _eg=Farm.SpotClearance(pos.X,pos.Z)
if _eg>15 or not Farm.IsCornered(h,{Position=pos})then return nil end
local _bn=h.Health<h.MaxHealth*0.35
local _fW=Vector3.new(-dir.Z,0,dir.X)
local _aR={}
local function _Y(offset)
local p=ground(pos+offset,now)
if not p or not Farm.WalkClear(pos,p)then return end
local _cz=Farm.SpotClearance(p.X,p.Z)
local _fO=Farm.SegmentZombieClearance(pos.X,pos.Z,p.X,p.Z)
if _fO<5 and not(_eg<6 and _cz>_eg+4)then return end
if _cz>=8 or _cz>_eg+2 then
local _gp=_cs(p-pos)
local _ag=_gp.Magnitude>0.1 and _gp.Unit:Dot(dir)or 0
local rank=math.min(24,_cz)*2.5+math.min(16,_fO)*2.0+_ag*(_bn and-2 or 3)
table.insert(_aR,{p=p,rank=rank})
end
end
for _,_bG in{10,15}do
for k=1,8 do _Y(_d[k]*_bG)end
end
_Y(-dir*12+_fW*6)
_Y(-dir*12-_fW*6)
table.sort(_aR,function(a,b)return a.rank>b.rank end)
local _ax,score
for i=1,math.min(4,#_aR)do
local c=_aR[i]
local r=c.rank+Farm.OpenExits(c.p)*6
if not score or r>score then _ax,score=c.p,r end
end
if _ax then
if not _eZ then Farm.Escapes+=1 end
_ef.Escape=_ax
_aP()
end
return _ax
end
local function _eS(pos,goal,dir,_bH,now)
local _fA=Vector3.new(-dir.Z,0,dir.X)
local _ax,score,bestSide
local _dE=_ef.Stage>=1 or _bH<12
local look=math.min(_bH,_dE and 8 or 36)
local _cr=_ef.Side or 1
local _dH=_ef.Side and now<_ef.LockUntil
local function _gP(d,dx)
local _aU=d==0 and pos or _ab(pos,goal,d)
local p=ground(_aU+_fA*dx,now)
if not p then return end
local _go=_cs(p-pos)
local _dB=_go.Magnitude
if _dB<0.4 then return end
local _cT=_go.Unit
if failed(pos,_cT,now)or not Farm.WalkClear(pos,p)then return end
local _cb=Farm.SpotClearance(p.X,p.Z)
local _fQ=Farm.SegmentZombieClearance(pos.X,pos.Z,p.X,p.Z)
local _cz=math.min(_cb,_fQ)
local _ag=math.clamp(_cT:Dot(dir),0,1)
local _ga=_ef.LastDir and math.max(0,_cT:Dot(_ef.LastDir))or _ag
if dx==0 and d==look and _cz>18 and _ag>0.95 and not _dH then
_ax,score,bestSide=p,120,0
return
end
local _ej=_ab(pos,goal,math.min(_bH,d+8))
local _ey=ground(_ej,now)
local open=_ey and Farm.WalkClear(p,_ey)and 1 or 0
local _gd=math.clamp(Farm.CeilingClearance(p,6)/6,0,1)
if _gd<0.5 then return end
if _cz<11 and _ef.Trip then return end
local _bb=25*math.clamp((_cz-10)/14,0,1)
local rank=32*_ag*math.min(1,d/look)+22*open+12*_gd
+_bb+10*_ga
if not score or rank>score then _ax,score,bestSide=p,rank,math.sign(dx)end
end
if _dH and _ef.Sub and _cs(_ef.Sub-pos).Magnitude>2.5 and Farm.WalkClear(pos,_ef.Sub)
and Farm.SpotClearance(_ef.Sub.X,_ef.Sub.Z)>=11
and Farm.SegmentZombieClearance(pos.X,pos.Z,_ef.Sub.X,_ef.Sub.Z)>=9 then
return _ef.Sub,_ef.Reason
end
for _,d in{look,24,18,12,8,6}do
if d>look or(d==look and _ax)then continue end
_gP(d,0)
if score==120 then break end
end
if(not score or score<95 or _ef.Stage>=2)and _bH>3 then
for _,x in{3,5,8,12}do
local d=math.min(look,12)
_gP(d,_cr*x)
_gP(d,-_cr*x)
if not _ax and d>6 then
_gP(6,_cr*x)
_gP(6,-_cr*x)
end
if bestSide and bestSide~=0 and score>=88 then break end
end
end
if not _ax and _ef.Stage>=2 then
_gP(0,6*_cr)
_gP(0,-6*_cr)
end
if _ax then
if bestSide~=0 then
_ef.Side,_ef.LockUntil=bestSide,now+0.45
return _ax,bestSide>0 and "Detour right" or "Detour left"
end
_ef.Side=nil
return _ax,_ef.Mode=="travel" and "Advancing" or "Walking"
end
end
local function _fH(pos,_bH,now)
if now<_ef.NextSample then return end
_ef.NextSample=now+0.2
local _gn=_ef.Stats
if _ef.LastPos then
local moved=_cs(pos-_ef.LastPos).Magnitude
if moved<20 then _gn.Distance+=moved end
if _ef.LastDistance and moved<20 then
_gn.Backwards+=math.clamp(_bH-_ef.LastDistance,0,moved)
end
end
_ef.LastPos,_ef.LastDistance=pos,_bH
local _hk=Farm.Path and Farm.Path.i
local _aa=_hk and _ef.Waypoint and _hk>_ef.Waypoint
_ef.Waypoint=_hk
if _bH<2 or _ef.Waiting or _aa or not _ef.Best or _bH<=_ef.Best-1.5 then
if _ef.BestPos and not _ef.Waiting and _cs(_ef.BestPos-pos).Magnitude>=2
and not _bw(_ef.BestPos,1.5)then _ef.LastSafe=_ef.BestPos end
_ef.Best,_ef.BestPos,_ef.StallAt,_ef.Stage=_bH,pos,now,0
return
end
local _bZ=now-_ef.StallAt
local _gj=_bZ>=6 and 6 or _bZ>=4 and 5 or _bZ>=2.5 and 4
or _bZ>=1.5 and 3 or _bZ>=0.8 and 2 or _bZ>=0.4 and 1 or 0
if _gj>=1 then _gn.StuckSeconds+=0.2 end
if _gj<=_ef.Stage then return end
_ef.Stage,_ef.LockUntil=_gj,0
if _gj==1 then Farm.StuckTotal=(Farm.StuckTotal or 0)+1 end
if _gj==2 or _gj==4 then _fq(pos,now)end
if _gj>=3 and Farm.Path then _aP()end
if _gj==6 then
local _as=_ef.Bad
_fx()
_ef.Bad=_as
Farm.RouteMap,Farm.RoutePts=nil,nil
local _cO=_ef.Trip or _ef.Guide
if _cO then
_cO.route,_cO.furthest=nil,nil
_gU(_cO,pos)
end
_gn.Resets+=1
end
end
function Farm.PlanWalk(h,pos,now)
local goal=_ef.RawGoal
local _gO=_ef.Trip
if _gO then _gU(_gO,pos)end
if _ef.Guide then _gU(_ef.Guide,pos)end
local _cO=_ef.Mode=="travel" and _gO or _ef.Guide
local _bH=_cO and _cO.remaining or _cs(goal-pos).Magnitude
local dir=_gJ(_ab(pos,goal,12)-pos)or _gJ(goal-pos)
if not dir or _bH<0.6 then
if math.abs(goal.Y-pos.Y)<=6 then return nil,"Arrived" end
_fH(pos,math.abs(goal.Y-pos.Y),now)
if Farm.Path then
local p,why,jump=_cx(pos)
if p then return p,why,jump end
end
Farm.RequestPath(pos,goal)
return nil,"Changing level"
end
if _gO and _ef.Mode=="travel" then _gO.forward=dir end
local _cf=_cg(h,pos,_gO and _gO.forward or dir,now)
if _cf then
_ef.Best,_ef.LastPos=nil,nil
return _cf,"Escaping crowd"
end
_fH(pos,_bH,now)
if _ef.Stage>=5 and _ef.LastSafe and _cs(_ef.LastSafe-pos).Magnitude>1
and Farm.WalkClear(pos,_ef.LastSafe)then return _ef.LastSafe,"Returning to safe ground" end
if Farm.Path then
local p,why,jump=_cx(pos)
if p then return p,why,jump end
end
if _ef.Stage~=3 or _ef.Attempts>=3 then
local p,why=_eS(pos,goal,dir,_bH,now)
if p then
if _ef.Retry then _aP()end
return p,why
end
local _dv=_dm(pos,dir,now)
if _dv then
if _ef.Retry then _aP()end
return _dv,"Jump",true
end
if _gO and _ef.Mode=="travel" and _bH>=6 then
local lower=_gq(pos,dir)
if lower then
if _ef.Retry then _aP()end
return lower,"Descending",true
end
end
end
local _bG=math.min(_bH,_ef.Attempts==1 and 36 or _ef.Attempts==2 and 12 or 24)
local _gC=ground(_ab(pos,goal,_bG),now)
if not _gC and _bH<36 then _gC=goal end
if _gC then Farm.RequestPath(pos,_gC)end
if _bw(pos+dir*math.min(_bH,6),1.5)then return nil,"Waiting for hazard" end
return nil,"Replanning"
end
function Farm.NavStep(h,r,now)
if _ef.Root and _ef.Root~=r then Farm.ResetNav()return end
_ef.Root=r
if h.FloorMaterial==Enum.Material.Air then return end
local pos=r.Position
if now>=_ef.NextPlan then
_ef.NextPlan=now+0.1
local p,_fn,jump=Farm.PlanWalk(h,pos,now)
if _ef.Reason~=_fn then _ef.Stats.Changes+=1 end
_ef.Sub,_ef.Reason,_ef.Jump=p,_fn,jump
_ef.Waiting=_fn=="Waiting for hazard"
Farm.WalkHow=_fn
if p then
local dir=_gJ(p-pos)
if dir and _ef.LastDir and dir:Dot(_ef.LastDir)<-0.5 then _ef.Stats.Reversals+=1 end
_ef.LastDir=dir
end
end
local _gC=_ef.Sub
if _gC then
local _bD=_cs(_gC-pos)
if _bD.Magnitude>0.1 and _bw(pos+_bD.Unit*math.min(5,_bD.Magnitude),1)then
_ef.Sub,_ef.NextPlan,_ef.Waiting=nil,0,true
_gC=nil
end
end
if _gC then
if _ef.Jump and now-(Farm.LastJump or 0)>=0.45 then
h.Jump,Farm.LastJump,_ef.Jump=true,now,nil
end
h:MoveTo(_gC)
elseif _ef.Moving then
h:MoveTo(pos)
end
_ef.Moving=_gC~=nil
end
function Farm.NavBind()
if Farm.NavConn then return end
Farm.NavConn=_B.Heartbeat:Connect(function()
if not Z.Running then Farm.NavConn:Disconnect()Farm.NavConn=nil return end
if not _ef.Active or not _ef.RawGoal then return end
local now=os.clock()
if now<(_ef.NextMove or 0)then return end
_ef.NextMove=now+0.05
if now-Farm.Dodging<0.35 then
if not _ef.Paused then
_aP()
_ef.Sub=nil
_ef.Paused=true
end
return
end
_ef.Paused=false
local h,r=Farm.Char()
if not h or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then
Farm.ResetNav()
return
end
Farm.NavStep(h,r,now)
end)
end
function Farm.Walk(goal,mode)
local h,r=Farm.Char()
if not h or os.clock()-Farm.Dodging<0.35 then return end
mode=mode or "walk"
if mode=="kite" and _ef.Active and _ef.Mode=="kite" then
if(_ef.OriginGoal-goal).Magnitude>10 then
_aP()
_ef.OriginGoal=goal
end
elseif not _ef.Active or _ef.Mode~=mode or(_ef.OriginGoal-goal).Magnitude>6 then
_fx()
_ef.OriginGoal,_ef.Mode,_ef.LastPos=goal,mode,nil
_ef.Guide=mode=="walk" and _cs(goal-r.Position).Magnitude>45 and{goal=goal}or nil
end
_ef.Active,_ef.RawGoal=true,goal
Farm.Walking,Z.Fleeing,Z.Boost=true,true,true
Farm.NavBind()
end
function Farm.Stop()
Z.Fleeing,Z.Boost=false,false
Farm.Kiting,Farm.AdvanceKite=false,false
if _ef.Active then _fx()end
_ef.Active,_ef.RawGoal,_ef.Moving,_ef.Reason=false,nil,nil,nil
local h,r=Farm.Char()
if h and Farm.Walking and os.clock()-Farm.Dodging>=0.35 then h:MoveTo(r.Position)end
Farm.Walking=false
end
function Farm.StartTrip(pos,goal)
local t={goal=goal,forward=_gJ(goal-pos)or _d[1]}
_gU(t,pos)
t.initial=t.remaining
_ef.Trip=t
return t
end
function Farm.Checkpoint(h,r,goal,timer)
local pos,now=r.Position,os.clock()
local t=_ef.Trip or Farm.StartTrip(pos,goal)
local _bG=_cs(goal-pos).Magnitude
if _bG<4.5 and math.abs(goal.Y-pos.Y)<7 then
t.crossing=true
Farm.LootFor=nil
end
if not t.crossing then
local _dZ,_,crowd=Farm.SpotClearance(pos.X,pos.Z)
local _ad=_ab(pos,goal,math.min(_bG,14))
local _ac=Farm.SpotClearance(_ad.X,_ad.Z)
local _fP=Farm.SegmentZombieClearance(pos.X,pos.Z,_ad.X,_ad.Z)
if _dZ<16 or(_dZ<20 and crowd>=2)or(_ac<13 and _dZ<22 and _fP<12)then
Farm.AdvanceKite=true
elseif _dZ>=22 and _ac>=15 then
Farm.AdvanceKite=false
end
if Farm.AdvanceKite then
local nz=Z.Near(120)
local zp=nz and(nz.z.position or nz.p)or _ad
local to=State.DetourFarm and Farm.DetourSpot(pos,zp,24,State.FarmDist,nz and nz.z)or Farm.Flee(pos,26)
Farm.Status=string.format("Clearing path (%d studs)",math.floor(_bG))
Z.Fleeing=true
Farm.Walking=true
Farm.Walk(to,"kite")
return
end
if State.AutoLoot and _bG>14 and _dZ>=20 and _ef.Stage==0 and not _ef.Escape
and(Farm.LootFor or now>=(t.nextLoot or 0))then
t.nextLoot=now+0.25
if Farm.Loot(t.forward)then return end
end
Farm.Walk(goal,"travel")
return
end
if timer then
Farm.Status="Waiting at checkpoint"
Farm.Stop()
return
end
if not t.probes then
local _fW=Vector3.new(-t.forward.Z,0,t.forward.X)
t.probes={goal+t.forward*8,goal+_fW*6,goal-_fW*6}
t.i,t.at=1,now
end
local pt=t.probes[t.i]
while pt do
local gp=ground(pt,now)
if gp and _cs(gp-pos).Magnitude>2.5 and now-t.at<1.6 then
Farm.Status="Crossing checkpoint"
Farm.Walk(gp,"checkpoint")
return
end
t.i,t.at=t.i+1,now
pt=t.probes[t.i]
end
if not Farm.Sweep then Farm.Sweep=Farm.BuildSweepPoints(goal,r,false)end
local sw=Farm.Sweep
local p=sw.pts[sw.i]
if not p or _cs(p-pos).Magnitude<3 or now-sw.ptAt>2.5 then
sw.i,sw.ptAt=sw.i+1,now
if sw.i>#sw.pts then
Farm.Sweep=Farm.BuildSweepPoints(goal,r,sw.pass==1)
sw=Farm.Sweep
end
p=sw.pts[sw.i]or goal
end
Farm.Status="Searching for checkpoint"
Farm.Walk(p,"checkpoint")
end
end
function Farm.ResetBoss()
Farm.BossWatch,Farm.HiveSeen,Farm.HiveFight,Z.Prefer=nil,nil,nil,nil
end
function Farm.FailedBossSpot(p)
local _hh=Farm.BossWatch
if not _hh then return false end
local now=os.clock()
for _,_gh in _hh.failed do
if _gh.untilTime>now and((_gh.p-p)*_k).Magnitude<7 then return true end
end
return false
end
function Farm.BossSpot(pos,z)
local start,floor=Farm.FloorBelow(pos,2)
if not floor then return nil end
local _ax,score
Z.Ray.FilterDescendantsInstances={workspace.CurrentCamera,_M("ZY_Effects"),LocalPlayer.Character}
for _,_bH in{10,18,26}do
for _,dir in _c do
local p,ground=Farm.FloorBelow(start+dir*_bH,4)
if not ground or math.abs(p.Y-start.Y)>3 or Farm.FailedBossSpot(p)then continue end
local d=((p-z.position)*_k).Magnitude
if d<22 or d>State.FarmDist+30 then continue end
if Farm.Anchor and((p-Farm.Anchor)*_k).Magnitude>(Farm.Leash or 28)then continue end
if Farm.InsideBounds(p)or Farm.Threat(p,3)or Farm.SpotClearance(p.X,p.Z)<14 then continue end
local _eV,alt=Z.BossView(p+Vector3.new(0,1.5,0),z)
if not _eV or(_eV-p).Magnitude>State.MaxDist then continue end
local cost=_bH+math.abs(d-State.FarmDist)*0.3+(alt and 20 or 0)
if(not score or cost<score)and Farm.FlatSpotOk(p)and Farm.Clear(start,p)then
_ax,score=p,cost
end
end
if score and score<=_bH+8 then break end
end
return _ax
end
function Farm.RecoverBoss(r,z)
if Z.IsShielded(z)then
if Farm.BossWatch then
Farm.BossWatch.stalled,Farm.BossWatch.goal=0,nil
end
return false
end
local now,hp=os.clock(),z.health
local _hh=Farm.BossWatch
if not _hh or _hh.z~=z then
Farm.ResetBoss()
_hh={z=z,hp=hp,last=now,stalled=0,failed={}}
Farm.BossWatch=_hh
end
local pos=r.Position
local _bZ=now-_hh.last
_hh.last=now
if type(hp)~="number" or hp<=0 or not z.position or hp~=_hh.hp
or((z.position-pos)*_k).Magnitude>math.min(State.MaxDist,State.FarmDist+30)then
_hh.hp,_hh.stalled,_hh.goal=hp,0,nil
return false
end
if Farm.SpotClearance(pos.X,pos.Z)<14 or Farm.Threat(pos,2.5)then
_hh.goal=nil
return false
end
if _bZ<=0.5 then _hh.stalled+=_bZ end
if _hh.goal then
if((pos-_hh.goal)*_k).Magnitude<2.5 or now>=_hh.expires or Farm.Threat(_hh.goal,3)then
_hh.goal,_hh.stalled=nil,0
Farm.Stop()
return false
end
elseif _hh.stalled>=3 then
_hh.stalled=0
if#_hh.failed>=4 then table.remove(_hh.failed,1)end
table.insert(_hh.failed,{p=pos,untilTime=now+12})
_hh.goal=Farm.BossSpot(pos,z)
_hh.expires=now+3
if _hh.goal then Farm.ResetNav()end
end
if not _hh.goal then return false end
Farm.Status="Changing position for a clear view of the boss"
Farm.Walk(_hh.goal)
return true
end
Farm.Hunt=function()
Z.Fleeing=false
local h,r=Farm.Char()
if not h then Farm.Status="Waiting for your character" return end
local _eg=Z.Near(2000,true)
local _fU=false
if not _eg then
_eg=Z.Near(2000,false)
if not _eg then
Farm.Status="Waiting for zombies"
Farm.Stop()
return
end
_fU=Z.IsShielded(_eg.z)
end
local _cV=Farm.HiveFight and workspace:GetAttribute("ZY_Phase")=="Hive" and Farm.HiveFight or nil
if _cV and _eg.d>=14 then _eg=_cV end
if not _cV and not _fU and _eg.d>=14 and not Z.IsPod(_eg.z)then
local ok,list=pcall(Z.Targets,r.Position,2000,false)
if ok and list then
for _,e in list do
if Z.IsPod(e.z)then _eg=e break end
end
end
end
local zp=_eg.z.position or _eg.p
local d=((zp-r.Position)*Vector3.new(1,0,1)).Magnitude
local boss=_eg.z.cfg and _eg.z.cfg.Boss
local _dk=_eg.z.cfg and _eg.z.cfg.Name=="Progenitor"
local _gk=_dk and Z.IsStaggered(_eg.z)
if boss and not _cV and not _fU and Farm.RecoverBoss(r,_eg.z)then return end
local safe
if _cV then
safe=_eg==_cV and 22 or 14
elseif _dk then
safe=_gk and 28 or math.max(36,State.FarmDist*0.65+14)
else
safe=math.max(18,State.FarmDist*0.6)+(boss and 18 or 0)
end
local _cm=_dk and math.max(State.FarmDist+24,safe+18)or(State.FarmDist+(boss and 18 or 0))
local now=os.clock()
local _aC=false
if d<=_cm+40 and _eg.z then
if Farm.Sees(r.Position+Vector3.new(0,1.5,0),_eg.z)then
Farm.BlindAt=nil
else
Farm.BlindAt=Farm.BlindAt or now
_aC=now-Farm.BlindAt>1.5
end
end
local function _df(p)
return not Farm.Anchor or((p-Farm.Anchor)*Vector3.new(1,0,1)).Magnitude<=(Farm.Leash or 28)
end
local _fo=(Z.Mag~=nil and Z.Mag<=0)or Z.W.readying==true
if d<safe or(_fo and d<safe+14)then
Farm.Kiting=true
elseif d>=safe+10 and not _fo then
Farm.Kiting=false
end
if Farm.Anchor and d>_cm then
Farm.Kiting=false
Farm.Status=string.format("Holding the objective (zombies %d studs)",math.floor(d))
Farm.Stop()
elseif d>_cm then
Farm.Kiting=false
Farm.Status=string.format("Moving to zombies (%d studs)",math.floor(d))
Farm.Walking=true
Farm.Walk(zp)
elseif Farm.Kiting and not(_aC and d>math.max(12,safe*0.75))then
local to=State.DetourFarm and Farm.DetourSpot(r.Position,zp,safe,_cm,_eg.z)or Farm.Flee(r.Position,safe+6)
if _df(to)or d<16 then
Farm.Status=_fo and "Kiting while reloading" or(_df(to)and(State.DetourFarm and "Detouring around zombies" or "Backing off")or "Backing off (zombie too close)")
Z.Fleeing=true
Farm.Walking=true
Farm.Walk(to,"kite")
else
Farm.Status=string.format("Holding the objective, fighting (%d studs)",math.floor(d))
Farm.Stop()
end
elseif _aC and d>math.max(12,safe*0.75)then
local p=State.DetourFarm and Farm.DetourSpot(r.Position,zp,safe,_cm,_eg.z)or(r.Position+((zp-r.Position)*Vector3.new(1,0,1)).Unit*math.min(12,d-8))
if _df(p)then
Farm.Status=string.format("Getting a clear shot (%d studs)",math.floor(d))
Farm.Walking=true
Farm.Walk(p,"kite")
else
Farm.Status=string.format("Holding the objective (no clear shot, %d studs)",math.floor(d))
Farm.Stop()
end
else
Farm.Status=_gk and "Bursting Progenitor Core (2.5x)"
or(_fU and "Boss shielded, waiting for adds" or string.format("Fighting (%d studs)",math.floor(d)))
Farm.Stop()
end
end
function Farm.Sees(from,z)
Z.Ray.FilterDescendantsInstances={workspace.CurrentCamera,workspace:FindFirstChild("ZY_Effects"),LocalPlayer.Character}
if z.cfg and z.cfg.Boss then return Z.BossView(from,z)~=nil end
local p=Z.Point(z)
local hit=workspace:Raycast(from,p-from,Z.Ray)
return hit==nil or Z.Zom.identify(hit.Instance)~=nil
end
function Farm.ZomSnap()
local now=os.clock()
if Farm._zSnapAt and now-Farm._zSnapAt<0.04 and Farm._zx then
return Farm._zx,Farm._zz,Farm._zb,Farm._zn,Farm._zfx,Farm._zfz,Farm._zfx2,Farm._zfz2,Farm._zspd
end
local zx,zz,zb=Farm._zx or{},Farm._zz or{},Farm._zb or{}
local _hn,zfz=Farm._zfx or{},Farm._zfz or{}
local _ho,zfz2,zspd=Farm._zfx2 or{},Farm._zfz2 or{},Farm._zspd or{}
local n=0
if Z.Zom then
local _aH=Farm._zSnapBuf or{}
table.clear(_aH)
Farm._zSnapBuf=_aH
for _,z in Z.Zom.targets(_aH)do
if not z.thrall and(z.health==nil or z.health>0)and z.position then
n+=1
local px,pz=z.position.X,z.position.Z
zx[n],zz[n]=px,pz
zb[n]=(z.cfg and(z.cfg.Boss==true or(z.cfg.Scale or 1)>=3.5))or false
local _ge=(type(z.speed)=="number" and z.speed>0.5)and z.speed or 0
local yaw=type(z.yaw)=="number" and z.yaw or 0
local vx,vz=-math.sin(yaw)*_ge,-math.cos(yaw)*_ge
zspd[n]=_ge
_hn[n],zfz[n]=px+vx*0.45,pz+vz*0.45
_ho[n],zfz2[n]=px+vx*0.85,pz+vz*0.85
end
end
end
Farm._zx,Farm._zz,Farm._zb,Farm._zn,Farm._zfx,Farm._zfz=zx,zz,zb,n,_hn,zfz
Farm._zfx2,Farm._zfz2,Farm._zspd,Farm._zSnapAt=_ho,zfz2,zspd,now
return zx,zz,zb,n,_hn,zfz,_ho,zfz2,zspd
end
function Farm.Flee(pos,_ff)
local zx,zz,_,zn=Farm.ZomSnap()
local px,pz=pos.X,pos.Z
local r2=(_ff+10)*(_ff+10)
local ax,az=0,0
for i=1,zn do
local dx,dz=px-zx[i],pz-zz[i]
local d2=dx*dx+dz*dz
if d2>0.01 and d2<=r2 then
local d=math.sqrt(d2)
local _dh=1/(d*math.max(d,2))
ax+=dx*_dh
az+=dz*_dh
end
end
if ax*ax+az*az<1e-6 then
local lv=workspace.CurrentCamera.CFrame.LookVector
local m=math.sqrt(lv.X*lv.X+lv.Z*lv.Z)
if m>1e-4 then ax,az=-lv.X/m,-lv.Z/m else ax,az=0,1 end
else
local m=math.sqrt(ax*ax+az*az)
ax,az=ax/m,az/m
end
local fp=Farm.Params()
local _ax
for i=1,#_l do
local c,s=_l[i],FLEE_SIN[i]
local dx,dz=ax*c-az*s,ax*s+az*c
local goal=Vector3.new(px+dx*14,pos.Y,pz+dz*14)
if Farm.Clear(pos,goal)and workspace:Raycast(goal+_J,_e,fp)and not Farm.Threat(goal,2.5)then
_ax=goal
break
end
end
return _ax or Vector3.new(px+ax*14,pos.Y,pz+az*14)
end
Farm.DetourSpot=function(pos,zp,safe,_cm,targetZ)
local now=os.clock()
local px,py,pz=pos.X,pos.Y,pos.Z
local zx,zz,_,zn,_hn,zfz,_ho,zfz2=Farm.ZomSnap()
if zn==0 then return Farm.Flee(pos,safe+6)end
local _aJ=Farm._detourCache
if _aJ and now-_aJ.t<0.2 and not Farm.Threat(_aJ.p,3)then
local cx,cz=_aJ.p.X,_aJ.p.Z
if Farm.SpotClearance(cx,cz)>=11 and Farm.SegmentZombieClearance(px,pz,cx,cz)>=7 then
return _aJ.p
end
end
local ax,az=Farm.Anchor and Farm.Anchor.X or 0,Farm.Anchor and Farm.Anchor.Z or 0
local _cP=Farm.Anchor~=nil
local _dA=(Farm.Leash or 28)*(Farm.Leash or 28)
local _eh=math.huge
for i=1,zn do
local dx,dz=zx[i]-px,zz[i]-pz
local d2=dx*dx+dz*dz
if d2<_eh then _eh=d2 end
end
local _fX=not _cP or _eh<144
local tx,tz=zp.X-px,zp.Z-pz
local tm=math.sqrt(tx*tx+tz*tz)
local _gB,tanZ=1,0
if tm>0.1 then _gB,tanZ=(-tz/tm)*Farm.StrafeDir,(tx/tm)*Farm.StrafeDir end
local _dx=Farm.Nav.LastDir
local _fF,_cn,safe12=(safe*0.85)*(safe*0.85),_cm*_cm,safe+12
local _gw,_gx,_gy,_gz
local t1s,t2s,t3s,t4s=-math.huge,-math.huge,-math.huge,-math.huge
local function _ch(gx,gy,gz)
if not _fX then
local lx,lz=gx-ax,gz-az
if lx*lx+lz*lz>_dA then return end
end
local _aQ=Vector3.new(gx,gy,gz)
if Farm.Threat(_aQ,3)or Farm.Threat((pos+_aQ)*0.5,2.5)then return end
local _ea=math.huge
for i=1,zn do
local x,z=zx[i],zz[i]
local _bU,dz1=x-gx,z-gz
local _cF,fz1=_hn[i]-gx,zfz[i]-gz
local _cG,fz2=_ho[i]-gx,zfz2[i]-gz
local d2=math.min(_bU*_bU+dz1*dz1,_cF*_cF+fz1*fz1,_cG*_cG+fz2*fz2)
if d2<_ea then _ea=d2 end
end
local _dZ=math.sqrt(_ea)
local _fR=Farm.SegmentZombieClearance(px,pz,gx,gz)
local score=(_dZ<safe12 and _dZ or safe12)*3
if _fR<9 then score-=(9-_fR)*8 end
if _ea>=_fF and _ea<=_cn then score+=14 end
local sx,sz=gx-px,gz-pz
local sm=math.sqrt(sx*sx+sz*sz)
if sm>0.1 then
local ux,uz=sx/sm,sz/sm
score+=(ux*_gB+uz*tanZ)*9
if _dx then score+=(ux*_dx.X+uz*_dx.Z)*8 end
end
if score>t1s then
_gz,t4s=_gy,t3s
_gy,t3s=_gx,t2s
_gx,t2s=_gw,t1s
_gw,t1s=_aQ,score
elseif score>t2s then
_gz,t4s=_gy,t3s
_gy,t3s=_gx,t2s
_gx,t2s=_aQ,score
elseif score>t3s then
_gz,t4s=_gy,t3s
_gy,t3s=_aQ,score
elseif score>t4s then
_gz,t4s=_aQ,score
end
end
for _,_bG in{14,24,34}do
for k=1,12 do
local d=_c[k]
_ch(px+d.X*_bG,py,pz+d.Z*_bG)
end
end
local pts=Farm.Route()
if pts then
for _,pt in pts do
local dx,dz=pt.p.X-px,pt.p.Z-pz
local d2=dx*dx+dz*dz
if d2>=225 and d2<=4225 then
_ch(pt.p.X,pt.p.Y,pt.p.Z)
end
end
end
local _aY,_aZ,chosenClear
local _eM={{_gw,t1s},{_gx,t2s},{_gy,t3s},{_gz,t4s}}
for _,item in _eM do
local _aQ,baseScore=item[1],item[2]
if _aQ then
local gp,fl=Farm.FloorBelow(_aQ,6)
if fl and fl.Normal.Y>=0.72 and not Farm.InsideBounds(gp)and not Farm.Threat(gp,3)then
local _di=Farm.Clear(pos,gp)
if _di then
local _ck=baseScore+Farm.OpenExits(gp)*7
+(targetZ and Farm.Sees(gp+Vector3.new(0,1.5,0),targetZ)and 10 or 0)
if not _aZ or _ck>_aZ then
_aY,_aZ,chosenClear=gp,_ck,true
end
elseif not _aY then
_aY=gp
end
end
end
end
if not chosenClear then
Farm.StrafeDir=-Farm.StrafeDir
end
_aY=_aY or Farm.Flee(pos,safe+6)
Farm._detourCache={p=_aY,t=now}
return _aY
end
function Farm.IsCornered(h,r)
local zx,zz,zb,zn=Farm.ZomSnap()
if zn==0 then return false end
local px,py,pz=r.Position.X,r.Position.Y,r.Position.Z
local _hc,close,bossClose=0,0,false
local _fN=0
local cx,cz,cn={},{},0
for i=1,zn do
local dx,dz=zx[i]-px,zz[i]-pz
local d2=dx*dx+dz*dz
if d2<=256 then
if d2<=225 then
close+=1
cn+=1
cx[cn],cz[cn]=zx[i],zz[i]
if d2<=100 then _hc+=1 end
if d2>0.01 then
local _fL=math.floor((math.atan2(dz,dx)+math.pi)/(math.pi/4))%8
_fN=bit32.bor(_fN,bit32.lshift(1,_fL))
end
end
if zb[i]then bossClose=true end
end
end
if close==0 and not bossClose then return false end
local _fM=0
for b=0,7 do
if bit32.band(_fN,bit32.lshift(1,b))~=0 then _fM+=1 end
end
local fp=Farm.Params()
local _ez=0
for k=1,8 do
local d=_d[k]
local gx,gz=px+d.X*12,pz+d.Z*12
local g=Vector3.new(gx,py,gz)
if Farm.Clear(r.Position,g)and workspace:Raycast(g+_J,_e,fp)then
local blocked=false
for j=1,cn do
local dx,dz=cx[j]-gx,cz[j]-gz
if dx*dx+dz*dz<49 then blocked=true break end
end
if not blocked then
_ez+=1
if _ez>=3 and _fM<3 then return false end
end
end
end
if close>=3 and _ez<=2 then return true end
if _hc>=2 and _ez<=1 then return true end
if close>=3 and _fM>=3 then return true end
if bossClose and _ez<=2 then return true end
if h.Health/math.max(h.MaxHealth,1)<0.45 and close>=1 and _ez<=3 then return true end
return false
end
Farm.FindSafeZone=function(r,ignoreLeash)
local px,py,pz=r.Position.X,r.Position.Y,r.Position.Z
local zx,zz,_,zn,_hn,zfz=Farm.ZomSnap()
local ax,az=Farm.Anchor and Farm.Anchor.X or 0,Farm.Anchor and Farm.Anchor.Z or 0
local _gX=not ignoreLeash and Farm.Anchor~=nil
local _dA=(Farm.Leash or 28)*(Farm.Leash or 28)
local _gw,_gx,_gy,_gz
local t1s,t2s,t3s,t4s=-math.huge,-math.huge,-math.huge,-math.huge
local function _ci(cx,cy,cz)
if _gX then
local lx,lz=cx-ax,cz-az
if lx*lx+lz*lz>_dA then return end
end
local _aQ=Vector3.new(cx,cy,cz)
if Farm.Threat(_aQ,3.5)then return end
local _ea=10000
for i=1,zn do
local dx,dz=zx[i]-cx,zz[i]-cz
local fx,fz=_hn[i]-cx,zfz[i]-cz
local d2=math.min(dx*dx+dz*dz,fx*fx+fz*fz)
if d2<_ea then _ea=d2 end
end
local _dZ=math.sqrt(_ea)
local _fR=Farm.SegmentZombieClearance(px,pz,cx,cz)
local _bV,dzm=cx-px,cz-pz
local _bv=math.sqrt(_bV*_bV+dzm*dzm)
local score=(_dZ<80 and _dZ or 80)*3-_bv*0.12-(_fR<8 and(8-_fR)*6 or 0)
if score>t1s then
_gz,t4s=_gy,t3s
_gy,t3s=_gx,t2s
_gx,t2s=_gw,t1s
_gw,t1s=_aQ,score
elseif score>t2s then
_gz,t4s=_gy,t3s
_gy,t3s=_gx,t2s
_gx,t2s=_aQ,score
elseif score>t3s then
_gz,t4s=_gy,t3s
_gy,t3s=_aQ,score
elseif score>t4s then
_gz,t4s=_aQ,score
end
end
local pts=Farm.Route()
if pts then
for _,pt in pts do
local dx,dz=pt.p.X-px,pt.p.Z-pz
local d2=dx*dx+dz*dz
if d2>=625 and d2<=22500 then _ci(pt.p.X,pt.p.Y,pt.p.Z)end
end
end
local _dN=_M(tostring(workspace:GetAttribute("ZY_Map")))
if _dN then
for _,name in{"PlayerSpawns","LandingZone","InsertZone"}do
local _ek=_dN:FindFirstChild(name)
if _ek then
local _dl=_ek:IsA("BasePart")and{_ek}or _ek:GetChildren()
for _,p in _dl do
if p:IsA("BasePart")then
local dx,dz=p.Position.X-px,p.Position.Z-pz
local d2=dx*dx+dz*dz
if d2>=625 and d2<=32400 then _ci(p.Position.X,p.Position.Y,p.Position.Z)end
end
end
end
end
end
for _,_bG in{32,56}do
for k=1,12 do
local d=_c[k]
_ci(px+d.X*_bG,py,pz+d.Z*_bG)
end
end
local fp=Farm.Params()
local _ax,bestScore
for _,item in{{_gw,t1s},{_gx,t2s},{_gy,t3s},{_gz,t4s}}do
local _aQ,baseScore=item[1],item[2]
if _aQ then
local fl=workspace:Raycast(_aQ+_H,_g,fp)
if fl and fl.Normal.Y>=0.72 then
local gp=fl.Position+_I
if not Farm.InsideBounds(gp)and not Farm.Threat(gp,3.5)then
local s=baseScore+Farm.OpenExits(gp)*8
if not bestScore or s>bestScore then
_ax,bestScore=gp,s
end
end
end
end
end
if _ax then return _ax end
if not ignoreLeash and Farm.Anchor then
return Farm.FindSafeZone(r,true)
end
return nil
end
function Farm.EscapeToSafe(_gh)
if not _gh then return false end
local h,r=Farm.Char()
if not h then return false end
Farm.LastEscape=os.clock()
Farm.Escapes+=1
Z.Boost=true
Z.Fleeing=true
Farm.Walking=true
Farm.Walk(_gh)
Farm.Extra="Detouring to safe zone"
return true
end
function Farm.SpotClearance(cx,cz)
local zx,zz,zb,zn,_hn,zfz,_ho,zfz2=Farm.ZomSnap()
if zn==0 then return 999,999,0 end
local _ea,_dX,crowd=1000000,1000000,0
for i=1,zn do
local dx,dz=zx[i]-cx,zz[i]-cz
local fx,fz=_hn[i]-cx,zfz[i]-cz
local _cG,fz2=_ho[i]-cx,zfz2[i]-cz
local d2=math.min(dx*dx+dz*dz,fx*fx+fz*fz,_cG*_cG+fz2*fz2)
if d2<_ea then _ea=d2 end
if zb[i]and d2<_dX then _dX=d2 end
if d2<576 then crowd+=1 end
end
return math.sqrt(_ea),math.sqrt(_dX),crowd
end
function Farm.SegmentZombieClearance(ax,az,bx,bz)
local zx,zz,_,zn,_hn,zfz=Farm.ZomSnap()
if zn==0 then return 999 end
local _Q,abz=bx-ax,bz-az
local _P=_Q*_Q+abz*abz
local _dY=1000000
for i=1,zn do
local t1=_P>0.01 and math.clamp(((zx[i]-ax)*_Q+(zz[i]-az)*abz)/_P,0,1)or 0
local _fD,rz1=zx[i]-(ax+_Q*t1),zz[i]-(az+abz*t1)
local d1=_fD*_fD+rz1*rz1
local t2=_P>0.01 and math.clamp(((_hn[i]-ax)*_Q+(zfz[i]-az)*abz)/_P,0,1)or 0
local _fE,rz2=_hn[i]-(ax+_Q*t2),zfz[i]-(az+abz*t2)
local d2=_fE*_fE+rz2*rz2
local dm=math.min(d1,d2)
if dm<_dY then _dY=dm end
end
return math.sqrt(_dY)
end
function Farm.OpenExits(pos)
local _cj=0
for _,_dd in{1,3,5,7}do
local d=_d[_dd]
local p,fl=Farm.FloorBelow(pos+d*10,3)
if fl and fl.Normal.Y>=0.72 and math.abs(p.Y-pos.Y)<=3.5
and not Farm.InsideBounds(p)and not Farm.Threat(p,2.5)
and Farm.Clear(pos,p)and Farm.SpotClearance(p.X,p.Z)>=9 then
_cj+=1
end
end
return _cj
end
function Farm.InsideBounds(pos)
local _dN=_M(tostring(workspace:GetAttribute("ZY_Map")))
if not _dN then return false end
if Farm._boundsMap~=_dN then
Farm._boundsMap=_dN
local list={}
local b=_dN:FindFirstChild("Bounds")
if b then
for _,d in b:GetDescendants()do
if d:IsA("BasePart")and d.CanCollide then table.insert(list,d)end
end
end
Farm._boundsList=list
end
for _,part in Farm._boundsList do
if part.Parent then
local lp=part.CFrame:PointToObjectSpace(pos)
local hs=part.Size*0.5
if math.abs(lp.X)<=hs.X+1.2 and math.abs(lp.Y)<=hs.Y+1.5 and math.abs(lp.Z)<=hs.Z+1.2 then
return true
end
end
end
return false
end
function Farm.AddHazard(h)
local now=os.clock()
h.due=h.due or now
h.ends=math.min(h.ends or(h.due+1.5),now+30)
local hz=Farm.Hazards
local n=#hz
if n>=200 then
Farm.HazardIdx=((Farm.HazardIdx or 0)%200)+1
local _ew=hz[Farm.HazardIdx]
if _ew.shape=="beam" and Farm.Beams[_ew.id]==_ew then
Farm.Beams[_ew.id],_ew.ends=nil,0
end
hz[Farm.HazardIdx]=h
else
hz[n+1]=h
end
end
function Farm.AddWave(pos,reach,speed,width,start,holder)
if typeof(pos)~="Vector3" then return end
local r=tonumber(reach)or 110
local s=tonumber(speed)or 44
local w=tonumber(width)or 4.5
local st=tonumber(start)or os.clock()
local nv=typeof(holder)=="Instance" and holder:FindFirstChildWhichIsA("NumberValue")or nil
local _hj=Farm.Waves
for _,existing in _hj do
if(holder and existing.holder==holder)
or(not holder and not existing.holder and math.abs(existing.start-st)<0.12 and((existing.pos-pos)*_k).Magnitude<4)then
return
end
end
if#_hj>=30 then table.remove(_hj,1)end
table.insert(_hj,{
pos=pos,reach=r,speed=s,width=w,
start=st,ends=st+r/math.max(s,1)+0.6,
holder=holder,nv=nv,
})
end
function Farm.HasWaveNear(pos,tol)
if typeof(pos)~="Vector3" or not Farm.Waves then return false end
local now=os.clock()
local _dD=tol or 18
for _,w in Farm.Waves do
if now<=w.ends and(not w.holder or w.holder.Parent)then
local p=(w.holder and w.holder.Parent)and w.holder.Position or w.pos
if((p-pos)*_k).Magnitude<=_dD then return true end
end
end
return false
end
function Farm.AdoptWavePart(part)
if not State.AutoDodge or typeof(part)~="Instance" or not part:IsA("BasePart")then return end
local nv=part:FindFirstChildWhichIsA("NumberValue")
if not nv then return end
for _,existing in Farm.Waves do
if existing.holder==part then return end
end
local reach,width=0,nil
for _,d in part:GetChildren()do
if d:IsA("CylinderHandleAdornment")and d.Radius>0 then
if d.Radius>reach then reach=d.Radius end
if d.InnerRadius==0 and(not width or d.Radius<width)then width=d.Radius end
end
end
if reach<25 then return end
local now=os.clock()
local speed=44
local wd=(width and width<reach*0.5)and width or 4.5
if#Farm.Waves>=30 then table.remove(Farm.Waves,1)end
table.insert(Farm.Waves,{
pos=part.Position,reach=reach,speed=speed,width=wd,
start=now,ends=now+reach/speed+1.5,
holder=part,nv=nv,inferred=true,
lastNv=nv.Value>0 and nv.Value or nil,
lastNvT=nv.Value>0 and now or nil,
})
end
function Farm.ActiveField()
local hz=Farm.Hazards
if not hz then return nil end
local now=os.clock()
for i=#hz,1,-1 do
local h=hz[i]
if h.shape=="field" and now<=h.ends and(not h.holder or h.holder.Parent)then
return h
end
end
return nil
end
function Farm.HasFieldNear(pos)
local f=Farm.ActiveField()
if not f or typeof(pos)~="Vector3" then return false end
return((f.pos-pos)*_k).Magnitude<=20
end
function Farm.AdoptFieldPart(part)
if not State.AutoDodge or typeof(part)~="Instance" or not part:IsA("BasePart")then return end
for _,existing in Farm.Hazards do
if existing.shape=="field" and existing.holder==part then return end
end
local _gg=part:FindFirstChildWhichIsA("SphereHandleAdornment")
if not _gg then return end
local _cQ=false
for _,d in part:GetDescendants()do
if d:IsA("TextLabel")and(d.Text=="SAFE" or d.Text=="GET IN" or d.Text=="YOU'RE SAFE")then
_cQ=true
break
end
end
if not _cQ then return end
local _ff=0
for _,d in part:GetChildren()do
if d:IsA("CylinderHandleAdornment")and d.Radius>_ff then
_ff=d.Radius
end
end
local safeR=_gg.Radius>0 and _gg.Radius or 11
local _fG=(_gg.Adornee and _gg.Adornee:IsA("BasePart"))
and _gg.Adornee.CFrame:PointToWorldSpace(_gg.CFrame.Position)
or part.Position
local now=os.clock()
Farm.AddHazard({
kind="Nova",shape="field",pos=part.Position,r=_ff,
safe={_fG},safeR=safeR,due=now+4.5,ends=now+5.0,holder=part,
})
end
function Farm.Hook()
local C=LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local _ce=getgenv()
local D=require(C:WaitForChild("Danger"))
_ce.__SlimeZDayDanger=_ce.__SlimeZDayDanger or D.add
local _eD=_ce.__SlimeZDayDanger
D.add=function(kind,pos,_ff,due,ends,...)
local rec=_eD(kind,pos,_ff,due,ends,...)
if not Z.Running then
D.add=_eD
elseif State.AutoDodge and not Farm.InShape and typeof(pos)=="Vector3" and type(_ff)=="number"
and not(kind=="Quake" and(_ff>=50 or Farm.HasWaveNear(pos,18)))
and not(kind=="Blast" and _ff>=35 and Farm.HasFieldNear(pos))then
Farm.AddHazard({kind=kind,shape="circle",pos=pos,r=_ff,due=type(due)=="number" and due or nil,ends=type(ends)=="number" and ends or nil,rec=rec})
end
return rec
end
_ce.__SlimeZDayDangerRm=_ce.__SlimeZDayDangerRm or D.remove
local _eG=_ce.__SlimeZDayDangerRm
D.remove=function(rec,...)
if Z.Running then
local hz=Farm.Hazards
for i=#hz,1,-1 do
if rec~=nil and hz[i].rec==rec then
local n=#hz
hz[i]=hz[n]
hz[n]=nil
end
end
else
D.remove=_eG
end
return _eG(rec,...)
end
local Tg=require(C:WaitForChild("Telegraph"))
local function _hm(name,make)
local _dq="__SlimeZDayTg"..name
_ce[_dq]=_ce[_dq]or Tg[name]
local o=_ce[_dq]
if type(o)~="function" then return end
Tg[name]=function(...)
if not Z.Running then
Tg[name]=o
return o(...)
end
if State.AutoDodge then
local ok,h=pcall(make,...)
if ok and h then Farm.AddHazard(h)end
end
Farm.InShape=true
local _fw=table.pack(pcall(o,...))
Farm.InShape=false
if not _fw[1]then error(_fw[2],0)end
return table.unpack(_fw,2,_fw.n)
end
end
_hm("lane",function(from,to,width,dur)
if typeof(from)~="Vector3" or typeof(to)~="Vector3" then return nil end
local now=os.clock()
if(width or 6)>=10 then
Farm.AddHazard({kind="ChargeEnd",shape="circle",pos=to,r=16,due=now+(dur or 1)+0.3,ends=now+(dur or 1)+1.0})
end
return{kind="Charge",shape="lane",pos=from,to=to,w=(width or 6)/2,due=now+(dur or 1),ends=now+(dur or 1)+0.4}
end)
_hm("cone",function(_eI,dir,_ff,angle,dur)
if typeof(_eI)~="Vector3" or typeof(dir)~="Vector3" then return nil end
local now=os.clock()
local _cs=dir*Vector3.new(1,0,1)
return{kind="Sweep",shape="cone",pos=_eI,dir=_cs.Magnitude>0 and _cs.Unit or Vector3.new(0,0,-1),r=_ff or 10,half=math.rad((angle or 90)/2),due=now+(dur or 1),ends=now+(dur or 1)+0.4}
end)
do
local _dq="__SlimeZDayTgfield"
_ce[_dq]=_ce[_dq]or Tg.field
local o=_ce[_dq]
if type(o)=="function" then
Tg.field=function(_aU,_ff,safe,safeR,dur,...)
if not Z.Running then
Tg.field=o
return o(_aU,_ff,safe,safeR,dur,...)
end
Farm.InShape=true
local _fw=table.pack(pcall(o,_aU,_ff,safe,safeR,dur,...))
Farm.InShape=false
if not _fw[1]then error(_fw[2],0)end
local holder=_fw[2]
if State.AutoDodge and typeof(_aU)=="Vector3" then
local pts={}
if type(safe)=="table" then
for _,sp in safe do
local q=typeof(sp)=="Vector3" and sp or(typeof(sp)=="CFrame" and sp.Position)
if q then table.insert(pts,q)end
end
elseif typeof(safe)=="Vector3" then
table.insert(pts,safe)
elseif typeof(safe)=="CFrame" then
table.insert(pts,safe.Position)
end
if#pts>0 then
local now=os.clock()
local d=type(dur)=="number" and dur>0 and dur or 4.5
Farm.AddHazard({
kind="Nova",shape="field",pos=_aU,r=_ff or 0,
safe=pts,safeR=safeR or 11,due=now+d,ends=now+d+0.5,
holder=typeof(holder)=="Instance" and holder or nil,
})
end
end
return table.unpack(_fw,2,_fw.n)
end
end
end
do
local _dq="__SlimeZDayTgwave"
_ce[_dq]=_ce[_dq]or Tg.wave
local o=_ce[_dq]
if type(o)=="function" then
Tg.wave=function(_eI,speed,width,reach,delay,...)
if not Z.Running then
Tg.wave=o
return o(_eI,speed,width,reach,delay,...)
end
Farm.InShape=true
local _fw=table.pack(pcall(o,_eI,speed,width,reach,delay,...))
Farm.InShape=false
if not _fw[1]then error(_fw[2],0)end
local holder=_fw[2]
if State.AutoDodge and typeof(_eI)=="Vector3" then
local sp=type(speed)=="number" and speed>0 and speed or 44
local wd=type(width)=="number" and width>0 and width or 4.5
local rc=type(reach)=="number" and reach>0 and reach or 110
local dl=type(delay)=="number" and math.max(0,delay)or 0
Farm.AddWave(_eI,rc,sp,wd,os.clock()+dl,typeof(holder)=="Instance" and holder or nil)
end
return table.unpack(_fw,2,_fw.n)
end
end
end
local ev=RS:WaitForChild("Remotes"):FindFirstChild("ZombieEvent")
if ev then
Farm.AttackConn=ev.OnClientEvent:Connect(function(kind,id)
if kind~="Attack" or not State.AutoDodge or not Z.Running then return end
local _fC=Z.Root()
local z=_fC and Z.Zom.find(id)
if not z or not z.position or not z.cfg then return end
local reach=(z.cfg.AttackRange or 4)*(z.cfg.Scale or 1)+2.5
if((z.position-_fC.Position)*Vector3.new(1,0,1)).Magnitude>reach+8 then return end
local now=os.clock()
local w=z.cfg.Windup or 0.4
Farm.AddHazard({kind="Swing",shape="circle",pos=z.position,follow=z,r=reach,due=now+w,ends=now+w+0.35})
end)
Farm.Beams=Farm.Beams or{}
Farm.BeamConn=ev.OnClientEvent:Connect(function(kind,id,a,b)
if not Z.Running then return end
pcall(Farm.BeamEvent,kind,id,a,b)
end)
end
end
function Farm.ResetDodge()
Farm.DodgeGoal,Farm.Dodging,Farm.DodgeKind=nil,0,nil
Farm.NovaPath,Farm.NovaPathReq,Farm.NovaComputing=nil,(Farm.NovaPathReq or 0)+1,false
if Farm.Beams then table.clear(Farm.Beams)end
if Farm.Waves then table.clear(Farm.Waves)end
table.clear(Farm.Hazards)
table.clear(Farm.Gone)
end
function Farm.BeamEvent(kind,id,a,b)
local h=Farm.Beams[id]
if kind=="BeamEnd" or kind=="Die"then
if h then
Farm.Beams[id]=nil
h.ends=0
end
return
end
if not State.AutoDodge or typeof(a)~="Vector3" then return end
local now=os.clock()
if kind=="Aim"then
if h and h.ends>now then h.aim,h.segT=a,nil end
return
end
if kind~="Charge" and kind~="Beam" and kind~="Lock" then return end
local z=Z.Zom.find(id)
if not z then return end
local cfg=z.cfg or{}
local lance=type(cfg.Lance)=="table"
local _gf=lance and cfg.Lance or cfg.Beam
if type(_gf)~="table" or(kind=="Lock" and not lance)then return end
local _bT=tonumber(b)
local delay=kind=="Charge" and(_bT or _gf.Windup or 1)
or kind=="Lock" and(_gf.Lock or 0)or 0
local _U=(kind=="Beam" and _bT)or _gf.Time or(lance and 0.6 or 3.4)
local due=now+delay
if h and h.ends>now and h.z==z then
h.aim,h.segT,h.due,h.ends=a,nil,due,due+_U+0.3
return
end
if h then h.ends=0 end
h={
id=id,kind=lance and "Lance" or "Beam",shape="beam",z=z,aim=a,
extra=lance and 4 or 30,w=(_gf.Width or(lance and 1.8 or 2.3))/2+1,
due=due,ends=due+_U+0.3,
}
h.pos=Farm.BeamFrom(z)or a
Farm.Beams[id]=h
Farm.Lasers=(Farm.Lasers or 0)+1
Farm.AddHazard(h)
end
function Farm.BeamFrom(z)
local body=type(z.body)=="table" and z.body or nil
local boss=body and type(body.boss)=="table" and body.boss or nil
local eye=boss and boss.eye
if typeof(eye)=="Instance" then
if eye:IsA("BasePart")then return eye.Position end
if eye:IsA("Attachment")then return eye.WorldPosition end
end
local lance=body and type(body.lance)=="table" and body.lance or nil
if lance and typeof(lance.part)=="Instance" and lance.part:IsA("BasePart")then return lance.part.Position end
local _cS=typeof(z.model)=="Instance" and z.model:FindFirstChild("Head",true)
if _cS and _cS:IsA("BasePart")then return _cS.Position end
if z.position then return z.position+Vector3.new(0,5*((z.cfg and z.cfg.Scale)or 1),0)end
end
function Farm.BeamSeg(h)
local now=os.clock()
if h.segT and now-h.segT<0.04 then return h.a,h.b end
local a=(h.z and Farm.BeamFrom(h.z))or h.pos
local b=h.to
if h.aim then
local d=h.aim-a
if d.Magnitude<0.1 then
b=h.aim
else
local hit=workspace:Raycast(a,d.Unit*(d.Magnitude+(h.extra or 0)),Farm.Params())
b=hit and hit.Position or(a+d.Unit*(d.Magnitude+(h.extra or 0)))
end
end
h.a,h.b,h.segT,h.pos=a,b or a,now,a
return h.a,h.b
end
Farm.Inside=function(h,p,m)
if h.shape=="beam" then
local a,b=Farm.BeamSeg(h)
local _Q,_R,abz=b.X-a.X,b.Y-a.Y,b.Z-a.Z
local _dC=_Q*_Q+_R*_R+abz*abz
local rm=h.w+m
local _fB=rm*rm
local px,py,pz=p.X,p.Y,p.Z
for _,dy in{-2.5,0,2}do
local qx,qy,qz=px-a.X,py+dy-a.Y,pz-a.Z
local t=_dC>0 and math.clamp((qx*_Q+qy*_R+qz*abz)/_dC,0,1)or 0
local rx,ry,rz=qx-_Q*t,qy-_R*t,qz-abz*t
if rx*rx+ry*ry+rz*rz<_fB then return true end
end
return false
end
local c=(h.follow and h.follow.position)or h.pos
if math.abs(p.Y-c.Y)>14 then return false end
local px,pz=p.X,p.Z
local cx,cz=c.X,c.Z
if h.shape=="lane" then
local _Q,abz=h.to.X-cx,h.to.Z-cz
local _an,apz=px-cx,pz-cz
local _P=_Q*_Q+abz*abz
local t=_P>0 and math.clamp((_an*_Q+apz*abz)/_P,0,1)or 0
local rx,rz=_an-_Q*t,apz-abz*t
local rm=h.w+m
return rx*rx+rz*rz<rm*rm
elseif h.shape=="cone" then
local vx,vz=px-cx,pz-cz
local d2=vx*vx+vz*vz
local rm=h.r+m
if d2>rm*rm then return false end
local _bu=2+m
if d2<_bu*_bu then return true end
local d=math.sqrt(d2)
local _bL=(vx*h.dir.X+vz*h.dir.Z)/d
local _aj=math.acos(math.clamp(_bL,-1,1))
return _aj<h.half+math.atan2(m,d)
elseif h.shape=="field" then
local vx,vz=px-cx,pz-cz
local rm=h.r+m
if vx*vx+vz*vz>rm*rm then return false end
local sr=math.max(2,h.safeR-3)
local _gi=sr*sr
for _,q in h.safe do
local qx,qz=px-q.X,pz-q.Z
if qx*qx+qz*qz<_gi then return false end
end
return true
end
local vx,vz=px-cx,pz-cz
local rm=h.r+m
return vx*vx+vz*vz<rm*rm
end
Farm.Threat=function(pos,m,soon,ignore)
local now=os.clock()
local hit
local hz=Farm.Hazards
local n=#hz
local i=n
local _dP=m or 2.5
while i>=1 do
local h=hz[i]
if now>h.ends or(h.follow and not h.follow.position)or(h.holder and not h.holder.Parent)then
hz[i]=hz[n]
hz[n]=nil
if h.shape=="beam" and Farm.Beams[h.id]==h then Farm.Beams[h.id]=nil end
n-=1
h.pos=(h.follow and h.follow.position)or h.pos
h.follow=nil
Farm.GoneIdx=((Farm.GoneIdx or 0)%60)+1
Farm.Gone[Farm.GoneIdx]=h
elseif h~=ignore and(not soon or h.due-now<soon)and Farm.Inside(h,pos,_dP)then
if not hit or(h.shape=="beam" and(hit.shape~="beam" or h.due<hit.due))then hit=h end
if h.shape=="field" then return h end
end
i-=1
end
return hit
end
Farm.SafeSpot=function(r,hit)
local pos=r.Position
local px,py,pz=pos.X,pos.Y,pos.Z
if hit.shape=="field" then
local _ax,bd2,fb,fbd2
for _,q in hit.safe do
local dx,dz=q.X-px,q.Z-pz
local d2=dx*dx+dz*dz
if not fbd2 or d2<fbd2 then fb,fbd2=q,d2 end
local gp,fl=Farm.FloorBelow(q,8)
if fl and fl.Normal.Y>=0.72 and not Farm.InsideBounds(gp)then
local _cJ,gdz=gp.X-px,gp.Z-pz
local _cI=_cJ*_cJ+gdz*gdz
if not bd2 or _cI<bd2 then _ax,bd2=gp,_cI end
end
end
return _ax or fb or hit.pos
end
local zx,zz,_,zn,_hn,zfz,_ho,zfz2=Farm.ZomSnap()
local hp=(hit.follow and hit.follow.position)or hit.pos
local _ao,awayZ=0,0
if hp then
local ax,az=px-hp.X,pz-hp.Z
local am=math.sqrt(ax*ax+az*az)
if am>0.1 then _ao,awayZ=ax/am,az/am end
end
local _dw,laneNZ
if hit.shape=="lane" and hit.to then
local lx,lz=hit.to.X-hit.pos.X,hit.to.Z-hit.pos.Z
local lm=math.sqrt(lx*lx+lz*lz)
if lm>0.1 then _dw,laneNZ=-lz/lm,lx/lm end
end
local _ax,bestScore,_cl,fbScore
local _bI=(hit.r and hit.r>=15)and{8,13,18,24,30}or{8,13,18,24}
for _,_bG in _bI do
for k=1,16 do
local d=DIRS16[k]
local gx,gz=px+d.X*_bG,pz+d.Z*_bG
local _fa=Vector3.new(gx,py,gz)
if Farm.Threat(_fa,3)or Farm.InsideBounds(_fa)then continue end
local gp,fl=Farm.FloorBelow(_fa,4)
if not fl or fl.Normal.Y<0.72 or math.abs(gp.Y-py)>3.5 then continue end
if Farm.InsideBounds(gp)or Farm.Threat(gp,3)or Farm.Threat((pos+gp)*0.5,2,nil,hit)then continue end
local _ea=1000000
for i=1,zn do
local dx,dz=zx[i]-gp.X,zz[i]-gp.Z
local fx,fz=_hn[i]-gp.X,zfz[i]-gp.Z
local _cG,fz2=_ho[i]-gp.X,zfz2[i]-gp.Z
local d2=math.min(dx*dx+dz*dz,fx*fx+fz*fz,_cG*_cG+fz2*fz2)
if d2<_ea then _ea=d2 end
end
local _dZ=math.sqrt(_ea)
local _fR=Farm.SegmentZombieClearance(px,pz,gp.X,gp.Z)
local score=_bG*1.1+math.max(0,16-_dZ)*4.5+math.max(0,10-_fR)*6.0
if _dw then
score-=math.abs(d.X*_dw+d.Z*laneNZ)*6
elseif _ao~=0 or awayZ~=0 then
score-=(d.X*_ao+d.Z*awayZ)*4
end
local clear=Farm.Clear(pos,gp)
if clear then
if not bestScore or score<bestScore then
local s=score-Farm.OpenExits(gp)*3
if not bestScore or s<bestScore then _ax,bestScore=gp,s end
end
elseif not fbScore or score<fbScore then
_cl,fbScore=gp,score
end
end
if _ax and _bG>=13 and bestScore<16 then break end
end
if _ax or _cl then return _ax or _cl end
if _ao~=0 or awayZ~=0 then
local _go=math.max(12,(hit.r or 10)+4)
return Vector3.new(px+_ao*_go,py,pz+awayZ*_go)
end
return pos
end
function Farm.BeamSpot(pos,hit,previous)
local a,b=Farm.BeamSeg(hit)
local _ap=(b-a)*_k
if _ap.Magnitude<0.1 then _ap=(pos-a)*_k end
_ap=_ap.Magnitude>0.1 and _ap.Unit or _d[1]
local _el=Vector3.new(-_ap.Z,0,_ap.X)
local offset=(pos-a):Dot(_el)
local _ax,cost
for _,_bH in{7,11,16}do
for _,slope in{0,0.7,-0.7}do
for _,sign in{1,-1}do
local _go=(_el*sign+_ap*slope).Unit*_bH
local p=pos+_go
if Farm.Threat(p,3)or Farm.InsideBounds(p)then continue end
local floor,ground=Farm.FloorBelow(p,2)
if not ground or ground.Normal.Y<0.72 or Farm.Threat(floor,3)then continue end
if math.abs(floor.Y-pos.Y)>3 or not Farm.Clear(pos,floor)then
continue
end
local _dZ,_dW,crowd=Farm.SpotClearance(p.X,p.Z)
local score=_bH+math.abs(slope)*3+crowd*0.5
+math.max(0,14-_dZ)*4+math.max(0,22-_dW)*2
if offset*sign<-0.1 then score+=12 end
if previous and(previous-pos):Dot(_go)<0 then score+=4 end
if not cost or score<cost then _ax,cost=floor,score end
end
end
if cost and cost<=_bH+3 then break end
end
return _ax
end
function Farm.WaveTick(h,r,now)
local _hj=Farm.Waves
if not _hj or#_hj==0 then return end
local pos=r.Position
local _ha=r.AssemblyLinearVelocity
local g=math.max(workspace.Gravity,1)
local v0=h.UseJumpPower and h.JumpPower or math.sqrt(2*g*math.max(h.JumpHeight,1))
local _gA=math.clamp(v0/g,0.18,0.42)
local st=h:GetState()
local _af=h.FloorMaterial==Enum.Material.Air
or st==Enum.HumanoidStateType.Jumping
or st==Enum.HumanoidStateType.Freefall
for i=#_hj,1,-1 do
local w=_hj[i]
if now>w.ends or(w.holder and not w.holder.Parent)then
_hj[i]=_hj[#_hj]
_hj[#_hj]=nil
else
local _fd
if w.nv and w.nv.Parent then
if w.nv.Value>0 then
_fd=w.nv.Value
if w.inferred and w.lastNv and w.nv.Value>w.lastNv and now-(w.lastNvT or 0)>=0.03 then
w.speed=math.clamp((w.nv.Value-w.lastNv)/(now-w.lastNvT),18,90)
end
w.lastNv,w.lastNvT=w.nv.Value,now
else
_fd=(now-w.start)*w.speed
end
else
_fd=(now-w.start)*w.speed
end
local _eI=(w.holder and w.holder.Parent)and w.holder.Position or w.pos
local d=((pos-_eI)*_k).Magnitude
if d<=w.reach+4 and _fd<=d+w.width+1 and _fd>=-w.speed*0.45 then
local _fe=0
if d>0.1 then
local rx,rz=(pos.X-_eI.X)/d,(pos.Z-_eI.Z)/d
_fe=_ha.X*rx+_ha.Z*rz
end
local _bc=math.max(w.speed-math.clamp(_fe,-20,10),16)
local _gQ=((d+w.width*0.5)-_fd)/_bc
local _gR=(d-_fd)/_bc
if _gQ<=_gA+0.035 and _gR>=-(w.width/math.max(w.speed,1))
and not _af and now-(Farm.LastWaveJump or 0)>=0.06 then
h.Jump=true
if h:GetStateEnabled(Enum.HumanoidStateType.Jumping)then
h:ChangeState(Enum.HumanoidStateType.Jumping)
end
Farm.LastWaveJump=now
_af=true
if not w.counted then
w.counted=true
Farm.Dodges+=1
Farm.DodgeKind="Quake"
end
end
end
end
end
end
function Farm.NovaMove(h,r,goal,now)
local pos=r.Position
if Farm.Clear(pos,goal)then
Farm.NovaPath=nil
h:MoveTo(goal)
return
end
local np=Farm.NovaPath
if np and np.goal and(np.goal-goal).Magnitude<=5 then
local pts=np.pts
while np.i<=#pts do
local wp=pts[np.i]
local p=wp.Position+_I
local _cu=((p-pos)*_k).Magnitude
if _cu>3 or math.abs(p.Y-pos.Y)>3.5 then
if wp.Action==Enum.PathWaypointAction.Jump and not np.jumped and now-(Farm.LastJump or 0)>=0.4 then
np.jumped=true
h.Jump=true
if h:GetStateEnabled(Enum.HumanoidStateType.Jumping)then
h:ChangeState(Enum.HumanoidStateType.Jumping)
end
Farm.LastJump=now
end
h:MoveTo(p)
return
end
np.jumped=nil
np.i+=1
end
Farm.NovaPath=nil
end
if not Farm.NovaComputing and now>=(Farm.NovaNextPath or 0)then
Farm.NovaComputing=true
Farm.NovaNextPath=now+0.45
Farm.NovaPathReq=(Farm.NovaPathReq or 0)+1
local _fu=Farm.NovaPathReq
local _gm=pos
task.spawn(function()
local pf
local ok,pts=pcall(function()
pf=_u:CreatePath({AgentRadius=1.6,AgentHeight=5,AgentCanJump=true,WaypointSpacing=4})
pf:ComputeAsync(_gm,goal)
if pf.Status==Enum.PathStatus.Success then return pf:GetWaypoints()end
end)
if pf then pf:Destroy()end
Farm.NovaComputing=false
if _fu==Farm.NovaPathReq and ok and pts and#pts>=2 then
Farm.NovaPath={pts=pts,i=2,goal=goal}
end
end)
end
h:MoveTo(goal)
end
Farm.Dodge=function()
if not Z.InMission()or Farm.InHq()or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then
Farm.DodgeGoal=nil
return false
end
local h,r=Farm.Char()
if not h then Farm.DodgeGoal=nil return false end
local now=os.clock()
local g=Farm.DodgeGoal
local hit=Farm.Threat(r.Position,2.5)
if not hit and g and g.hit.shape=="beam" and g.hit.ends>now and now-Farm.Dodging<0.35
and not Farm.Threat(g.p,2.5)and not Farm.Threat(Vector3.new(g.p.X,r.Position.Y,g.p.Z),2.5)then
return true
end
if not hit then
Farm.DodgeGoal=nil
return false
end
local _aw=hit.shape=="beam"
local _dj=hit.shape=="field"
local _aD=g and not _aw and not _dj and(now-g.t>0.18)and Farm.SpotClearance(g.p.X,g.p.Z)<8
if not g or g.hit~=hit or now-g.t>(_aw and 0.2 or 0.4)or _aD or Farm.Threat(g.p,2.5,nil,hit)
or(_aw and Farm.Threat(Vector3.new(g.p.X,r.Position.Y,g.p.Z),2.5))then
local p
if _aw then
p=Farm.BeamSpot(r.Position,hit,g and g.p)
if not p then Farm.DodgeGoal=nil return false end
else
p=Farm.SafeSpot(r,hit)
end
if p~=p then p=r.Position end
g={p=p,t=now,hit=hit}
Farm.DodgeGoal=g
end
if Farm.Dodging==0 or now-Farm.Dodging>1 then Farm.Dodges+=1 end
Farm.Dodging=now
Farm.DodgeKind=tostring(hit.kind)
Z.Fleeing=true
Z.Boost=true
Farm.Walking=true
if _dj then
Farm.NovaMove(h,r,g.p,now)
else
h:MoveTo(g.p)
end
return true
end
function Farm.Taken(m)
local t=m:GetAttribute("Taken")
if type(t)~="string" then return false end
return string.find(","..t..",",","..tostring(LocalPlayer.UserId)..",",1,true)~=nil
end
function Farm.LootList(pos)
local list={}
local now=os.clock()
local _cw=workspace:FindFirstChild("ZY_Loot")
for _,m in(_cw and _cw:GetChildren()or{})do
local _fC=m:IsA("Model")and(m:FindFirstChild("Root")or m.PrimaryPart)or(m:IsA("BasePart")and m)
if _fC and not Farm.Taken(m)and(Farm.LootSkip[m]or 0)<now then
table.insert(list,{m=m,p=_fC.Position,d=(_fC.Position-pos).Magnitude})
end
end
local st=workspace:GetServerTimeNow()
local seen={}
local _bS=_a:GetTagged("SupplyDrop")
local _gs=workspace:FindFirstChild("ZY_Supply")
for _,m in(_gs and _gs:GetChildren()or{})do table.insert(_bS,m)end
for _,m in _bS do
local pr=not seen[m]and m:IsDescendantOf(workspace)and m:FindFirstChildWhichIsA("ProximityPrompt",true)
seen[m]=true
local _du=m:GetAttribute("Land")
if pr and pr.Enabled and not Farm.Taken(m)and(Farm.LootSkip[m]or 0)<now
and(m:GetAttribute("Cache")==true or m:GetAttribute("Opened")~=true)
and not(type(_du)=="number" and st<_du)then
local at=pr.Parent
local p=(at:IsA("Attachment")and at.WorldPosition)or(at:IsA("BasePart")and at.Position)or m:GetPivot().Position
local cache=m:GetAttribute("Cache")==true or pr.ObjectText=="Upgrade cache"
table.insert(list,{m=m,p=p,d=(p-pos).Magnitude,prompt=pr,cache=cache})
end
end
table.sort(list,function(a,b)return a.d<b.d end)
return list
end
function Farm.Loot(forward)
local h,r=Farm.Char()
if not h then return false end
local phase=Farm.Phase()
local _eg=Z.Near(2000)
local _en=Farm.Obj[phase]
local _aK=phase=="Break" or phase=="Prepare" or not _eg or _eg.d>State.FarmDist+10
local safe=not _eg or _eg.d>math.max(18,State.FarmDist*0.6)+6
local t
local _aL=phase=="Break" or phase=="Prepare"
if forward and not safe then Farm.LootFor=nil return false end
for _,x in Farm.LootList(r.Position)do
if Farm.Threat(x.p,3)or Farm.SpotClearance(x.p.X,x.p.Z)<14 then continue end
if forward then
local _bD=(x.p-r.Position)*_k
local _ah=_bD:Dot(forward)
if _ah>=0 and _ah<=10 and(_bD-forward*_ah).Magnitude<=6
and math.abs(x.p.Y-r.Position.Y)<5 and Farm.WalkClear(r.Position,Farm.Ground(x.p))then
t=x
break
end
continue
end
local _aI=(phase=="Plant" or phase=="Override")and 40 or(_aL and 5000 or 120)
if x.cache and(safe or Farm.LootFor==x.m)and x.d<=_aI then t=x break end
local _bR=(_en or not _aL)and 45 or 150
if not t and not x.cache and _aK and x.d<=_bR then t=x end
end
if not t then Farm.LootFor=nil return false end
if Farm.LootFor~=t.m then
Farm.LootFor,Farm.LootAt=t.m,os.clock()
Farm.LootLimit=forward and(1.5+(t.prompt and t.prompt.HoldDuration or 0))or(20+t.d/8)
end
if os.clock()-Farm.LootAt>Farm.LootLimit then
Farm.LootSkip[t.m]=os.clock()+90
Farm.LootFor=nil
return false
end
local _cs=((t.p-r.Position)*Vector3.new(1,0,1)).Magnitude
local _hl=t.cache and "upgrade cache" or "supply drop"
if t.prompt then
local reach=math.max(3,(t.prompt.MaxActivationDistance or 8)-1.5)
if _cs<=reach and math.abs(t.p.Y-r.Position.Y)<reach then
Farm.Stop()
Farm.Status="Opening the ".._hl
if os.clock()-(Farm.LastPrompt or 0)>1 then
Farm.LastPrompt=os.clock()
Farm.PromptTries=Farm.PromptTries or{}
local n=(Farm.PromptTries[t.m]or 0)+1
Farm.PromptTries[t.m]=n
local pr=t.prompt
task.spawn(function()
if fireproximityprompt and n%2==1 then
pcall(fireproximityprompt,pr)
else
pcall(function()
pr:InputHoldBegin()
task.wait(pr.HoldDuration+0.15)
pr:InputHoldEnd()
end)
end
end)
local m=t.m
task.delay(pr.HoldDuration+0.8,function()
if(not m:IsDescendantOf(workspace)or Farm.Taken(m)or not pr.Enabled or(not t.cache and m:GetAttribute("Opened")==true))and not(Farm.LootDone or{})[m]then
Farm.LootDone=Farm.LootDone or{}
Farm.LootDone[m]=true
Farm.Looted+=1
Farm.Extra="Opened a ".._hl
end
end)
end
return true
end
end
Farm.Status=string.format("Going to the %s (%d studs)",t.prompt and _hl or "loot",math.floor(_cs))
Farm.Walking=true
Farm.Walk(t.p,"loot")
if not t.prompt and _cs<2.5 and not Farm.LootSkip[t.m]then
Farm.LootSkip[t.m]=os.clock()+3
Farm.Looted+=1
Farm.Extra="Picked up a loot crate"
end
return true
end
function Farm.Evac()
local h,r=Farm.Char()
if not h then Farm.Status="Waiting for your character" return end
if LocalPlayer:GetAttribute("Extracted")then
Farm.Status="On the evac, waiting for the results"
Farm.Stop()
return
end
local _dN=workspace:FindFirstChild(tostring(workspace:GetAttribute("ZY_Map")))
local lz=_dN and _dN:FindFirstChild("LandingZone")
if not lz then Farm.Status="Landing zone not found" return end
Farm.MissionMod=Farm.MissionMod or require(LocalPlayer.PlayerScripts.Client.Mission)
local M=Farm.MissionMod
local phase=Farm.Phase()
local _aE=(phase=="Board" or phase=="Escape")
if not Farm.LzGoal or Farm.LzGoal.part~=lz then
Farm.LzGoal={part=lz,p=Farm.Ground(lz.Position,{lz})}
end
local _dG=lz.CFrame:PointToObjectSpace(r.Position)
local _dg=math.abs(_dG.X)<lz.Size.X/2-2 and math.abs(_dG.Z)<lz.Size.Z/2-2
if _aE and State.InstantEvac then
Farm.Stop()
if(not _dg or not M.boardable)and os.clock()-(Farm.LastEvacTp or 0)>0.45 then
Farm.LastEvacTp=os.clock()
Farm.Status="Teleporting to evac"
_j(r,Farm.LzGoal.p)
task.wait(0.08)
end
if os.clock()-Farm.LastBoard>0.35 then
Farm.LastBoard=os.clock()
Farm.Status="Boarding the evac"
local _fp=Farm.Remote("Board")
if _fp then _fp:FireServer()Farm.Boards+=1 end
end
return
end
if _aE and M.boardable then
Farm.Stop()
if os.clock()-Farm.LastBoard>0.5 then
Farm.LastBoard=os.clock()
Farm.Status="Boarding the evac"
local _fp=Farm.Remote("Board")
if _fp then _fp:FireServer()Farm.Boards+=1 end
end
return
end
if _dg then
Farm.Anchor=lz.Position
Farm.Leash=math.max(8,math.min(lz.Size.X,lz.Size.Z)*0.5-3)
if Z.Near(80)then
Farm.Hunt()
return
end
Farm.Status="In the landing zone, waiting for the evac"
Farm.Stop()
return
end
local _dZ=Farm.SpotClearance(r.Position.X,r.Position.Z)
if not _aE and _dZ<13 then
local nz=Z.Near(80)
local to=State.DetourFarm and Farm.DetourSpot(r.Position,nz and(nz.z.position or nz.p)or lz.Position,20,State.FarmDist,nz and nz.z)or Farm.Flee(r.Position,22)
Farm.Status="Evading horde toward landing zone"
Z.Fleeing=true
Farm.Walking=true
Farm.Walk(to,"kite")
return
end
Farm.Status=string.format("Going to the landing zone (%d studs)",math.floor((lz.Position-r.Position).Magnitude))
Farm.Walking=true
Farm.Walk(Farm.LzGoal.p)
end
function Farm.ObjPrompt(pos)
if not Farm.PromptSet then
Farm.PromptSet={}
for _,pr in workspace:GetDescendants()do
if pr:IsA("ProximityPrompt")then Farm.PromptSet[pr]=true end
end
end
local _ax,bd2
local px,py,pz=pos.X,pos.Y,pos.Z
for pr in Farm.PromptSet do
if not pr.Parent then
Farm.PromptSet[pr]=nil
elseif pr.Enabled and not pr:FindFirstAncestor("ZY_Supply")and not pr:FindFirstAncestor("ZY_Loot")then
local _eN=pr.Parent
local pp=_eN and(_eN:IsA("Attachment")and _eN.WorldPosition or _eN:IsA("BasePart")and _eN.Position or _eN:IsA("Model")and _eN:GetPivot().Position)
local _bQ=pr:FindFirstAncestorWhichIsA("Model")
if pp and not(_bQ and _a:HasTag(_bQ,"SupplyDrop"))then
local dx,dy,dz=pp.X-px,pp.Y-py,pp.Z-pz
local d2=dx*dx+dy*dy+dz*dz
if d2<3600 and(not bd2 or d2<bd2)then _ax,bd2={pr=pr,p=pp},d2 end
end
end
end
return _ax
end
function Farm.HoldPrompt(pr)
local cd=pr.HoldDuration+1.2
if os.clock()-Farm.LastHold<cd then return end
Farm.LastHold=os.clock()
Farm.Plants+=1
Farm.Extra="Used "..tostring(pr.ActionText~=""and pr.ActionText or pr.Name).." at the objective"
task.spawn(function()
if fireproximityprompt then
pcall(fireproximityprompt,pr)
else
pr:InputHoldBegin()
task.wait(pr.HoldDuration+0.1)
pr:InputHoldEnd()
end
end)
end
function Farm.RaidPoint()
local _cA=workspace:GetAttribute("ZY_RaidFront")
local _dN=workspace:FindFirstChild(tostring(workspace:GetAttribute("ZY_Map")))
local pts=_dN and _dN:FindFirstChild("Points")
if not _cA or not pts then return nil end
for _,p in pts:GetChildren()do
if p:IsA("BasePart")and p:GetAttribute("Order")==_cA then
return{p=p.Position,r=p:GetAttribute("Radius")or 40,title=p:GetAttribute("Title")or p.Name}
end
end
end
function Farm.Objective(phase)
Farm.Anchor,Farm.Leash,Farm.HiveFight,Z.Prefer=nil,nil,nil,nil
local h,r=Farm.Char()
if not h then return false end
local _fg=Farm.RaidPoint()
local _cX=workspace:GetAttribute("ZY_HoldPos")
local pos=_fg and _fg.p or(typeof(_cX)=="Vector3" and _cX)or workspace:GetAttribute("ZY_ObjectivePos")
if typeof(pos)~="Vector3" or not(_fg or Farm.Obj[phase])then return false end
local _gE=tostring(workspace:GetAttribute("ZY_Objective")or(_fg and _fg.title)or phase)
if not Farm._lastObjPos or(Farm._lastObjPos-pos).Magnitude>4 or Farm._lastObjPhase~=phase then
Farm._lastObjPos=pos
Farm._lastObjPhase=phase
Farm.ObjArrivedFrom=r.Position
Farm.ResetNav()
end
local pe=workspace:GetAttribute("ZY_PhaseEnds")
local _cR=type(pe)=="number" and pe>workspace:GetServerTimeNow()
local _cs=((pos-r.Position)*Vector3.new(1,0,1)).Magnitude
if phase=="Plant" or phase=="Override" then
local t=Farm.ObjPrompt(pos)
if t then
local reach=math.max(3,t.pr.MaxActivationDistance-2)
local d=(t.p-r.Position).Magnitude
local fd=((t.p-r.Position)*Vector3.new(1,0,1)).Magnitude
local _dZ=Farm.SpotClearance(r.Position.X,r.Position.Z)
local _fb=Farm.SpotClearance(t.p.X,t.p.Z)
if _dZ<13 or(d<=reach+4 and _fb<11)then
Farm.Anchor,Farm.Leash=pos,24
return false
end
if d<=reach or(fd<=3 and d<=t.pr.MaxActivationDistance+2)then
Farm.Stop()
Farm.Status=string.format("%s: holding %s",phase,t.pr.KeyboardKeyCode.Name)
Farm.HoldPrompt(t.pr)
else
Farm.Status=string.format("%s: going to the %s (%d studs)",phase,string.lower(t.pr.ObjectText~=""and t.pr.ObjectText or "objective"),math.floor(d))
Farm.Walking=true
Farm.Walk(fd>3 and t.p or Farm.Ground(t.p))
end
return true
end
end
if phase=="Hive" and not _fg then
Farm.Leash=nil
local ok,list=pcall(Z.Targets,r.Position,2000,false)
local boss
for _,t in(ok and list or{})do
if t.z.cfg and t.z.cfg.Boss then boss=t break end
end
if not boss then Farm.ResetBoss()return false end
if Farm.RecoverBoss(r,boss.z)then return true end
local now=os.clock()
if Farm.Sees(r.Position+Vector3.new(0,1.5,0),boss.z)then Farm.HiveSeen=now end
local bp=boss.z.position or boss.p
local bd=((bp-r.Position)*Vector3.new(1,0,1)).Magnitude
if Farm.HiveSeen and now-Farm.HiveSeen<2 and bd<=State.FarmDist+30 then
Farm.HiveFight,Z.Prefer=boss,boss.z
return false
end
local zn=Z.Near(14)
if zn and zn.d<14 then return false end
Farm.Status=string.format("%s: getting a clear shot at the boss (%d studs)",_gE,math.floor(bd))
Farm.Walking=true
Farm.Walk(bp)
return true
end
if(phase=="Advance" or phase=="Sneak")and not _fg then
Farm.Status=string.format("%s (%d studs)",_gE,math.floor(_cs))
Farm.Checkpoint(h,r,pos,_cR)
return true
end
local hr=workspace:GetAttribute("ZY_HoldRadius")
local _dz=_fg and math.max(8,_fg.r*0.5)or(phase=="Hold" and typeof(_cX)=="Vector3" and type(hr)=="number" and math.max(6,hr*0.7))or((phase=="Plant" or phase=="Override")and 10 or 28)
if Farm.ZoneKey~=pos then Farm.ZoneKey,Farm.ZoneBack=pos,nil end
if _cs>_dz then Farm.ZoneBack=true end
if Farm.ZoneBack and _cs>_dz*0.5 then
Farm.IdleObjAt=nil
local zn=Z.Near(16)
if not(zn and zn.d<16)then
Farm.Status=string.format("%s (%d studs)",_gE,math.floor(_cs))
Farm.Walking=true
Farm.Walk(pos)
return true
end
Farm.Anchor,Farm.Leash=pos,_dz
return false
end
Farm.ZoneBack=nil
if not _cR and not _cX and _cs<=_dz and not Z.Near(120)then
local now=os.clock()
Farm.IdleObjAt=Farm.IdleObjAt or now
if now-Farm.IdleObjAt>=4.0 then
if not Farm.Sweep or(Farm.Sweep.pos-pos).Magnitude>4 then
Farm.Sweep=Farm.BuildSweepPoints(pos,r,false)
end
local sw=Farm.Sweep
local _bq=sw.pts[sw.i]
if not _bq or((_bq-r.Position)*_k).Magnitude<4.0 or now-(sw.ptAt or 0)>3.5 then
sw.i+=1
sw.ptAt=now
if sw.i>#sw.pts then
sw=Farm.BuildSweepPoints(pos,r,sw.pass==1)
Farm.Sweep=sw
end
_bq=sw.pts[sw.i]
end
if _bq then
Farm.Status=string.format("%s: exploring trigger (%d/%d)",_gE,sw.i,#sw.pts)
Farm.Walking=true
Farm.Walk(_bq)
return true
end
end
else
Farm.IdleObjAt=nil
end
Farm.Anchor,Farm.Leash=pos,_dz
return false
end
function Farm.BuildSweepPoints(pos,r,wider)
local _fc={}
local function _Z(_aQ)
if not _aQ then return end
local gp,fl=Farm.FloorBelow(_aQ,6)
if not fl or fl.Normal.Y<0.72 or Farm.InsideBounds(gp)then return end
for _,existing in _fc do
if((existing-gp)*_k).Magnitude<4.5 then return end
end
table.insert(_fc,gp)
end
_Z(pos)
local route=Farm.Route()
if route then
local so,d=Farm.RouteAt(route,pos)
if d<=25 then
local _dS=route[#route].s
for _,off in{8,16,24,-10}do
_Z(Farm.RoutePoint(route,math.clamp(so+off,0,_dS)))
end
end
end
local _dN=_M(tostring(workspace:GetAttribute("ZY_Map")))
if _dN then
for _,fname in{"Passages","Marks"}do
local _cw=_dN:FindFirstChild(fname)
if _cw then
for _,item in _cw:GetDescendants()do
if item:IsA("BasePart")then
local _bG=((item.Position-pos)*_k).Magnitude
if _bG>=8 and _bG<=42 then
_Z(item.Position)
end
end
end
end
end
end
local fp=Farm.Params()
local _cC=Farm.ObjArrivedFrom and((pos-Farm.ObjArrivedFrom)*_k)or Vector3.zero
local _cE=_cC.Magnitude>0.5 and _cC.Unit or(r and r.CFrame.LookVector*_k or Vector3.new(0,0,-1))
if _cE.Magnitude>0.1 then _cE=_cE.Unit end
local _fj=pos+Vector3.new(0,2,0)
local _fk={}
for k=1,8 do
local dir=_d[k]
local hit=workspace:Raycast(_fj,dir*32,fp)
local openDist=hit and(hit.Position-_fj).Magnitude or 32
if openDist>=9 then
local _cD=dir:Dot(_cE)
table.insert(_fk,{dir=dir,openDist=openDist,score=openDist*1.5+_cD*12})
end
end
table.sort(_fk,function(a,b)return a.score>b.score end)
for _,ray in _fk do
local r1=math.min(wider and 16 or 12,ray.openDist-2.5)
_Z(pos+ray.dir*r1)
if ray.openDist>=18 then
local r2=math.min(wider and 28 or 22,ray.openDist-3.0)
_Z(pos+ray.dir*r2)
end
end
return{pos=pos,pts=_fc,i=1,ptAt=os.clock(),startedAt=os.clock(),pass=wider and 2 or 1}
end
function Farm.Finish()
Farm.Stop()
local m=LocalPlayer.PlayerGui:FindFirstChild("ZY_Mission")
local _fw=m and m:FindFirstChild("Results")
if not(_fw and _fw.Visible)then
Farm.Status="Mission over, waiting for the results"
Farm.EndAt=nil
return
end
local _fs=_fw:FindFirstChild("Replay",true)
local _cY=_fw:FindFirstChild("Home",true)
local _aG=(State.FarmEnd=="Replay" and _fs and _fs.Visible)and _fs or _cY
if not(_aG and _aG.Visible)then
Farm.Status="Results up, the game sends you back to the HQ"
return
end
Farm.EndAt=Farm.EndAt or os.clock()
local _cc=State.ReplayDelay
local _ca=10
if os.clock()-Farm.EndAt<_cc or os.clock()-Farm.LastEnd<_ca then
Farm.Status="Results up"
return
end
Farm.LastEnd=os.clock()
Farm.Status=_aG==_fs and "Pressing Replay" or "Going back to the HQ"
Farm.Press(_aG)
Farm.Ends+=1
if _aG==_fs then Farm.Joins+=1 end
end
Farm.Tick=function()
local phase=Farm.Phase()
local _dO=workspace:GetAttribute("ZY_Map")
local _ep=workspace:GetAttribute("ZY_HoldPos")or workspace:GetAttribute("ZY_ObjectivePos")
local _eo=typeof(_ep)=="Vector3" and(not Farm._navObjPos or(Farm._navObjPos-_ep).Magnitude>4)
if Farm._navPhase~=phase or Farm._navMap~=_dO or Farm._navCharacter~=LocalPlayer.Character
or _eo or(not _ep and Farm._navObjPos)then
Farm._navCharacter=LocalPlayer.Character
if Farm._navMap~=_dO or phase=="Lobby" or phase=="Over" then
Farm.RouteMap,Farm.RoutePts,Farm.RouteCheck=nil,nil,nil
end
Farm.ResetBoss()
Farm._navPhase=phase
Farm._navMap=_dO
Farm._navObjPos=typeof(_ep)=="Vector3" and _ep or nil
Farm.ResetNav()
end
local _hh=Farm.BossWatch
if _hh and((_hh.z.health or 1)<=0 or os.clock()-_hh.last>2)then Farm.ResetBoss()end
if os.clock()-Farm.Dodging<0.35 then
Farm.Status="Dodging "..tostring(Farm.DodgeKind)
return
end
if phase=="Lobby" then
if Farm.Teleporting and os.clock()-Farm.Teleporting<20 then
Farm.Status="Teleporting to the mission"
return
end
if State.AutoJoinPlayer then
Farm.JoinFriend()
Farm.Status=Farm.FriendStatus or "Looking for a squad"
return
end
Farm.Stop()
Farm.Join()
elseif phase=="Over" then
Farm.Finish()
elseif Farm.Evacs[phase]then
if LocalPlayer:GetAttribute("Downed")then Farm.Status="Downed" return end
Farm.Evac()
elseif phase==nil then
Farm.Status="Loading"
else
if LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then
Farm.Status="Downed"
Farm.Stop()
return
end
if State.AutoDodge then
local field=Farm.ActiveField()
if field then
local h,r=Farm.Char()
if h then
local sp=Farm.SafeSpot(r,field)
local d=sp and((r.Position-sp)*_k).Magnitude or 0
if sp and d>math.max(2,(field.safeR or 11)-4.5)then
Z.Fleeing,Z.Boost,Farm.Walking=true,true,true
Farm.Status="Moving to Nova safe zone"
Farm.NovaMove(h,r,sp,os.clock())
else
Farm.Stop()
Farm.Status="Holding in Nova safe zone"
end
end
return
end
end
if(phase=="Advance" or phase=="Sneak")and not Farm.RaidPoint()then
if not Farm.Objective(phase)then
Farm.Stop()
Farm.Status="Waiting for checkpoint"
end
return
end
if State.CornerEscape and os.clock()-Farm.LastEscape>=2.5 then
local h,r=Farm.Char()
if h and Farm.IsCornered(h,r)then
local _gh=Farm.FindSafeZone(r)
if _gh and Farm.EscapeToSafe(_gh)then return end
end
end
if State.AutoLoot and Farm.Loot()then
return
end
if Farm.Objective(phase)then
return
end
Farm.Hunt()
end
end
function Farm.Wanted(plr)
return plr~=LocalPlayer and State.JoinWho~=""and plr.Name==State.JoinWho
end
function Farm.Pods()
local list={}
for _,_eU in _a:GetTagged("DeployPad")do
if _eU:IsDescendantOf(workspace)then table.insert(list,_eU)end
end
return list
end
function Farm.FriendPod()
if not Farm.MissionsCfg then
local _es,M=pcall(require,RS.Shared.Config.Missions)
if _es and type(M)=="table" then Farm.MissionsCfg=M end
end
local Missions=Farm.MissionsCfg or{}
for _,_eU in Farm.Pods()do
local _cZ=_eU:GetAttribute("Host")
local plr=_cZ and _x:GetPlayerByUserId(_cZ)
if plr and Farm.Wanted(plr)and _eU:GetAttribute("Forming")==true and _eU:GetAttribute("Deploying")~=true then
local m=Missions[_eU:GetAttribute("Mission")or""]
local _aS=_eU:GetAttribute("Squad")or(type(m)=="table" and m.Squad)or 4
if(_eU:GetAttribute("Count")or 0)<_aS then return _eU,plr end
end
end
return nil
end
function Farm.JoinFriend()
local _eL=LocalPlayer:GetAttribute("Pad")
if _eL then
Farm.FriendStatus="In squad "..tostring(_eL)..", waiting for the host to launch"
return true
end
if State.JoinWho==""then
Farm.FriendStatus="Pick a player to join"
return false
end
if not _x:FindFirstChild(State.JoinWho)then
Farm.FriendStatus=State.JoinWho.." is not in this server"
return false
end
local _eU,plr=Farm.FriendPod()
if not _eU then
Farm.FriendStatus="Waiting for "..State.JoinWho.." to open a squad"
return false
end
local h,r=Farm.Char()
if not h then return false end
local _cH=_eU.Parent and _eU.Parent:FindFirstChild("Gate")
local part=(_cH and _cH:IsA("BasePart")and _cH)or(_cH and _cH:FindFirstChildWhichIsA("BasePart",true))or(_eU:IsA("BasePart")and _eU)or _eU:FindFirstChildWhichIsA("BasePart",true)
if not part then return false end
Farm.FriendStatus="Joining "..plr.DisplayName.."'s squad"
local _cs=((part.Position-r.Position)*Vector3.new(1,0,1)).Magnitude
if _cs>6 then
Farm.Walking=true
Farm.Walk(part.Position)
else
Farm.Stop()
end
if _cs<30 and firetouchinterest and os.clock()-(Farm.LastTouch or 0)>1 then
Farm.LastTouch=os.clock()
pcall(firetouchinterest,r,part,0)
task.wait(0.1)
pcall(firetouchinterest,r,part,1)
end
return true
end
function Farm.Revive()
if not LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("FreeRevive")~=true then return end
if os.clock()-Farm.LastRevive<3 then return end
Farm.LastRevive=os.clock()
local _fp=Farm.Remote("Robux")
if _fp then
_fp:FireServer("Revive")
Farm.Revives+=1
end
end
function Farm.ReviveNearby()
if not State.InstantRevive or not Z.InMission()or LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then return end
local _,r=Farm.Char()
if not r then return end
local now=os.clock()
for _,plr in _x:GetPlayers()do
if plr~=LocalPlayer and plr:GetAttribute("Downed")==true then
local _aW=plr.Character
local _da=_aW and _aW:FindFirstChild("HumanoidRootPart")
local pr=_da and _da:FindFirstChild("Revive")or(_aW and _aW:FindFirstChild("Revive",true))
if _da and pr and pr:IsA("ProximityPrompt")and pr.Enabled then
local reach=(pr.MaxActivationDistance or 10)+2
if(_da.Position-r.Position).Magnitude<=reach and now-(Farm.LastAllyRevive[plr]or 0)>=0.8 then
Farm.LastAllyRevive[plr]=now
if fireproximityprompt then
pcall(fireproximityprompt,pr)
else
task.spawn(function()
pcall(function()
local oh=pr.HoldDuration
pr.HoldDuration=0
pr:InputHoldBegin()
task.wait(0.05)
pr:InputHoldEnd()
pr.HoldDuration=oh
end)
end)
end
Farm.AllyRevives+=1
Farm.Extra="Revived "..plr.DisplayName
end
end
end
end
end
function Farm.Blade()
local _bP=Z.InMission()and LocalPlayer:GetAttribute("Blade")==true and State.AutoBlade and Z.Running
local _hf=_bP and Z.Near(45)~=nil and not LocalPlayer:GetAttribute("Downed")
if _hf and not Farm.BladeHeld then
Farm.BladeHeld=true
pcall(Z.VI.press,Enum.KeyCode.ButtonR2)
elseif not _hf and Farm.BladeHeld then
Farm.BladeHeld=false
pcall(Z.VI.release,Enum.KeyCode.ButtonR2)
end
end
function Farm.Slots()
local _be=LocalPlayer:GetAttribute("Class")or""
for _cd in string.gmatch(LocalPlayer:GetAttribute("Loadouts")or"","[^;]+")do
local k,a,b=string.match(_cd,"^(%w+)=([^/]+)/(.+)$")
if k==_be then return a,b end
end
return nil
end
function Farm.MainGun()
if not Z.InMission()or LocalPlayer:GetAttribute("Downed")or os.clock()-Farm.LastSwap<2 then return end
local a,b=Farm.Slots()
Z.WeaponsCfg=Z.WeaponsCfg or require(RS.Shared.Config.Weapons)
local Weapons=Z.WeaponsCfg
local cur=Z.W.weapon()
if cur and b and a~=b and cur==Weapons[b]then
Farm.LastSwap=os.clock()
Z.VI.tap(Enum.KeyCode.One)
end
end
function Farm.Daily()
if not Farm.InHq()or LocalPlayer:GetAttribute("DailyReady")~=true or os.clock()-Farm.LastDaily<15 then return end
Farm.LastDaily=os.clock()
local _fp=Farm.Remote("Rewards")
if _fp then
_fp:FireServer("Claim")
Farm.Claims+=1
Farm.Extra="Claimed the daily reward"
end
end
function Farm.Quests()
if not Farm.InHq()or os.clock()-Farm.LastQuest<3 then return end
local ok,data=pcall(function()
return _r:JSONDecode(LocalPlayer:GetAttribute("Challenges")or"")
end)
if not ok or type(data)~="table" then return end
for _,kind in{"Daily","Weekly","Vault"}do
for _,row in(type(data[kind])=="table" and data[kind]or{})do
if type(row)=="table" and row[3]==true and row[4]~=true then
Farm.LastQuest=os.clock()
local _fp=Farm.Remote("Rewards")
if _fp then
_fp:FireServer("Quest",kind,row[1])
Farm.Claims+=1
Farm.Extra="Claimed a "..kind.." challenge"
end
return
end
end
end
end
function Farm.Guild()
if not Farm.InHq()or os.clock()-(Farm.LastGuild or 0)<4 then return end
local _fp=Farm.Remote("Guild")
if not _fp then return end
local ok,data=pcall(function()
return _r:JSONDecode(LocalPlayer:GetAttribute("GuildQuests")or"")
end)
if ok and type(data)=="table" and type(data.List)=="table" then
for i,q in data.List do
local _bA=type(q)=="table" and q.Claimed~=true and type(q.Need)=="number" and(tonumber(q.Have)or 0)>=q.Need
if _bA then
Farm.LastGuild=os.clock()
_fp:FireServer("Claim",i)
Farm.Claims+=1
Farm.Extra="Claimed a guild quest"
return
end
end
end
if not State.AutoGuildInvite or(LocalPlayer:GetAttribute("GuildId")or"")~=""then return end
local _eu,invites=pcall(function()
return _r:JSONDecode(LocalPlayer:GetAttribute("GuildInvites")or"[]")
end)
if not _eu or type(invites)~="table" then return end
for _,_dh in invites do
if type(_dh)=="table" and type(_dh.Id)=="string" and#_dh.Id<=64 then
Farm.LastGuild=os.clock()
_fp:FireServer("Respond",_dh.Id,true)
Farm.Extra="Accepted a guild invite"
return
end
end
end
function Farm.Event()
if os.clock()-(Farm.LastEvent or 0)<4 then return end
local _fp=Farm.Remote("Event")
if not _fp then return end
local _bW=math.floor(tonumber(LocalPlayer:GetAttribute("BellsEarned"))or 0)
local _ba={}
for part in string.gmatch(LocalPlayer:GetAttribute("EventTrack")or"","[^,]+")do
local n=tonumber(part)
if n then _ba[n]=true end
end
local cfg
if not Farm.EventsCfg then
local _es,E=pcall(require,RS.Shared.Config.Events)
if _es and type(E)=="table" then Farm.EventsCfg=E end
end
local E=Farm.EventsCfg
if E then
local _et,cur=pcall(E.get,E.Current)
cfg=_et and type(cur)=="table" and cur or nil
end
if cfg and type(cfg.Track)=="table" then
for i,_ek in cfg.Track do
if type(_ek)=="table" and type(_ek.Need)=="number" and _bW>=_ek.Need
and not _ba[i]and _ek.ImplantCase==nil then
Farm.LastEvent=os.clock()
_fp:FireServer("Claim",i)
Farm.Claims+=1
Farm.Extra="Claimed a Christmas track reward"
return
end
end
end
if not cfg or type(cfg.Quests)~="table" or type(cfg.Quests.List)~="table" then return end
local ok,data=pcall(function()
return _r:JSONDecode(LocalPlayer:GetAttribute("EventQuests")or"")
end)
if not ok or type(data)~="table" or type(data.List)~="table" then return end
for _,row in data.List do
local _bA=type(row)=="table" and cfg.Quests.List[row[1]]
if type(_bA)=="table" and type(_bA.Goal)=="number" and(tonumber(row[2])or 0)>=_bA.Goal and not row[3]then
Farm.LastEvent=os.clock()
_fp:FireServer("Quest",row[1])
Farm.Claims+=1
Farm.Extra="Claimed a Christmas quest"
return
end
end
end
function Farm.GiftStop()
Farm.GiftStartedAt,Farm.GiftArrivedAt=nil,nil
if Farm.GiftWalking then
Farm.GiftWalking=false
if not State.AutoFarm and not State.AutoJoinPlayer then
Farm.Stop()
end
end
end
function Farm.Gift()
local now=os.clock()
if not Farm.InHq()or LocalPlayer:GetAttribute("EventGift")~=true or LocalPlayer:GetAttribute("EventGroup")~=true
or State.AutoFarm or State.AutoJoinPlayer or State.AutoGym or now<(Farm.GiftSkipUntil or 0)then
Farm.GiftStop()
return
end
if not Farm.EventsCfg then
local _es,E=pcall(require,RS.Shared.Config.Events)
if _es and type(E)=="table" then Farm.EventsCfg=E end
end
local E,cur=Farm.EventsCfg,nil
if E then
local _et,c=pcall(E.get,E.Current)
if _et and type(c)=="table" then cur=c end
end
local _bz=(cur and type(cur.Decor)=="string" and cur.Decor)or "SlayBellsDecor"
local reach=(cur and type(cur.Daily)=="table" and tonumber(cur.Daily.Reach))or 8
local lobby=_M("Lobby")
local _by=lobby and lobby:FindFirstChild(_bz)
local _gL=_by and _by:FindFirstChild("Tree")
local _gK=_gL and _gL:FindFirstChild("XmasTree")
if not _gK then
Farm.GiftStop()
return
end
local h,r=Farm.Char()
if not h then
Farm.GiftStop()
return
end
local pos=_gK:GetPivot().Position
local _bD=(pos-r.Position)*_k
local d=_bD.Magnitude
if d<=math.max(3.5,reach-1.5)then
if Farm.GiftWalking then
Farm.GiftWalking=false
Farm.Stop()
end
Farm.GiftStartedAt=nil
Farm.GiftArrivedAt=Farm.GiftArrivedAt or now
Farm.Status="Collecting the Christmas present"
if now-Farm.GiftArrivedAt>5 then
Farm.GiftSkipUntil=now+60
Farm.GiftStop()
end
return
end
Farm.GiftArrivedAt=nil
Farm.GiftStartedAt=Farm.GiftStartedAt or now
if now-Farm.GiftStartedAt>15 then
Farm.GiftSkipUntil=now+60
Farm.GiftStop()
return
end
local dir=d>0.1 and(_bD/d)or _d[1]
local goal=Farm.Ground(pos-dir*math.max(4,reach-2.5))
Farm.Status=string.format("Going to the Christmas tree (%d studs)",math.floor(d))
Farm.GiftWalking=true
Farm.Walking=true
Farm.Walk(goal)
end
function Farm.FastForward()
local on=workspace:GetAttribute("ZY_FastForward")
if on==nil or on==true then return end
if os.clock()-(Farm.LastFF or 0)<4 then return end
local _fp=Farm.Remote("FastForward")
if not _fp then return end
Farm.LastFF=os.clock()
_fp:FireServer()
Farm.Extra="Fast forward on"
end
function Farm.Held()
local t={}
for part in string.gmatch(LocalPlayer:GetAttribute("Crates")or"","[^,]+")do
local k,v=string.match(part,"^(%w+)=(%d+)$")
if k then t[k]=tonumber(v)end
end
return t
end
function Farm.Crates()
if not Farm.InHq()or os.clock()-Farm.LastCrate<6 then return end
local _fp=Farm.Remote("Shop")
if not _fp then return end
if State.AutoOpen then
local _cU=Farm.Held()
for _,kind in Farm.Kinds do
if(_cU[kind]or 0)>0 then
Farm.LastCrate=os.clock()
_fp:FireServer("OpenCrate",kind)
Farm.Opened+=1
Farm.Extra="Opened a "..kind.." crate"
return
end
end
end
if State.AutoBuy then
local _eY=Farm.Prices[State.BuyCrate]
local _bm=LocalPlayer:GetAttribute("Credits")or 0
if _eY and _bm-_eY>=State.KeepCredits then
Farm.LastCrate=os.clock()
_fp:FireServer("BuyCrate",State.BuyCrate)
Farm.Bought+=1
Farm.Extra="Bought a "..State.BuyCrate.." crate"
end
end
end
function Farm.Hurt(from,dmg)
local h,r=Farm.Char()
if not r then return end
local now=os.clock()
local pos=r.Position
local cause
for _,list in{Farm.Hazards,Farm.Gone}do
for _,hz in list do
if math.abs(hz.due-now)<1.2 and Farm.Inside(hz,pos,1.5)then cause="missed "..tostring(hz.kind)break end
end
if cause then break end
end
local zn,zd
local ok,list=pcall(Z.Targets,typeof(from)=="Vector3" and from or pos,40,false)
for _,t in(ok and list or{})do
local d=(((t.z.position or t.p)-(typeof(from)=="Vector3" and from or pos))*Vector3.new(1,0,1)).Magnitude
if not zd or d<zd then zn,zd=t.z.kind or t.z.name or(t.z.cfg and t.z.cfg.Name)or"?",d end
end
local fd=typeof(from)=="Vector3" and((from-pos)*Vector3.new(1,0,1)).Magnitude or-1
if not cause then
if fd>=0 and fd<9 then
cause="melee "..tostring(zn or"?")
else cause="ranged "..tostring(zn or"?")end
end
Farm.HurtBy[cause]=(Farm.HurtBy[cause]or 0)+(tonumber(dmg)or 0)
local _cd={t=now,dmg=tonumber(dmg)or 0,cause=cause,from=fd,dodging=now-Farm.Dodging<1,status=Farm.Status,hp=h.Health}
local hn=#Farm.Hurts
if hn>=300 then
Farm.HurtIdx=((Farm.HurtIdx or 0)%300)+1
Farm.Hurts[Farm.HurtIdx]=_cd
else
Farm.Hurts[hn+1]=_cd
end
end
function Farm.Start()
pcall(Farm.Hook)
if not Farm.PromptSet then
Farm.PromptSet={}
for _,pr in workspace:GetDescendants()do
if pr:IsA("ProximityPrompt")then Farm.PromptSet[pr]=true end
end
end
Farm.PromptAddConn=workspace.DescendantAdded:Connect(function(d)
if d:IsA("ProximityPrompt")and Farm.PromptSet then Farm.PromptSet[d]=true end
end)
Farm.PromptRemConn=workspace.DescendantRemoving:Connect(function(d)
if Farm.PromptSet and Farm.PromptSet[d]then Farm.PromptSet[d]=nil end
end)
pcall(function()
Farm.HurtConn=Farm.Remote("PlayerFx").OnClientEvent:Connect(function(kind,a,b)
if kind=="Hurt" and Z.Running then pcall(Farm.Hurt,a,b)end
end)
end)
if not Farm.WaveConn then
Farm.WaveConn=_B.Stepped:Connect(function()
if not Z.Running then
if Farm.WaveConn then Farm.WaveConn:Disconnect()Farm.WaveConn=nil end
return
end
if not State.AutoDodge or not Farm.Waves or#Farm.Waves==0 or not Z.InMission()or Farm.InHq()then return end
if LocalPlayer:GetAttribute("Downed")or LocalPlayer:GetAttribute("Floored")then return end
local h,r=Farm.Char()
if h then pcall(Farm.WaveTick,h,r,os.clock())end
end)
end
local function _hi(tg)
if not tg or Farm.WaveAddFolder==tg then return end
if Farm.WaveAddConn then Farm.WaveAddConn:Disconnect()Farm.WaveAddConn=nil end
Farm.WaveAddFolder=tg
for _,child in tg:GetChildren()do
pcall(Farm.AdoptWavePart,child)
pcall(Farm.AdoptFieldPart,child)
end
Farm.WaveAddConn=tg.ChildAdded:Connect(function(child)
if Z.Running and State.AutoDodge then
task.defer(function()
pcall(Farm.AdoptWavePart,child)
pcall(Farm.AdoptFieldPart,child)
end)
end
end)
end
_hi(_M("ZY_Telegraphs"))
task.spawn(function()
local _dy,lastPhase=workspace:GetAttribute("ZY_Map"),nil
while Z.Running do
local _dN,phase=workspace:GetAttribute("ZY_Map"),Farm.Phase()
if _dN~=_dy or(phase~=lastPhase and(phase=="Over" or phase=="Lobby" or not phase))then
Farm.ResetDodge()
end
_dy,lastPhase=_dN,phase
_hi(_M("ZY_Telegraphs"))
if State.AutoDodge then
local ok,moved=pcall(Farm.Dodge)
if not(ok and moved)and Farm.Dodging>0 and os.clock()-Farm.Dodging>0.35 and not State.AutoFarm and Farm.Walking then
Farm.Stop()
end
end
if State.InstantRevive then
pcall(Farm.ReviveNearby)
end
if State.CornerEscape and not State.AutoFarm and Z.InMission()and os.clock()-Farm.LastEscape>=2.5
and os.clock()-Farm.Dodging>=0.35 then
local h,r=Farm.Char()
if h and not LocalPlayer:GetAttribute("Downed")and not LocalPlayer:GetAttribute("Floored")and Farm.IsCornered(h,r)then
local _gh=Farm.FindSafeZone(r)
if _gh then pcall(Farm.EscapeToSafe,_gh)end
end
end
task.wait(0.05)
end
if Farm.AttackConn then Farm.AttackConn:Disconnect()end
if Farm.BeamConn then Farm.BeamConn:Disconnect()end
if Farm.NavConn then Farm.NavConn:Disconnect()Farm.NavConn=nil end
if Farm.WaveConn then Farm.WaveConn:Disconnect()Farm.WaveConn=nil end
if Farm.WaveAddConn then Farm.WaveAddConn:Disconnect()Farm.WaveAddConn=nil Farm.WaveAddFolder=nil end
if Farm.PromptAddConn then Farm.PromptAddConn:Disconnect()Farm.PromptAddConn=nil end
if Farm.PromptRemConn then Farm.PromptRemConn:Disconnect()Farm.PromptRemConn=nil end
end)
pcall(function()
LocalPlayer.OnTeleport:Connect(function(st)
if st==Enum.TeleportState.Failed then
Farm.Teleporting=nil
Farm.LastJoin=0
elseif st==Enum.TeleportState.RequestedFromServer or st==Enum.TeleportState.Started or st==Enum.TeleportState.InProgress then
Farm.Teleporting=os.clock()
end
end)
end)
pcall(function()
local rp=Farm.Remote("RaidParty")
if rp then
Farm.InviteConn=rp.OnClientEvent:Connect(function(kind,who)
if kind=="Invited" and Z.Running and typeof(who)=="Instance" and who:IsA("Player")
and(State.AutoAccept or(State.AutoJoinPlayer and Farm.Wanted(who)))then
task.wait(1)
rp:FireServer("Accept",who)
Farm.Extra="Accepted a party invite from "..who.Name
end
end)
end
end)
task.spawn(function()
local _hg=false
while Z.Running do
if State.AutoJoinPlayer and not State.AutoFarm and Farm.InHq()then
_hg=true
local ok,err=pcall(Farm.JoinFriend)
if not ok then Farm.FriendStatus="Error: "..tostring(err)end
Farm.Status=Farm.FriendStatus or "Looking for a squad"
elseif State.AutoFarm then
_hg=true
local ok,err=pcall(Farm.Tick)
if not ok then Farm.Status="Error: "..tostring(err)end
elseif _hg then
_hg=false
Farm.ResetBoss()
pcall(Farm.Stop)
Farm.ResetNav()
Farm.Status="Idle"
end
if State.AutoRevive then pcall(Farm.Revive)end
if State.AutoFastForward then pcall(Farm.FastForward)end
pcall(Farm.Blade)
if State.AutoFarm then pcall(Farm.MainGun)end
task.wait(0.15)
end
pcall(Farm.Stop)
if Farm.BladeHeld then pcall(Z.VI.release,Enum.KeyCode.ButtonR2)end
if Farm.InviteConn then Farm.InviteConn:Disconnect()end
if Farm.HurtConn then Farm.HurtConn:Disconnect()end
end)
task.spawn(function()
while Z.Running do
if State.AutoDaily then pcall(Farm.Daily)end
if State.AutoQuest then pcall(Farm.Quests)end
if State.AutoGuild or State.AutoGuildInvite then pcall(Farm.Guild)end
if State.AutoEvent then pcall(Farm.Event)end
if State.AutoGift then
pcall(Farm.Gift)
elseif Farm.GiftWalking then
pcall(Farm.GiftStop)
end
if State.AutoOpen or State.AutoBuy then pcall(Farm.Crates)end
task.wait(1)
end
end)
end
local Steady={Saved={},SavedRaw={},Spread=0,Recoil=0,Rapid=false,RapidTime=1,FireMul=1}
getgenv().SlimeZDay.Steady=Steady
Steady.SpreadKeys={"Hip","Aim","Move","Air","PerShot","Max"}
Steady.RecoilKeys={"Climb","Side","Punch","Shake"}
Steady.PelletKeys={"PelletSpread"}
function Steady.Weapons()
if not Steady.W then
local ok,W=pcall(function()return require(RS.Shared.Config.Weapons)end)
if ok and type(W)=="table" then Steady.W=W end
end
return Steady.W
end
function Steady.Scale(t,keys,factor)
if type(t)~="table" then return end
local rec=Steady.Saved[t]
if not rec then rec={}Steady.Saved[t]=rec end
for _,k in keys do
if type(t[k])=="number" then
if rec[k]==nil then rec[k]=t[k]end
if factor>=1 then
t[k]=rec[k]
rec[k]=nil
else
t[k]=rec[k]*factor
end
end
end
end
function Steady.Set(t,_dq,_gZ)
if type(t)~="table" or t[_dq]==nil then return end
local rec=Steady.SavedRaw[t]
if not rec then rec={}Steady.SavedRaw[t]=rec end
if rec[_dq]==nil then rec[_dq]=t[_dq]end
if _gZ==nil then
t[_dq]=rec[_dq]
rec[_dq]=nil
else
t[_dq]=_gZ
end
end
function Steady.Apply(spreadPct,recoilPct)
local W=Steady.Weapons()
if not W then return false end
local sp=math.clamp(tonumber(spreadPct)or 0,0,80)
local rc=math.clamp(tonumber(recoilPct)or 0,0,80)
local sf=1-sp/100
local pf=1-(sp*0.5)/100
local rf=1-rc/100
for _,w in W do
if type(w)=="table" and w.Model then
Steady.Scale(w.Spread,Steady.SpreadKeys,sf)
Steady.Scale(w,Steady.PelletKeys,pf)
Steady.Scale(w.Recoil,Steady.RecoilKeys,rf)
end
end
Steady.Spread,Steady.Recoil=sp,rc
return true
end
function Steady.ApplyRapid(on,dumpSec)
local W=Steady.Weapons()
if not W then return false end
local _fL=math.clamp(tonumber(dumpSec)or 1,0.25,2.5)
local _cq=math.max(tonumber(LocalPlayer:GetAttribute("FireRateMul"))or 1,0.2)
for _,w in W do
if type(w)=="table" and w.Model then
if on then
local _eF=(Steady.SavedRaw[w]and Steady.SavedRaw[w].RPM)or w.RPM
if type(_eF)=="number" and _eF>0 then
local _dM=(type(w.MagSize)=="number" and w.MagSize>0)and w.MagSize or 30
local _gD=math.clamp(math.max(_eF*2.5,(_dM*60)/(_fL*_cq)),_eF,12000)
Steady.Set(w,"RPM",_gD)
end
if w.Mode~=nil and w.Mode~="Auto" then
Steady.Set(w,"Mode","Auto")
end
if type(w.BurstDelay)=="number" then
Steady.Set(w,"BurstDelay",math.min(w.BurstDelay,0.02))
end
if type(w.Pump)=="table" and type(w.Pump.Time)=="number" then
Steady.Set(w.Pump,"Time",math.min(w.Pump.Time,0.03))
end
if type(w.BoltAction)=="table" then
if type(w.BoltAction.Time)=="number" then
Steady.Set(w.BoltAction,"Time",math.min(w.BoltAction.Time,0.03))
end
if type(w.BoltAction.Delay)=="number" then
Steady.Set(w.BoltAction,"Delay",math.min(w.BoltAction.Delay,0.02))
end
end
if type(w.Spin)=="table" and type(w.Spin.Up)=="number" then
Steady.Set(w.Spin,"Up",math.min(w.Spin.Up,0.05))
end
else
Steady.Set(w,"RPM",nil)
Steady.Set(w,"Mode",nil)
Steady.Set(w,"BurstDelay",nil)
if type(w.Pump)=="table" then
Steady.Set(w.Pump,"Time",nil)
end
if type(w.BoltAction)=="table" then
Steady.Set(w.BoltAction,"Time",nil)
Steady.Set(w.BoltAction,"Delay",nil)
end
if type(w.Spin)=="table" then
Steady.Set(w.Spin,"Up",nil)
end
end
end
end
Steady.Rapid,Steady.RapidTime,Steady.FireMul=on==true,_fL,_cq
return true
end
function Steady.Start()
task.spawn(function()
while Z.Running do
if State.SpreadControl~=Steady.Spread or State.RecoilControl~=Steady.Recoil then
pcall(Steady.Apply,State.SpreadControl,State.RecoilControl)
end
local fm=math.max(tonumber(LocalPlayer:GetAttribute("FireRateMul"))or 1,0.2)
if State.RapidFire~=Steady.Rapid or(State.RapidFire and(State.RapidFireTime~=Steady.RapidTime or math.abs(fm-Steady.FireMul)>0.02))then
pcall(Steady.ApplyRapid,State.RapidFire,State.RapidFireTime)
end
task.wait(0.5)
end
pcall(Steady.Apply,0,0)
pcall(Steady.ApplyRapid,false,1)
end)
end
local Boost={Saved=setmetatable({},{__mode="k"}),On=false,Count=0}
getgenv().SlimeZDay.Boost=Boost
function Boost.Set(_en,prop,_gZ)
local rec=Boost.Saved[_en]
if not rec then rec={}Boost.Saved[_en]=rec end
local ok,cur=pcall(function()return _en[prop]end)
if not ok then return end
if rec[prop]==nil then rec[prop]=cur end
pcall(function()_en[prop]=_gZ end)
end
function Boost.Piece(d)
local _do=workspace:FindFirstChild("ZY_Telegraphs")
if _do and d:IsDescendantOf(_do)then return end
if d:IsA("BasePart")then
if d.CastShadow then Boost.Set(d,"CastShadow",false)end
if d.Material~=Enum.Material.SmoothPlastic and d.Material~=Enum.Material.Neon and d.Material~=Enum.Material.ForceField then
Boost.Set(d,"Material",Enum.Material.SmoothPlastic)
end
if d.Reflectance>0 then Boost.Set(d,"Reflectance",0)end
if d:IsA("MeshPart")and d.TextureID~=""then Boost.Set(d,"TextureID","")end
elseif d:IsA("Texture")or d:IsA("Decal")then
if d.Transparency<1 then Boost.Set(d,"Transparency",1)end
elseif d:IsA("SurfaceAppearance")or d:IsA("MaterialVariant")then
Boost.Set(d,"Parent",nil)
elseif d:IsA("SpecialMesh")then
if d.TextureId~=""then Boost.Set(d,"TextureId","")end
elseif d:IsA("Shirt")then
Boost.Set(d,"ShirtTemplate","")
elseif d:IsA("Pants")then
Boost.Set(d,"PantsTemplate","")
elseif d:IsA("ShirtGraphic")then
Boost.Set(d,"Graphic","")
elseif d:IsA("ParticleEmitter")or d:IsA("Trail")or d:IsA("Beam")then
if d.Enabled then Boost.Set(d,"Enabled",false)end
elseif d:IsA("Light")then
if d.Shadows then Boost.Set(d,"Shadows",false)end
elseif d:IsA("Fire")or d:IsA("Smoke")or d:IsA("Sparkles")then
Boost.Set(d,"Enabled",false)
elseif d:IsA("Explosion")then
Boost.Set(d,"Visible",false)
end
end
function Boost.Apply()
local L=_s
Boost.Set(L,"GlobalShadows",false)
Boost.Set(L,"ShadowSoftness",0)
Boost.Set(L,"EnvironmentDiffuseScale",0)
Boost.Set(L,"EnvironmentSpecularScale",0)
Boost.Set(L,"FogEnd",100000)
for _,c in L:GetDescendants()do
if c:IsA("PostEffect")then
if c.Enabled then Boost.Set(c,"Enabled",false)end
elseif c:IsA("Atmosphere")then
Boost.Set(c,"Density",0)
Boost.Set(c,"Haze",0)
Boost.Set(c,"Glare",0)
elseif c:IsA("Sky")then
Boost.Set(c,"CelestialBodiesShown",false)
Boost.Set(c,"StarCount",0)
end
end
local T=workspace.Terrain
Boost.Set(T,"WaterWaveSize",0)
Boost.Set(T,"WaterWaveSpeed",0)
Boost.Set(T,"WaterReflectance",0)
Boost.Set(T,"WaterTransparency",0)
Boost.Set(T,"Decoration",false)
local _bd=T:FindFirstChildOfClass("Clouds")
if _bd then Boost.Set(_bd,"Enabled",false)end
pcall(function()Boost.Set(settings().Rendering,"QualityLevel",Enum.QualityLevel.Level01)end)
pcall(function()Boost.Set(settings().Rendering,"MeshPartDetailLevel",Enum.MeshPartDetailLevel.Level04)end)
pcall(function()Boost.Set(UserSettings():GetService("UserGameSettings"),"SavedQualityLevel",Enum.SavedQualitySetting.QualityLevel1)end)
if not Boost.Conn then
Boost.Conn=workspace.DescendantAdded:Connect(function(d)
task.defer(function()
if Boost.On and d.Parent then pcall(Boost.Piece,d)end
end)
end)
local n=0
for _,d in workspace:GetDescendants()do
if not Boost.On or not Z.Running then break end
pcall(Boost.Piece,d)
n+=1
if n%3000==0 then task.wait()end
end
Boost.Count=n
end
end
function Boost.Restore()
if Boost.Conn then Boost.Conn:Disconnect()Boost.Conn=nil end
local _fI={}
for _en,rec in Boost.Saved do _fI[_en]=rec end
table.clear(Boost.Saved)
for _en,rec in _fI do
for prop,v in rec do
if prop~="Parent" then pcall(function()_en[prop]=v end)end
end
end
for _en,rec in _fI do
if rec.Parent~=nil then pcall(function()_en.Parent=rec.Parent end)end
end
end
function Boost.Kill(d)
local _do=workspace:FindFirstChild("ZY_Telegraphs")
if _do and d:IsDescendantOf(_do)then return end
if d:IsA("Decal")or d:IsA("Texture")or d:IsA("SurfaceAppearance")or d:IsA("MaterialVariant")or d:IsA("Clothing")or d:IsA("ShirtGraphic")then
d:Destroy()
elseif d:IsA("MeshPart")then
if d.TextureID~=""then d.TextureID=""end
elseif d:IsA("SpecialMesh")then
if d.TextureId~=""then d.TextureId=""end
elseif d:IsA("ParticleEmitter")then
d.Enabled=false
d.Lifetime=NumberRange.new(0)
elseif d:IsA("Trail")or d:IsA("Beam")or d:IsA("Fire")or d:IsA("Smoke")or d:IsA("Sparkles")then
d.Enabled=false
end
end
function Boost.Strip()
if Boost.Stripping then return end
Boost.Stripping=true
if not Boost.StripConn then
Boost.StripConn=workspace.DescendantAdded:Connect(function(d)
task.defer(function()
if d.Parent then pcall(Boost.Kill,d)end
end)
end)
end
local n=0
for _,d in workspace:GetDescendants()do
if not Z.Running then break end
pcall(Boost.Kill,d)
n+=1
if n%3000==0 then task.wait()end
end
Boost.Stripped=n
Boost.Stripping=false
return n
end
function Boost.Start()
task.spawn(function()
local _aS,no3d=60,false
while Z.Running do
if State.BoostFps then
Boost.On=true
pcall(Boost.Apply)
elseif Boost.On then
Boost.On=false
pcall(Boost.Restore)
end
if setfpscap and _aS~=State.FpsCap then
_aS=State.FpsCap
pcall(setfpscap,_aS>=240 and 0 or _aS)
end
if no3d~=State.No3D then
no3d=State.No3D
pcall(function()_B:Set3dRenderingEnabled(not no3d)end)
end
task.wait(1)
end
Boost.On=false
pcall(Boost.Restore)
if Boost.StripConn then Boost.StripConn:Disconnect()Boost.StripConn=nil end
if no3d then pcall(function()_B:Set3dRenderingEnabled(true)end)end
if setfpscap and _aS and _aS~=60 then pcall(setfpscap,60)end
end)
end
local Config={Version="ZDay 2.1",Ready=false,Defaults=table.clone(State),Seen={},Revision=0}
do
local C=Config
local _eB=SlimeUI.Options
local _cw=SlimeUI.Folder or "SlimeHub"
local _cp=_cw.."/configs/OperationZDay.json"
local function _bs()
return not C.Closed and _i.SlimeZDay and _i.SlimeZDay.Config==C
end
local function _em(message,kind)
pcall(_N.Notify,_N,{Title="Config",Content=message,Type=kind or "Warning",Duration=4})
end
local function status(message)
C.Status=message
if C.Label then
local _gl=C.LastSaved and os.date("%H:%M:%S",C.LastSaved)or"—"
local _dt=string.format("%s  \u{b7}  Shared\n%s  \u{b7}  Last saved %s",C.Version,message,_gl)
if C.Shown~=_dt then
C.Shown=_dt
pcall(C.Label.Set,C.Label,_dt)
end
end
end
local function _ft(err)
C.LastError=tostring(err)
status("Error \u{b7} "..C.LastError)
if not C.LastAlert or os.clock()-C.LastAlert>5 then
C.LastAlert=os.clock()
_em(C.LastError,"Error")
end
return false
end
local function _aX(values)
for k,v in values do
local _bB=C.Defaults[k]
if _bB~=nil then
assert(type(v)==type(_bB),"Invalid setting "..k)
if type(v)=="number" then assert(math.abs(v)<math.huge,"Invalid number "..k)end
end
end
end
local _fy={
"FastFarm","FarmAbove","HighMin","FloatAbove","FloatMode","FloatHeight",
"FloatAirTime","SafeFarm","EscapeMode","TpLoot","MapPresets","Presets",
"DirectHit","NoReload","NoRecoil","NoSpread",
}
local function _dV(values)
for _,_dq in _fy do values[_dq]=nil end
end
local function _bx(raw)
local ok,data=pcall(_r.JSONDecode,_r,raw)
assert(ok and type(data)=="table" and raw:match("^%s*{"),"Invalid config JSON")
assert(data.Schema==nil or data.Schema==2,"Unsupported config version")
if data.SavedAt~=nil then
assert(type(data.SavedAt)=="number" and data.SavedAt>=0 and data.SavedAt<32503680000,"Invalid save time")
end
local _ds=false
for flag in C.Defaults do
if data[flag]~=nil then _ds=true break end
end
assert(_ds,"Empty or unknown config")
local _dp=data["Map".."Presets"]~=false
if data.Presets~=nil then
assert(type(data.Presets)=="table","Invalid presets")
for id,profile in data.Presets do
assert(type(id)=="string" and type(profile)=="table","Invalid map preset")
_dV(profile)
_aX(profile)
end
if _dp and type(data.FarmMission)=="string" then
local _V=Farm.Missions[data.FarmMission]
local _W=_V and data.Presets[_V]
if type(_W)=="table" then
for k,v in _W do
if C.Defaults[k]~=nil and k~="AutoSave" and k~="AutoLoad" then
data[k]=v
end
end
end
end
end
_dV(data)
_aX(data)
return data
end
local function _fl(_eP)
assert(type(readfile)=="function" and type(isfile)=="function","Config file access unavailable")
if not isfile(_eP)then return nil end
local raw=readfile(_eP)
assert(type(raw)=="string","Cannot read config")
return raw
end
local function _hb(_eP,raw)
writefile(_eP,raw)
assert(readfile(_eP)==raw,"Config verification failed")
end
local function _ar(i)
return _cp..".bak"..i
end
local function _bf(data,recovery)
assert(type(writefile)=="function","Config writing unavailable")
if type(makefolder)=="function" and type(isfolder)=="function" then
for _,dir in{_cw,_cw.."/configs"}do
if not isfolder(dir)then makefolder(dir)end
end
end
local _ew=_fl(_cp)
local _gI=C.Torn~=nil and _ew==C.Torn
assert(recovery or _ew==C.Raw or _gI or(C.PendingRaw and _ew==C.PendingRaw),
"Config changed on disk. Load Now before saving.")
local raw=_r:JSONEncode(data)
_bx(raw)
_hb(_cp..".tmp",raw)
if _ew and _ew~=raw and not _gI then
if pcall(_bx,_ew)then
if _fl(_ar(1))~=_ew then
for i=2,1,-1 do
local _eZ=_fl(_ar(i))
if _eZ and pcall(_bx,_eZ)then _hb(_ar(i+1),_eZ)end
end
_hb(_ar(1),_ew)
end
else
assert(recovery,"Invalid config. Restore a backup first.")
_hb(_cp..".corrupt",_ew)
end
end
assert(_bs()and _fl(_cp)==_ew,"Config owner or file changed")
C.PendingRaw=raw
local ok,err=pcall(_hb,_cp,raw)
if not ok then
local _fm,observed=pcall(_fl,_cp)
if _fm and _bs()and observed~=_ew and observed and not pcall(_bx,observed)then
C.Torn=observed
if C.Raw then pcall(_hb,_cp,C.Raw)end
end
error(err,0)
end
C.Torn,C.PendingRaw=nil,nil
return raw
end
local function _gZ(flag)
local v=_eB[flag].Value
if v==nil then return C.Defaults[flag]end
return v
end
local function _am(flag,v)
local _ak=_eB[flag]
if v==nil then v=C.Defaults[flag]end
if flag=="JoinWho" and v==""then v=nil end
if _ak.Value~=v then _ak:Set(v,true)end
local _X=_gZ(flag)
State[flag],C.Seen[flag]=_X,_X
if flag=="AutoDodge" and not _X then Farm.ResetDodge()end
end
local function _db(_bJ,defer)
C.Ready=false
C.Doc,C.Deferred=_bJ,defer
if defer then
_am("AutoLoad",false)
_am("AutoSave",_bJ.AutoSave)
for flag in C.Defaults do C.Seen[flag]=_gZ(flag)end
else
for flag in C.Defaults do
if flag~="AutoFarm" then _am(flag,_bJ[flag])end
end
_am("AutoFarm",_bJ.AutoFarm)
end
C.Loaded,C.Ready=not defer,true
end
function C.Load(startup)
if C.Busy or not _bs()then return false end
local ok,err=pcall(function()
local raw=_fl(_cp)
if not raw then
assert(not C.Raw and not _fl(_cp..".tmp")and not _fl(_ar(1)),"Config missing. Check backups.")
if not startup then
_em("No config saved yet. Use Save Now first.")
return false
end
end
local _bJ=raw and _bx(raw)or table.clone(C.Defaults)
_db(_bJ,startup and _bJ.AutoLoad==false)
C.Raw,C.Loaded=raw,raw~=nil and not C.Deferred
C.Dirty,C.Meta,C.Blocked,C.Force=false,false,false,false
C.Due,C.ControlDue,C.Retry,C.LastError=nil,nil,0,nil
C.Torn,C.PendingRaw=nil,nil
C.LastSaved=type(_bJ.SavedAt)=="number" and _bJ.SavedAt or nil
status(C.Deferred and "Auto Load off \u{b7} Restore to resume" or raw and "Loaded" or "New config")
end)
if not ok then
C.Blocked,C.Ready=true,true
return _ft(err)
end
return err~=false
end
function C.Flush(force)
if C.Busy or C.Blocked or not _bs()or not C.Ready then return false end
if force then C.Force=true end
local _cB=C.Force or(State.AutoSave and C.Dirty)
if not _cB and not C.Meta then return true end
C.Busy=true
local _fz,savedAt=C.Revision,os.time()
local ok,raw=pcall(function()
local _bJ=_cB and table.clone(C.Doc)or(C.Raw and _bx(C.Raw)or table.clone(C.Defaults))
_bJ.AutoSave,_bJ.AutoLoad=State.AutoSave,State.AutoLoad
_bJ.Schema,_bJ.SavedAt=2,savedAt
return _bf(_bJ,false)
end)
C.Busy=false
if not ok then
C.Retry=math.min(3,(C.Retry or 0)+1)
C.Due=os.clock()+({1,3,10})[C.Retry]
return _ft(raw)
end
C.Raw,C.LastSaved,C.Retry,C.LastError=raw,savedAt,0,nil
if _fz==C.Revision then
if _cB then C.Dirty=false end
C.Meta,C.Due,C.ControlDue,C.Force=false,nil,nil,false
end
status(C.Dirty and "Unsaved changes" or C.Deferred and "Saved \u{b7} Auto Load off" or "Saved")
return true
end
local function _aV(flag)
if not C.Ready or C.Blocked or not _bs()then return end
local v=_gZ(flag)
if C.Seen[flag]==v then return end
C.Seen[flag],State[flag]=v,v
C.Revision+=1
if flag=="AutoLoad" or flag=="AutoSave" then
C.Doc[flag],C.Meta=v,true
if flag=="AutoLoad" and v and C.Deferred then
_db(C.Doc,false)
end
C.Flush()
return
end
C.Doc[flag],C.Dirty=v,true
local now=os.clock()
if _eB[flag].Type~="Slider" then C.ControlDue=C.ControlDue or now+0.15 end
C.Due=math.min(C.ControlDue or math.huge,now+0.3)
status(State.AutoSave and "Pending" or "Unsaved changes")
end
local function _fK()
if not C.Ready or C.Blocked then return end
for flag in C.Defaults do
if flag~="AutoLoad" and flag~="AutoSave" then
_aV(flag)
end
end
_aV("AutoSave")
_aV("AutoLoad")
end
function C.Tick()
if not _bs()or C.Blocked then return end
local now=os.clock()
if now>=C.NextScan then
C.NextScan=now+1
_fK()
end
if C.Due and now>=C.Due then
if C.Force or C.Meta or State.AutoSave then C.Flush()else C.Due,C.ControlDue=nil,nil end
end
end
local function _bg(_T)
local now=os.clock()
if C.Confirm==_T and now<C.ConfirmUntil then
C.Confirm=nil
return true
end
C.Confirm,C.ConfirmUntil=_T,now+5
_em("Press again within 5 seconds to confirm ".._T..".")
return false
end
local function _fr(_bJ,recovery)
local now=os.time()
_bJ.Schema,_bJ.SavedAt=2,now
local raw=_bf(_bJ,recovery)
_db(_bJ,false)
C.LastSaved,C.Raw,C.LastError=now,raw,nil
C.Dirty,C.Meta,C.Due,C.Force,C.Retry,C.Blocked=false,false,nil,false,0,false
C.ControlDue=nil
status("Saved")
end
function C.Action(_T)
if not _bs()or C.Busy then return end
if _T=="Load" then
if not C.Dirty or _bg("discard unsaved changes")then C.Load(false)end
return
end
if C.Blocked and _T~="Backup" and _T~="Reset all" then
_em("Saving paused. Load a valid config or restore a backup.")
return
end
if _T=="Resume" then
if not State.AutoLoad then
_eB.AutoLoad:Set(true)
elseif not C.Dirty or _bg("reload saved settings")then
C.Load(false)
end
return
end
_fK()
if _T=="Save" then C.Flush(true)return end
local _bh=_T
if _T=="Backup" then
_bh="restore "..C.Backup
end
if not _bg(_bh)then return end
C.Busy=true
local ok,err=pcall(function()
if _T=="Backup" then
local _eP=C.Backup=="Staged" and _cp..".tmp" or _ar(C.Backup:sub(-1))
_fr(_bx(assert(_fl(_eP),"No such backup")),true)
elseif _T=="Reset all" then
_fr(table.clone(C.Defaults),C.Blocked)
end
end)
C.Busy=false
if not ok then
_ft(err)
end
end
function C.Start()
C.Doc,C.NextScan,C.Revision=table.clone(C.Defaults),0,0
for flag in C.Defaults do
local _eA=assert(_eB[flag],"Missing config control "..flag)
local _fT=_eA.Set
function _eA:Set(v,silent)
_fT(self,v,silent)
if not silent then
local ok,err=pcall(_aV,flag)
if not ok then _ft(err)end
end
end
end
C.Load(true)
local function _bO()
if not _bs()then return end
_fK()
C.Flush()
end
local _bi={}
local function close()
if C.Closed then return end
pcall(_bO)
C.Closed=true
for _,conn in _bi do conn:Disconnect()end
end
local _bF=_N.Destroy
function _N:Destroy(...)
close()
return _bF(self,...)
end
table.insert(_bi,_N.Gui.Destroying:Connect(close))
table.insert(_bi,LocalPlayer.OnTeleport:Connect(_bO))
table.insert(_bi,_x.PlayerRemoving:Connect(function(player)
if player==LocalPlayer then _bO()end
end))
task.spawn(function()
while _bs()do
if _N.Destroyed or not Z.Alive()then break end
local ok,err=pcall(C.Tick)
if not ok then _ft(err)end
task.wait(0.04)
end
close()
end)
end
end
_i.SlimeZDay.Config=Config
local _q=_N:Tab({Name="Home",Icon="home",Description="How your session is going"})
_q:Discord({Invite=_h,Name="Slime Hub Discord",Text="Updates, free keys and help from the community"})
_q:Stats()
local h1,h2=_q:Columns(2)
h1:Session()
local Counters=h2:Counters({{Name="Zombies killed"},{Name="Upgrades picked"}})
local Log=_q:Activity()
Farm.Tab=_N:Tab({Name="Auto Farm",Icon="swords",Description="Play missions on their own: join, fight, survive, evac"})
Farm.Label=Farm.Tab:Label("Idle")
Farm.Info=Farm.Tab:Label("Missions 0")
do
local f1,f2=Farm.Tab:Columns(2)
local F=f1:Section("Auto Farm")
F:Toggle({
Name="Auto Farm",
Description="Complete missions on foot. Run on the ground and jump to cross obstacles.",
Flag="AutoFarm",
Callback=function(on)State.AutoFarm=on end,
})
F:Dropdown({
Name="Mission",
Description="Wave defense, demolition (plants the charges), daily boss or the Gauntlet",
Options=Farm.MissionList(),
Default="IRONGATE",
Flag="FarmMission",
Callback=function(v)State.FarmMission=v or "IRONGATE" end,
})
F:Dropdown({
Name="Difficulty",
Description="Falls back to the highest one you have unlocked",
Options={"Normal","Hard","Nightmare","Extinction"},
Default="Normal",
Flag="FarmLevel",
Callback=function(v)State.FarmLevel=v or "Normal" end,
})
F:Slider({
Name="Fight distance",
Description="Stay about this far from the closest zombie (bosses: a bit more). Keep it under your gun's range (shotguns ~160, rifles 700+)",
Min=20,Max=300,Increment=5,Default=50,
Suffix=" studs",
Flag="FarmDist",
Callback=function(v)State.FarmDist=v end,
})
F:Toggle({
Name="Detour around crowds",
Description="Walk around crowds when space allows",
Default=true,
Flag="DetourFarm",
Callback=function(on)State.DetourFarm=on end,
})
F:Toggle({
Name="Instant Evac (TP)",
Description="When the helicopter lands, teleport straight into the landing zone and board immediately",
Default=true,
Flag="InstantEvac",
Callback=function(on)State.InstantEvac=on end,
})
F:Dropdown({
Name="After the mission",
Options={"Replay","Back to HQ"},
Default="Replay",
Flag="FarmEnd",
Callback=function(v)State.FarmEnd=v or "Replay" end,
})
local S=f1:Section("Survive")
S:Toggle({
Name="Dodge Attacks",
Description="Step out of boss slams, sweeps, charges, acid, lances and zombie swings to the safest free spot; run to the SAFE circles",
Default=true,
Flag="AutoDodge",
Callback=function(on)
State.AutoDodge=on
if not on then Farm.ResetDodge()end
end,
})
S:Toggle({
Name="Auto Revive (free only)",
Description="Get back up when you are downed and the free revive is available. Never spends Robux",
Default=true,
Flag="AutoRevive",
Callback=function(on)State.AutoRevive=on end,
})
S:Toggle({
Name="Cornered Safe Escape",
Description="Walk toward open ground when cornered",
Default=true,
Flag="CornerEscape",
Callback=function(on)State.CornerEscape=on end,
})
S:Toggle({
Name="Anti Stun",
Description="Immune to zombie knockdowns, frost freeze/slows, and knockback impulses",
Flag="AntiStun",
Callback=function(on)State.AntiStun=on end,
})
S:Toggle({
Name="Instant Revive (teammates)",
Description="Automatically revive downed teammates as soon as you are within prompt range",
Flag="InstantRevive",
Callback=function(on)State.InstantRevive=on end,
})
local H=f2:Section("In the mission")
H:Toggle({
Name="Pick Up Drops",
Description="While Auto Farm runs and no zombie is close, walk over loot crates and open supply drops (ammo, upgrade caches)",
Default=true,
Flag="AutoLoot",
Callback=function(on)State.AutoLoot=on end,
})
H:Toggle({
Name="Auto Fast Forward",
Description="In the Gauntlet, switch FAST FORWARD on so the next wave starts while the last few zombies of the current one are still alive",
Flag="AutoFastForward",
Callback=function(on)State.AutoFastForward=on end,
})
H:Toggle({
Name="Auto Pick Upgrade",
Description="Take the highest rarity card when an upgrade cache opens (always on while Auto Farm runs)",
Default=true,
Flag="AutoPick",
Callback=function(on)State.AutoPick=on end,
})
H:Toggle({
Name="Auto Continue (Trials)",
Description="Press Continue during Trials breaks",
Flag="AutoContinue",
Callback=function(on)State.AutoContinue=on end,
})
H:Toggle({
Name="Auto Replay",
Description="Press Replay on the results screen (without Auto Farm)",
Flag="AutoReplay",
Callback=function(on)State.AutoReplay=on end,
})
H:Slider({
Name="Results delay",
Description="Wait this long on the results screen before Replay / Back to HQ",
Min=0,Max=15,Increment=1,Default=3,
Suffix="s",
Flag="ReplayDelay",
Callback=function(v)State.ReplayDelay=v end,
})
local J=f2:Section("Squad")
J:Toggle({
Name="Auto Join Player",
Description="In the HQ, walk into the squad gate the chosen player opens and accept their party invites. With Auto Farm on, waits for them instead of going solo",
Flag="AutoJoinPlayer",
Callback=function(on)State.AutoJoinPlayer=on end,
})
Farm.WhoList=function()
local _ee={}
for _,plr in _x:GetPlayers()do
if plr~=LocalPlayer then table.insert(_ee,plr.Name)end
end
table.sort(_ee)
return _ee
end
Farm.WhoDrop=J:Dropdown({
Name="Player",
Description="Someone in this server",
Options=Farm.WhoList(),
Flag="JoinWho",
Callback=function(v)State.JoinWho=v or""end,
})
J:Button({
Name="Refresh player list",
ButtonText="Refresh",
Callback=function()pcall(Farm.WhoDrop.Refresh,Farm.WhoDrop,Farm.WhoList(),true)end,
})
J:Toggle({
Name="Accept Any Invite",
Description="Accept party invites from anyone",
Flag="AutoAccept",
Callback=function(on)State.AutoAccept=on end,
})
end
local _b=_N:Tab({Name="Combat",Icon="crosshair",Description="Aim, shoot and use abilities"})
local _E=_b:Label("Idle")
do
local c1,c2=_b:Columns(2)
local Aim=c1:Section("Aim")
Aim:Toggle({
Name="Silent Aim",
Description="Smoothly guides shots toward zombies inside a narrow angle around your crosshair (no snapping behind you)",
Default=true,
Flag="SilentAim",
Callback=function(on)State.SilentAim=on end,
})
Aim:Toggle({
Name="Auto Shoot",
Description="Naturally pulls the trigger once aimed on target with human reaction and release timing",
Flag="AutoShoot",
Callback=function(on)State.AutoShoot=on end,
})
Aim:Toggle({
Name="Aim Down Sights",
Description="Hold aim while shooting when safe",
Default=false,
Flag="AutoADS",
Callback=function(on)State.AutoADS=on end,
})
Aim:Dropdown({
Name="Aim at",
Description="Mixed blends headshots and body shots naturally",
Options={"Mixed","Head","Body"},
Default="Mixed",
Flag="AimPart",
Callback=function(v)State.AimPart=v or "Mixed" end,
})
Aim:Slider({
Name="Headshot chance",
Description="How often Mixed aim picks the head over the body",
Min=0,Max=90,Increment=5,Default=65,
Suffix="%",
Flag="HeadshotChance",
Callback=function(v)State.HeadshotChance=v end,
})
Aim:Slider({
Name="Aim smoothness",
Description="Higher is faster tracking; lower feels heavier and more human",
Min=10,Max=100,Increment=5,Default=55,
Suffix="%",
Flag="AimSmooth",
Callback=function(v)State.AimSmooth=v end,
})
Aim:Slider({
Name="Hit chance",
Description="Occasional slight misses so aim does not look 100% robotic",
Min=50,Max=100,Increment=2,Default=88,
Suffix="%",
Flag="HitChance",
Callback=function(v)State.HitChance=v end,
})
Aim:Slider({
Name="Reaction delay",
Description="Pause before firing when switching to a new zombie",
Min=40,Max=250,Increment=10,Default=110,
Suffix=" ms",
Flag="ReactionMs",
Callback=function(v)State.ReactionMs=v end,
})
Aim:Toggle({
Name="Wall Check",
Description="Skip zombies hidden behind walls",
Default=true,
Flag="WallCheck",
Callback=function(on)State.WallCheck=on end,
})
Aim:Slider({
Name="Max distance",
Min=20,Max=300,Increment=5,Default=300,
Suffix=" studs",
Flag="MaxDist",
Callback=function(v)State.MaxDist=v end,
})
local _o=c1:Section("Gun and blade")
_o:Toggle({
Name="Auto Reload",
Description="Reload naturally after emptying the mag or when idle below 45% ammo",
Default=true,
Flag="AutoReload",
Callback=function(on)State.AutoReload=on end,
})
_o:Toggle({
Name="Instant Reload (Risk)",
Description="Risk: modifies ReloadMul for near-instant reloads. Keep off for semi-legit play.",
Default=false,
Flag="InstaReload",
Callback=function(on)State.InstaReload=on end,
})
_o:Toggle({
Name="Rapid Fire (Risk)",
Description="Risk: boosts weapon RPM and auto-fires to dump a full magazine in the target time. Server may cap or flag extreme rates.",
Default=false,
Flag="RapidFire",
Callback=function(on)State.RapidFire=on end,
})
_o:Slider({
Name="Mag dump time",
Description="Target time to empty a full magazine when Rapid Fire is enabled (1.0s = full mag in 1 second)",
Min=0.25,Max=2.5,Increment=0.25,Default=1,
Suffix=" s",
Flag="RapidFireTime",
Callback=function(v)State.RapidFireTime=v end,
})
_o:Slider({
Name="Recoil control",
Description="Reduce camera kick and climb (capped at 80% so guns still feel real)",
Min=0,Max=80,Increment=5,Default=60,
Suffix="%",
Flag="RecoilControl",
Callback=function(v)State.RecoilControl=v end,
})
_o:Slider({
Name="Spread control",
Description="Tighten bullet bloom without removing spread completely",
Min=0,Max=80,Increment=5,Default=60,
Suffix="%",
Flag="SpreadControl",
Callback=function(v)State.SpreadControl=v end,
})
_o:Toggle({
Name="Auto Katana",
Description="Swing the Crimson Edge blade while it is drawn and zombies are close (turn on Auto Ability E to draw it)",
Flag="AutoBlade",
Callback=function(on)State.AutoBlade=on end,
})
local _m=c2:Section("FOV")
_m:Toggle({
Name="Use FOV",
Description="Only aim at zombies inside the circle (Auto Farm ignores it)",
Default=true,
Flag="UseFov",
Callback=function(on)State.UseFov=on end,
})
_m:Toggle({
Name="Show FOV circle",
Description="Draw the circle in the middle of the screen",
Default=false,
Flag="ShowFov",
Callback=function(on)State.ShowFov=on end,
})
_m:Slider({
Name="FOV size",
Min=30,Max=600,Increment=10,Default=150,
Suffix=" px",
Flag="FovRadius",
Callback=function(v)State.FovRadius=v end,
})
_m:Dropdown({
Name="Target priority",
Options={"Crosshair","Closest"},
Default="Crosshair",
Flag="Priority",
Callback=function(v)State.Priority=v or "Crosshair" end,
})
local Skills=c2:Section("Abilities")
Skills:Toggle({
Name="Auto Ability Q",
Description="Use your Q ability when it is ready and zombies are close",
Default=true,
Flag="AutoQ",
Callback=function(on)State.AutoQ=on end,
})
Skills:Toggle({
Name="Auto Ability E",
Description="Use your E ultimate as soon as it is charged",
Default=true,
Flag="AutoE",
Callback=function(on)State.AutoE=on end,
})
Skills:Toggle({
Name="Auto Gadget",
Description="Throw your gadget (G) when zombies are close",
Default=true,
Flag="AutoGadget",
Callback=function(on)State.AutoGadget=on end,
})
Skills:Slider({
Name="Ability range",
Min=10,Max=150,Increment=5,Default=60,
Suffix=" studs",
Flag="SkillRange",
Callback=function(v)State.SkillRange=v end,
})
end
do
local _A=_N:Tab({Name="Rewards",Icon="gift",Description="Daily reward, challenges and crates (in the HQ)"})
local r1,r2=_A:Columns(2)
local R=r1:Section("Daily and challenges")
R:Toggle({
Name="Auto Daily Reward",
Description="Claim the daily login reward when it is ready",
Default=true,
Flag="AutoDaily",
Callback=function(on)State.AutoDaily=on end,
})
R:Toggle({
Name="Auto Claim Challenges",
Description="Claim finished daily, weekly and vault challenges",
Default=true,
Flag="AutoQuest",
Callback=function(on)State.AutoQuest=on end,
})
local G=r2:Section("Guild")
G:Toggle({
Name="Auto Claim Guild Quests",
Description="Claim guild quests as soon as they are finished (needs to be in a guild)",
Default=true,
Flag="AutoGuild",
Callback=function(on)State.AutoGuild=on end,
})
G:Toggle({
Name="Auto Accept Guild Invites",
Description="Accept the first guild invite you get while you are not in a guild",
Flag="AutoGuildInvite",
Callback=function(on)State.AutoGuildInvite=on end,
})
R:Toggle({
Name="Auto Claim Event Rewards",
Description="Claim the Christmas reward track nodes and finished event quests",
Default=true,
Flag="AutoEvent",
Callback=function(on)State.AutoEvent=on end,
})
R:Toggle({
Name="Auto Open Daily Gift",
Description="Walk to the tree in the HQ and open the daily present when it is ready",
Default=true,
Flag="AutoGift",
Callback=function(on)State.AutoGift=on end,
})
local K=r2:Section("Crates")
K:Toggle({
Name="Auto Open Crates",
Description="Open every crate you own",
Flag="AutoOpen",
Callback=function(on)State.AutoOpen=on end,
})
K:Toggle({
Name="Auto Buy Crates",
Description="Spend Credits on crates, keeping the amount below",
Flag="AutoBuy",
Callback=function(on)State.AutoBuy=on end,
})
K:Dropdown({
Name="Crate to buy",
Options={"Standard","Military","Prototype","Mutagen"},
Default="Standard",
Flag="BuyCrate",
Callback=function(v)State.BuyCrate=v or "Standard" end,
})
K:Slider({
Name="Keep Credits",
Min=0,Max=100000,Increment=500,Default=5000,
Flag="KeepCredits",
Callback=function(v)State.KeepCredits=v end,
})
end
do
local _p=_N:Tab({Name="Gym",Icon="dumbbell",Description="Train strength and rebirth in the HQ gym"})
Gym.Label=_p:Label("Idle")
Gym.Stats=_p:Label("Strength: -")
local g1,g2=_p:Columns(2)
local Train=g1:Section("Training")
Train:Toggle({
Name="Auto Gym",
Description="Walk to free weights in the HQ and click as fast as the game allows",
Flag="AutoGym",
Callback=function(on)State.AutoGym=on end,
})
local _y=g2:Section("Rebirth")
_y:Toggle({
Name="Auto Rebirth",
Description="Rebirth as soon as your strength level is maxed",
Flag="AutoRebirth",
Callback=function(on)State.AutoRebirth=on end,
})
end
do
local _w=_N:Tab({Name="Player",Icon="user",Description="ESP, movement and your saved settings"})
local p1,p2=_w:Columns(2)
local Esp=p1:Section("ESP")
Esp:Toggle({
Name="Zombie ESP",
Description="Outline the 30 closest zombies through walls",
Flag="ESP",
Callback=function(on)State.ESP=on end,
})
local _t=p1:Section("Movement")
_t:Slider({
Name="Movement speed",
Description="Walk faster, up to the game's sprint speed",
Min=100,Max=160,Increment=5,Default=100,
Suffix="%",
Flag="MoveSpeed",
Callback=function(v)State.MoveSpeed=v end,
})
_t:Toggle({
Name="Auto Sprint",
Description="Move at the game's sprint speed (22) while walking. Same cap the server allows, no speed hack",
Default=true,
Flag="AutoSprint",
Callback=function(on)State.AutoSprint=on end,
})
local Cam=p1:Section("Camera")
Cam:Slider({
Name="Field of view",
Description="How wide you see (the game uses 78)",
Min=60,Max=120,Increment=1,Default=78,
Flag="CamFov",
Callback=function(v)State.CamFov=v end,
})
Cam:Slider({
Name="Mission zoom out",
Description="Pull the third person camera further back in missions (stops at walls)",
Min=0,Max=40,Increment=1,Default=0,
Suffix=" studs",
Flag="CamZoom",
Callback=function(v)State.CamZoom=v end,
})
Cam:Slider({
Name="HQ max zoom",
Description="How far the mouse wheel can zoom out in the HQ (the game stops at 26)",
Min=26,Max=120,Increment=2,Default=26,
Suffix=" studs",
Flag="CamMax",
Callback=function(v)State.CamMax=v end,
})
_t:Toggle({
Name="Anti AFK",
Description="Stay connected while idle",
Default=true,
Flag="AntiAfk",
Callback=function(on)State.AntiAfk=on end,
})
local _v=p2:Section("Performance")
_v:Toggle({
Name="Boost FPS",
Description="Lowest graphics: removes every texture (map, zombies, players, guns), plain materials, no shadows, particles or sky effects (danger telegraphs stay visible). Turn off to restore",
Flag="BoostFps",
Callback=function(on)State.BoostFps=on end,
})
_v:Button({
Name="Delete Textures",
Description="Destroy every texture, decal, clothing and particle (also new ones), keeps colors, lighting and sky so the screen looks normal. Lasts until you rejoin",
ButtonText="Delete",
Callback=function()
task.spawn(function()
local ok,n=pcall(Boost.Strip)
pcall(function()_N:Notify({Title="Delete Textures",Content=ok and string.format("Cleaned %d objects. New ones are cleaned too until you rejoin.",n or 0)or "Failed",Type=ok and "Success" or "Error"})end)
end)
end,
})
_v:Slider({
Name="FPS cap",
Description="Frame limit (240 = unlimited). Needs an executor with setfpscap",
Min=30,Max=240,Increment=10,Default=60,
Flag="FpsCap",
Callback=function(v)State.FpsCap=v end,
})
_v:Toggle({
Name="Disable 3D rendering",
Description="Black screen, menus still work. Saves the most CPU / GPU while farming AFK",
Flag="No3D",
Callback=function(on)State.No3D=on end,
})
local _C=p2:Section("Config")
_C:Toggle({
Name="Auto Save Config",
Description="Save changes locally automatically",
Default=true,
Flag="AutoSave",
Callback=function(on)State.AutoSave=on end,
})
_C:Toggle({
Name="Auto Load Config",
Description="Restore saved settings, including Auto Farm, when the script starts",
Default=true,
Flag="AutoLoad",
Callback=function(on)State.AutoLoad=on end,
})
Config.Label=_C:Label(Config.Version.." \u{b7} Loading")
local function _T(name,_gE,id,_bw)
_C:Button({
Name=name,ButtonText=_gE,Danger=_bw,
Callback=function()Config.Action(id)end,
})
end
_T("Restore & Enable Auto Load","Restore","Resume")
_T("Save Now","Save","Save")
_T("Load Now","Load","Load")
Config.Backup="Backup 1"
_C:Dropdown({
Name="Backup (1 = newest)",
Options={"Backup 1","Backup 2","Backup 3","Staged"},
Default=Config.Backup,
Callback=function(v)Config.Backup=v end,
})
_T("Restore Backup","Restore","Backup")
_T("Reset All","Reset","Reset all",true)
end
pcall(function()
local _L=_L
LocalPlayer.Idled:Connect(function()
if State.AntiAfk and Z.Running then
_L:CaptureController()
_L:ClickButton2(Vector2.new())
end
end)
end)
pcall(function()
local q=queue_on_teleport or(syn and syn.queue_on_teleport)
if q and not _i.__SlimeZDayQueued then
local p=_i.__ZDayStandalonePath or "ZDayStandalone.lua"
local hasFile=type(isfile)=="function" and isfile(p) or false
if hasFile then
q(string.format("loadstring(readfile(%q))()",p))
_i.__SlimeZDayQueued=true
end
end
end)
do
local ok,err=pcall(Config.Start)
if not ok then
Config.Blocked=true
warn("[ZDay] Config startup failed",err)
pcall(Config.Label.Set,Config.Label,Config.Version.." \u{b7} Saving paused \u{b7} "..tostring(err))
end
end
task.spawn(Z.Start)
task.spawn(function()
while Z.Running and not Z.VI do task.wait(0.5)end
Gym.Start()
Farm.Start()
Boost.Start()
Steady.Start()
end)
task.spawn(function()
local last
local _dr=LocalPlayer:GetAttribute("Kills")or 0
local _eT,replays=0,0
while true do
Z.Running=Z.Alive()
pcall(Z.FovTick)
pcall(Z.ReloadTick)
pcall(Z.AntiStunTick)
if not Z.Running then pcall(Farm.Stop)break end
if Z.Status~=last then
last=Z.Status
pcall(_E.Set,_E,Z.Status)
end
local k=LocalPlayer:GetAttribute("Kills")or _dr
if k>_dr then
pcall(Counters[1].Add,Counters[1],k-_dr)
end
_dr=k
if Z.Picks>_eT then
pcall(Counters[2].Add,Counters[2],Z.Picks-_eT)
pcall(Log.Log,Log,"Picked an upgrade")
_eT=Z.Picks
end
if Gym.Status~=Gym.Shown then
Gym.Shown=Gym.Status
pcall(Gym.Label.Set,Gym.Label,Gym.Status)
end
if os.clock()-(Gym.StatAt or 0)>1 then
Gym.StatAt=os.clock()
local st,_dL,at,reb=Gym.Info()
pcall(Gym.Stats.Set,Gym.Stats,string.format("Strength %s  \u{b7}  Level %d / %d  \u{b7}  Rebirths %d",tostring(math.floor(st)),_dL,at,reb))
end
if Gym.Rebirths>(Gym.Logged or 0)then
Gym.Logged=Gym.Rebirths
pcall(Log.Log,Log,"Rebirthed")
end
if os.clock()-(Farm.WhoAt or 0)>10 and Farm.WhoDrop then
Farm.WhoAt=os.clock()
local _ee=Farm.WhoList()
local _dq=table.concat(_ee,",")
if _dq~=Farm.WhoKey then
Farm.WhoKey=_dq
pcall(Farm.WhoDrop.Refresh,Farm.WhoDrop,_ee,true)
end
end
if os.clock()>=(Farm.NextLabel or 0)then
Farm.NextLabel=os.clock()+0.5
local _ef,status=Farm.Nav,Farm.Status
if _ef.Active and _ef.Trip and _ef.Reason and os.clock()-Farm.Dodging>=0.35 then
local _eQ=100*(1-_ef.Trip.remaining/math.max(_ef.Trip.initial,1))
status=string.format("%s \u{b7} %s \u{b7} %.0f%%",status,_ef.Reason,math.clamp(_eQ,0,100))
end
if status~=Farm.Shown then
Farm.Shown=status
pcall(Farm.Label.Set,Farm.Label,"Auto Farm: "..status)
end
end
local info=string.format("Missions %d  \u{b7}  Evacs %d  \u{b7}  Dodges %d  \u{b7}  Escapes %d  \u{b7}  Revives %d  \u{b7}  Drops %d  \u{b7}  Objectives %d  \u{b7}  Rewards %d  \u{b7}  Crates %d / %d",Farm.Joins,Farm.Boards,Farm.Dodges,Farm.Escapes,Farm.AllyRevives,Farm.Looted,Farm.Plants,Farm.Claims,Farm.Opened,Farm.Bought)
if info~=Farm.InfoShown then
Farm.InfoShown=info
pcall(Farm.Info.Set,Farm.Info,info)
end
if Farm.Extra~=Farm.ExtraLogged then
Farm.ExtraLogged=Farm.Extra
if Farm.Extra~="Idle" then pcall(Log.Log,Log,Farm.Extra)end
end
if Z.Replays>replays then
pcall(Log.Log,Log,"Pressed Replay")
replays=Z.Replays
end
task.wait(0.1)
end
end)
_N:SelectTab(Farm.Tab)
_N:Notify({Title="Slime Hub",Content=Config.Blocked and "Config error. Check Player > Config." or Config.Deferred and "Auto Load is off. Use Restore in Player > Config." or Config.Loaded and "Ready. Your saved settings are back." or "Ready. Turn on Auto Farm, or Silent Aim and Auto Shoot in Combat.",Type=Config.Blocked and "Error" or Config.Deferred and "Warning" or "Success"})
