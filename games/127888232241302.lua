-- ========
-- Slopix Hub — Anime Pixel Legends (All-in-One Standalone)
-- Single-file shareable build: NO extra files, NO loadfile, NO HttpGet needed.
-- Includes: v13.0 Max-Evolve Engine + Custom Rayfield Gen2+ v2.0 Cockpit.
-- Re-executing cleanly replaces any previous instance.
-- Toggle menu: RightControl | Resize: drag bottom-right grip (double-click resets)
-- ========
local __genv = getgenv and getgenv() or _G
if type(setthreadidentity) == 'function' then pcall(setthreadidentity, 8) end
-- Cleanly tear down any previous standalone instance before starting fresh
if type(__genv.__aplMaxEvolveUIDestroy) == 'function' then
	pcall(__genv.__aplMaxEvolveUIDestroy)
	__genv.__aplMaxEvolveUIDestroy = nil
end
if type(__genv.__aplMaxEvolveStop) == 'function' and not STATE then
	pcall(__genv.__aplMaxEvolveStop)
	__genv.__aplMaxEvolveStop = nil
end
-- Shared lifecycle STATE (reuses executor live-reload STATE when present)
local __aioSTATE = STATE
if not __aioSTATE then
	local alive = true
	local conns = {}
	local cleanups = {}
	__aioSTATE = {
		alive = function() return alive end,
		connect = function(sig, fn)
			local c = sig:Connect(fn)
			table.insert(conns, c)
			return c
		end,
		onCleanup = function(fn)
			table.insert(cleanups, fn)
		end,
	}
	__genv.__aplMaxEvolveStop = function()
		alive = false
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		for _, fn in ipairs(cleanups) do pcall(fn) end
	end
end
-- --------
-- 1/3: EMBEDDED RAYFIELD GEN2+ UI LIBRARY
-- --------
local __EMBEDDED_RAYFIELD = (function()
-- Rayfield Gen2+ (APL Custom Build — v1.3.0+)
-- Includes: 880x560 desktop layout, live bottom-right drag-resize grip,
-- tab:SetBadge(), active left accent bar, window:SetSubtitle/SetOpacity/SetSize,
-- midnight theme, auto-hidden failed local icons, thread-identity safety.
local __nodes = {}
local __factories = {}
local __cache = {}
local __loading = {}
local __nodeMT = {}
__nodeMT.__index = function(self, key)
    if key == 'FindFirstChild' then
        return function(node, name)
            local ch = rawget(node, '__children')
            return ch and ch[name] or nil
        end
    elseif key == 'GetChildren' then
        return function(node)
            local out = {}
            for _, v in pairs(rawget(node, '__children') or {}) do table.insert(out, v) end
            return out
        end
    end
    local ch = rawget(self, '__children')
    if ch and ch[key] ~= nil then return ch[key] end
    return rawget(self, key)
end
local function __ensureNode(path)
    local existing = __nodes[path]
    if existing then return existing end
    local name = path:match('[^/]+$') or path
    local node = setmetatable({ Name = name, __path = path, __children = {} }, __nodeMT)
    __nodes[path] = node
    local parentPath = path:match('^(.+)/[^/]+$')
    if parentPath then
        local parent = __ensureNode(parentPath)
        node.Parent = parent
        parent.__children[name] = node
    end
    return node
end
local __realRequire = require
local function __require(target)
    if type(target) == 'table' and rawget(target, '__path') then
        local p = rawget(target, '__path')
        if __cache[p] ~= nil then return __cache[p] end
        local fn = __factories[p]
        if not fn then error('[Rayfield+] Missing module: ' .. tostring(p), 2) end
        if __loading[p] then error('[Rayfield+] Cyclic require: ' .. tostring(p), 2) end
        __loading[p] = true
        local res = fn(target, __require)
        __loading[p] = nil
        __cache[p] = (res == nil) and true or res
        return __cache[p]
    end
    return __realRequire(target)
end
__ensureNode("Rayfield")
__factories["Rayfield"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.utility.variables)
local image = require(script.utility.image)
local locale = require(script.utility.locale)
local constants = require(script.utility.constants)
local heartbeat = require(script.utility.heartbeat)
local types = require(script.types)
-- re-export public types so consumers can annotate against Rayfield.Window etc
export type Theme = types.Theme
export type Custom = types.Custom
export type CustomProps = types.CustomProps
export type ChangeConnection = types.ChangeConnection
export type Condition = types.Condition
export type Translator = types.Translator
export type Translations = types.Translations
export type WindowConfiguration = types.WindowConfiguration
export type WindowProps = types.WindowProps
export type TabProps = types.TabProps
export type TagProps = types.TagProps
export type SectionProps = types.SectionProps
export type GroupProps = types.GroupProps
export type ButtonProps = types.ButtonProps
export type ToggleProps = types.ToggleProps
export type SliderProps = types.SliderProps
export type DropdownProps = types.DropdownProps
export type InputProps = types.InputProps
export type KeybindProps = types.KeybindProps
export type ColorPickerProps = types.ColorPickerProps
export type StatProps = types.StatProps
export type ProgressProps = types.ProgressProps
export type ConsoleProps = types.ConsoleProps
export type TextProps = types.TextProps
export type DividerProps = types.DividerProps
export type NotifyProps = types.NotifyProps
export type ToastProps = types.ToastProps
export type PopupBox = types.PopupBox
export type PopupOption = types.PopupOption
export type PopupProps = types.PopupProps
export type Moveable = types.Moveable
export type Lockable = types.Lockable
export type Window = types.Window
export type Tab = types.Tab
export type Group = types.Group
export type Button = types.Button
export type Toggle = types.Toggle
export type Slider = types.Slider
export type Dropdown = types.Dropdown
export type Input = types.Input
export type Keybind = types.Keybind
export type ColorPicker = types.ColorPicker
export type Stat = types.Stat
export type Progress = types.Progress
export type Console = types.Console
export type Section = types.Section
export type TabSection = types.TabSection
export type Text = types.Text
export type Divider = types.Divider
export type Tag = types.Tag
export type Popup = types.Popup
export type Rayfield = types.Rayfield
-- the components are untyped luau, so this is where the window module meets the public contract
type WindowModule = { new: (types.WindowProps) -> types.Window }
local rayfield = {} :: Rayfield
function rayfield:RegisterIcons(provider, icons)
    image.registerIcons(provider, icons)
end
local function ensureCap()
    if type(setthreadidentity) == "function" then
        pcall(setthreadidentity, 8)
    end
end
local function createBanner()
    ensureCap()
    local ui = Instance.new("ScreenGui")
    ui.Name = variables.httpService:GenerateGUID(false)
    ui.ClipToDeviceSafeArea = false
    ui.DisplayOrder = constants.displayOrder.banner
    ui.IgnoreGuiInset = true
    ui.ResetOnSpawn = false
    ui.Enabled = true
    ui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    ui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
    ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ui.Parent = variables.guiContainer
    local banner = Instance.new("ImageLabel")
    banner.Name = "Banner"
    banner.AnchorPoint = Vector2.new(0.5, 0.5)
    banner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    banner.BackgroundTransparency = 1
    banner.BorderColor3 = Color3.fromRGB(0, 0, 0)
    banner.BorderSizePixel = 0
    -- assign, not resolve: in secure mode an icon still downloading fills in once it lands
    image.assign(banner, "Image", constants.icons.banner)
    banner.Position = UDim2.fromScale(0.5, 0.5)
    banner.Size = UDim2.fromOffset(262, 60)
    banner.Parent = ui
    return ui
end
function rayfield:CreateWindow(properties: types.WindowProps): types.Window
    ensureCap()
    local window: types.Window? -- forward declared so the settle callback below can reach it
    -- preload can settle before the window is built; hold the notify until it is
    local queuedNotify: (() -> ())?
    if variables.secureMode then
        -- cache icons locally so secureMode doesnt leak asset ids. non-blocking: whats already on
        -- disk applies now, the rest download in the background and rebind once ready. if any never
        -- cache, tell the dev once - on screen only, secure mode stays off the console
        image.preload(function(failed)
            if failed <= 0 then
                return
            end
            local function notify()
                if not window or window.unloaded then
                    return
                end
                window:Notify({
                    title = locale.resolve("Secure mode"),
                    content = if failed == 1
                        then locale.resolve("An asset couldn't be cached and won't appear.")
                        else locale.resolve("Some assets couldn't be cached and won't appear."),
                })
            end
            if window then
                notify()
            else
                queuedNotify = notify
            end
        end)
    end
    -- after the preload, so secure mode can show the banner from the icon cache
    local banner = createBanner()
    -- the banner is only torn down once the window is up, so a throw in here (bad props) would
    -- otherwise strand it in the gui container for the rest of the session
    local made, result = pcall(function()
        return (require(script.components.window) :: WindowModule).new(properties)
    end)
    if not made then
        banner:Destroy()
        error(result, 0)
    end
    local built = result :: types.Window
    window = built
    -- a Sentivel heartbeat pinged for as long as this window is up, so the monitor reads whether
    -- anyone is running the script right now. the dev hands over a link; the loop is ours. like
    -- every window prop, it takes either casing
    local ping = if typeof(properties) == "table" then properties.heartbeat or (properties :: any).Heartbeat else nil
    if ping ~= nil then
        heartbeat.start(ping, function()
            -- unloading ends it, and so does the gui being torn down from outside, which is what a
            -- script that re-executes without unloading does to the old copy
            local gui = (built :: any).screenGui
            return not built.unloaded and (gui == nil or gui.Parent ~= nil)
        end)
    end
    if queuedNotify then
        task.spawn(queuedNotify)
        queuedNotify = nil
    end
    if variables.secureMode then
        -- secure mode renders the fallback up front (variables.brandFont), then downloads the real
        -- brand faces off the main thread and swaps them in once ready, so startup never blocks
        task.spawn(function()
            local body = variables.fontManager:loadFont(constants.fontAsset, Enum.FontWeight.Medium)
            local title = variables.fontManager:loadFont(constants.fontAsset, Enum.FontWeight.SemiBold)
            -- the download can outlast the window; dont swap into one thats been unloaded
            if
                not built.unloaded
                and body
                and title
                and body ~= variables.fallbackFont
                and title ~= variables.fallbackFont
            then
                built:ChangeTheme({ Font = body, TitleFont = title })
            end
        end)
    end
    task.spawn(function()
        task.wait(0.5)
        banner:Destroy()
        task.wait(0.5)
        -- the window can be unloaded inside this delay; showing it then would fire
        -- saved-config callbacks and build toasts on destroyed instances
        if not built.unloaded then
            built:Show()
        end
    end)
    return built
end
return rayfield
end
__ensureNode("Rayfield/types")
__factories["Rayfield/types"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Public API types. camelCase is the documented surface; PascalCase keys still work.
export type Theme = string | { [string]: any }
-- Optional dev hook: given a source string (the English copy, which doubles as its key) and the
-- active locale id, return the translation, or nil/"" to fall through to the built-in tables.
export type Translator = (source: string, localeId: string) -> string?
-- Translation tables keyed by locale id, each mapping a source string to its translation, e.g.
-- { fr = { ["Close"] = "Fermer" }, ["pt-br"] = { ["Close"] = "Fechar" } }.
export type Translations = { [string]: { [string]: string } }
export type WindowConfiguration = {
    autoSave: boolean?,
    autoLoad: boolean?,
    fileName: string?,
    customFolder: string?,
}
export type WindowProps = {
    tagAlignment: ("left" | "right")?,
    name: string?,
    subtitle: string?,
    theme: Theme?,
    icon: (string | number)?,
    showName: string?,
    showIcon: (string | number)?,
    showIconOnly: boolean?, -- collapse to a round icon badge instead of an icon-and-label pill
    sidebarLayout: boolean?, -- tabs down the left instead of across the top
    profile: string?, -- the line under the player's name in the sidebar; empty leaves the name alone
    configuration: WindowConfiguration?,
    fallbackFont: (Font | Enum.Font)?, -- built-in stand-in shown in secure mode while the brand font downloads
    locale: string?, -- pin the UI language; defaults to the player's Roblox locale
    translations: Translations?, -- language tables keyed by locale id; the easy, table-first path
    translator: Translator?, -- resolve copy yourself; falls back to the built-in tables
    heartbeat: string?, -- a Sentivel ping URL or token, pinged while the window is up
}
export type TabProps = {
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    name: string?,
    icon: (string | number)?,
}
export type TagProps = {
    text: string?,
    title: string?,
    icon: (string | number)?,
    color: Color3?,
    order: number?,
}
export type ChangeConnection = {
    Connected: boolean,
    Disconnect: (self: any) -> (),
}
type Source = Toggle | Slider | Dropdown | Input | Keybind | ColorPicker | Custom
export type Condition = Source | { source: Source, test: (value: any) -> boolean }
export type SectionProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    collapsible: boolean?,
    collapsed: boolean?,
    flag: string?,
    forgetState: boolean?,
    name: string?,
    icon: (string | number)?,
}
export type TextProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    name: string?, -- the title above the body; either half can be left out
    text: string?, -- the body
    icon: (string | number)?,
}
export type DividerProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    text: string?, -- an optional word in the middle of the rule
    spacing: number?, -- room above and below, in pixels
    line: boolean?, -- false draws no rule, leaving only the room
}
export type GroupProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    direction: string?, -- "row" | "column" (default row); "horizontal"/"vertical" also work
}
export type ButtonProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    callback: (() -> ())?,
}
export type ToggleProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    value: boolean?,
    forgetState: boolean?,
    callback: ((value: boolean) -> ())?,
}
export type SliderProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    range: { number }?, -- { min, max }
    increment: number?,
    value: number?,
    suffix: string?,
    minimal: boolean?, -- track only, no name/value (for dense rows)
    forgetState: boolean?,
    -- dragging is true from the moment the handle is grabbed until it's let go
    callback: ((value: number, dragging: boolean) -> ())?,
}
export type DropdownProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    options: { string }?,
    value: (string | { string })?,
    multiSelect: boolean?,
    placeholder: string?,
    forgetState: boolean?,
    callback: ((value: any) -> ())?,
}
export type InputProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    value: string?,
    placeholder: string?,
    numeric: boolean?,
    min: number?,
    max: number?,
    maxLength: number?,
    pattern: string?,
    validate: ((text: string) -> (boolean, string?))?,
    clearOnFocus: boolean?,
    forgetState: boolean?,
    callback: ((value: string) -> ())?,
}
export type KeybindProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    value: (EnumItem | string)?, -- an Enum.KeyCode / mouse button, or a KeyCode name
    forgetState: boolean?,
    isMenuToggle: boolean?, -- internal: the settings menu-toggle keybind, clash check runs in reverse
    hold: boolean?, -- fire callback(true) once held, callback(false) on release
    holdThreshold: number?, -- seconds to hold before it counts (default 0.2)
    callback: ((value: EnumItem | boolean) -> ())?, -- bound key on press, or true/false in hold mode
    onChanged: ((key: EnumItem) -> ())?, -- fires when the binding is changed
}
export type ColorPickerProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    flag: string?,
    color: Color3?, -- initial colour (accepts a hex string too)
    alpha: number?, -- initial alpha 0..1 (default 1)
    forgetState: boolean?,
    callback: ((value: Color3, alpha: number) -> ())?,
}
export type StatProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    prefix: string?,
    suffix: string?,
    value: number?,
    display: string?, -- "value" | "change"
    compact: boolean?,
    changeMode: string?, -- "percentage" | "absolute"
    changeBaseline: string?, -- "previous" | "initial"
    numberEasing: boolean?,
}
export type ProgressProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    name: string?,
    description: string?,
    icon: (string | number)?,
    range: { number }?, -- { min, max }, defaulting to { 0, 1 } (or { 0, steps })
    value: number?,
    steps: number?, -- draw the track as this many segments instead of one continuous fill
    text: string?, -- a fixed readout beside the title
    format: ((value: number, min: number, max: number) -> string)?, -- build the readout yourself
    showValue: boolean?, -- false hides the readout entirely (default true)
    indeterminate: boolean?, -- a sweep instead of a value, for work of unknown length
}
export type ConsoleProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    name: string?,
    description: string?,
    text: string?, -- the body
    height: number?, -- how tall the block stands, in pixels (default 120)
    follow: boolean?, -- jump to the newest line on Append, the way a console does
    maxLines: number?, -- how many lines to keep; past this the oldest roll off (default 200)
}
export type NotifyProps = {
    title: string?,
    content: string?,
    icon: (string | number)?,
    duration: number?,
}
export type ToastProps = {
    title: string?,
    subtitle: string?, -- optional second line
    subtitleAbove: boolean?, -- render the subtitle above the title (label-over-value)
    icon: (string | number)?, -- optional; asset id or ready image string (rbxthumb works)
    avatar: number?, -- optional user id; shows that user's headshot as a larger avatar
    minWidth: number?, -- floor the pill width; slack becomes right-hand room (content is left-aligned)
    duration: number?,
    position: "Top" | "Bottom"?,
}
export type PopupBox = {
    title: string?,
    description: string?,
    icon: (string | number)?,
}
export type PopupOption = {
    text: string?,
    style: string?, -- "neutral" (default) | "primary" | "danger"
    callback: (() -> ())?,
}
export type PopupProps = {
    title: string?,
    subtitle: string?,
    icon: (string | number)?,
    content: string?, -- a body paragraph
    boxes: { PopupBox }?, -- a list of cards (the changelog layout)
    options: { PopupOption }?, -- footer buttons; defaults to a single dismiss button
    dismissable: boolean?, -- click the dim or press Escape to close (default true)
}
-- Handles ------------------------------------------------------------------
-- Every element can be reordered within its tab.
type Caption = {
    SetName: (self: any, name: string) -> (),
    SetIcon: (self: any, icon: (string | number)?) -> (),
}
type Described = {
    SetDescription: (self: any, description: string?) -> (),
}
type Observable<T> = {
    Reset: (self: any, skipCallback: boolean?) -> (),
    OnChanged: (self: any, callback: (T) -> ()) -> ChangeConnection,
}
export type Moveable = {
    Destroy: (self: any) -> (),
    SetVisible: (self: any, visible: boolean) -> (),
    MoveTo: (self: any, index: number) -> (),
    MoveToTop: (self: any) -> (),
    MoveToBottom: (self: any) -> (),
    MoveUp: (self: any) -> (),
    MoveDown: (self: any) -> (),
}
-- Every element you can operate takes a lock: it dims, stops taking input, and its callback
-- wont fire. Display-only elements dont have one.
export type Lockable = {
    SetEnabled: (self: any, enabled: boolean) -> (),
    Lock: (self: any, reason: string?) -> (),
    Unlock: (self: any) -> (),
    IsLocked: (self: any) -> boolean,
}
export type Button = Moveable & Caption & Described & Lockable & {}
export type Toggle = Moveable & Caption & Described & Observable<boolean> & Lockable & {
    value: boolean,
    Set: (self: Toggle, value: boolean, skipCallback: boolean?) -> (),
}
export type Slider = Moveable & Caption & Described & Observable<number> & Lockable & {
    value: number,
    Set: (self: Slider, value: number, skipCallback: boolean?) -> (),
}
export type Dropdown = Moveable & Caption & Described & Observable<any> & Lockable & {
    value: { string }, -- always stored pruned to the current options, even single-select
    Set: (self: Dropdown, value: string | { string }, skipCallback: boolean?) -> (),
    Refresh: (self: Dropdown, options: { string }) -> (),
    Add: (self: Dropdown, option: string) -> (),
    Remove: (self: Dropdown, option: string) -> (),
}
export type Input = Moveable & Caption & Described & Observable<string> & Lockable & {
    value: string,
    Set: (self: Input, value: string | number, skipCallback: boolean?) -> (boolean, string?),
}
export type Keybind = Moveable & Caption & Described & Observable<EnumItem> & Lockable & {
    value: EnumItem,
    Set: (self: Keybind, value: EnumItem | string, skipChanged: boolean?) -> (),
}
export type ColorPicker = Moveable & Caption & Described & Lockable & {
    Reset: (self: any, skipCallback: boolean?) -> (),
    OnChanged: (self: any, callback: (Color3, number) -> ()) -> ChangeConnection,
    value: Color3,
    alpha: number,
    Set: (self: ColorPicker, value: Color3 | string, skipCallback: boolean?) -> (),
    SetAlpha: (self: ColorPicker, alpha: number, skipCallback: boolean?) -> (),
}
export type Stat = Moveable & Caption & Described & {
    value: number,
    Set: (self: Stat, value: number) -> (),
    ResetBaseline: (self: Stat, value: number?) -> (),
}
export type Progress = Moveable & Caption & Described & {
    value: number,
    Set: (self: Progress, value: number) -> (),
    Get: (self: Progress) -> number,
    GetPercentage: (self: Progress) -> number, -- where the value sits in its range, 0 to 1
    SetRange: (self: Progress, min: number, max: number) -> (),
    SetText: (self: Progress, text: string?) -> (), -- nothing goes back to the formatter
    SetIndeterminate: (self: Progress, state: boolean) -> (),
    Remove: (self: Progress) -> (),
}
export type Console = Moveable & Described & {
    Set: (self: Console, text: string) -> (),
    Append: (self: Console, line: string) -> (), -- multi-line splits, so the cap still counts
    Clear: (self: Console) -> (),
    Get: (self: Console) -> string,
    Copy: (self: Console) -> boolean, -- false where the executor has no setclipboard
    SetHeight: (self: Console, height: number) -> (),
    Remove: (self: Console) -> (),
}
export type Section = Moveable & Caption & {
    SetCollapsed: (self: Section, collapsed: boolean) -> (),
    IsCollapsed: (self: Section) -> boolean,
    Toggle: (self: Section) -> (),
    Expand: (self: Section) -> (),
    Collapse: (self: Section) -> (),
}
-- A heading in the sidebar rail rather than in a tab's element list. Not Moveable: the rail
-- orders itself by the order tabs and sections are created, the way tabs themselves do.
export type TabSection = {
    Remove: (self: TabSection) -> (),
}
export type Text = Moveable & Caption & {
    name: string, -- the title
    text: string, -- the body
    Set: (self: Text, text: string) -> (),
    SetTitle: (self: Text, title: string) -> (),
}
export type Divider = Moveable & {
    text: string, -- "" when the rule carries no word
    Set: (self: Divider, text: string?) -> (),
}
-- Tags sit in the window's title bar and order themselves, so they aren't Moveable.
export type Tag = {
    Set: (self: Tag, props: TagProps) -> (),
    SetColor: (self: Tag, color: Color3) -> (),
    SetText: (self: Tag, text: string?) -> (),
    SetIcon: (self: Tag, icon: (string | number)?) -> (),
    Remove: (self: Tag) -> (),
}
export type Popup = {
    Close: (self: Popup) -> (),
}
-- A group lays elements along one axis and nests, so a row of columns builds a grid.
-- A row accepts the compact elements (button/toggle/stat) + slider; a column also takes
-- dropdown, section, text and divider. Input, keybind and colorpicker stay tab-level for now.
export type Group = Moveable & {
    CreateButton: (self: Group, props: ButtonProps) -> Button,
    CreateToggle: (self: Group, props: ToggleProps) -> Toggle,
    CreateSwitch: (self: Group, props: ToggleProps) -> Toggle,
    CreateStat: (self: Group, props: StatProps) -> Stat,
    CreateSlider: (self: Group, props: SliderProps) -> Slider,
    -- nil on a row: only columns take these
    CreateDropdown: (self: Group, props: DropdownProps) -> Dropdown?,
    CreateSection: (self: Group, props: SectionProps) -> Section?,
    CreateText: (self: Group, props: TextProps) -> Text?,
    CreateDivider: (self: Group, props: DividerProps?) -> Divider?,
    CreateGroup: (self: Group, props: GroupProps?) -> Group,
}
type CustomValue = string | boolean | number
export type Custom = Moveable & Lockable & Observable<CustomValue> & {
    value: CustomValue,
    Set: (self: Custom, value: CustomValue, skipCallback: boolean?) -> (),
    Connect: (self: Custom, signal: RBXScriptSignal, callback: (...any) -> ()) -> RBXScriptConnection,
}
export type CustomProps = {
    visibleWhen: Condition?,
    aliases: { string }?,
    locked: (boolean | string)?,
    Locked: (boolean | string)?,
    enabledWhen: Condition?,
    name: string?,
    height: number?,
    flag: string?,
    forgetState: boolean?,
    value: CustomValue,
    render: (frame: Frame, control: Custom, theme: Theme) -> (() -> ())?,
    update: ((frame: Frame, value: CustomValue, theme: Theme) -> ())?,
    callback: ((value: CustomValue) -> ())?,
}
export type Tab = Lockable & {
    CreateCustom: (self: Tab, props: CustomProps) -> Custom,
    Select: (self: Tab, noAnimation: boolean?) -> (),
    Deselect: (self: Tab, noAnimation: boolean?) -> (),
    Remove: (self: Tab) -> (),
    CreateButton: (self: Tab, props: ButtonProps) -> Button,
    CreateToggle: (self: Tab, props: ToggleProps) -> Toggle,
    CreateSwitch: (self: Tab, props: ToggleProps) -> Toggle,
    CreateSlider: (self: Tab, props: SliderProps) -> Slider,
    CreateDropdown: (self: Tab, props: DropdownProps) -> Dropdown,
    CreateInput: (self: Tab, props: InputProps) -> Input,
    CreateKeybind: (self: Tab, props: KeybindProps) -> Keybind,
    CreateColorPicker: (self: Tab, props: ColorPickerProps) -> ColorPicker,
    CreateStat: (self: Tab, props: StatProps) -> Stat,
    CreateProgress: (self: Tab, props: ProgressProps) -> Progress,
    CreateConsole: (self: Tab, props: ConsoleProps) -> Console,
    CreateSection: (self: Tab, props: SectionProps) -> Section,
    CreateText: (self: Tab, props: TextProps) -> Text,
    CreateDivider: (self: Tab, props: DividerProps?) -> Divider,
    CreateGroup: (self: Tab, props: GroupProps?) -> Group,
}
export type Window = {
    unloaded: boolean, -- true once Unload has run; the handle is spent
    -- always-live view of every saved control, keyed by flag; reads give the current value,
    -- writes route through the control's Set
    Flags: { [string]: any },
    CreateTab: (self: Window, props: TabProps) -> Tab,
    -- sidebar layout only; does nothing under the top strip
    CreateSection: (self: Window, props: SectionProps) -> TabSection,
    CreateTag: (self: Window, props: TagProps) -> Tag,
    Notify: (self: Window, props: NotifyProps) -> (),
    Toast: (self: Window, props: ToastProps) -> (),
    Popup: (self: Window, props: PopupProps) -> Popup?, -- nil once the window is unloaded
    Show: (self: Window) -> (),
    Hide: (self: Window) -> (),
    ToggleHide: (self: Window) -> (),
    ToggleMinimise: (self: Window) -> (),
    Navigate: (self: Window, tab: string | Tab) -> (),
    ChangeTheme: (self: Window, theme: Theme) -> (),
    SetLocale: (self: Window, localeId: string) -> (),
    SetTranslator: (self: Window, translator: Translator?) -> (),
    RegisterTranslations: (self: Window, translations: Translations) -> (),
    Save: (self: Window, name: string?) -> boolean,
    Load: (self: Window, name: string?) -> boolean,
    ResetDefaults: (self: Window) -> (boolean, string?),
    ListConfigs: (self: Window) -> { string },
    DeleteConfig: (self: Window, name: string) -> boolean,
    GetPath: (self: Window) -> (string, string),
    Get: (self: Window, flag: string) -> any,
    Set: (self: Window, flag: string, value: any) -> boolean,
    Unload: (self: Window) -> (),
}
export type Rayfield = {
    RegisterIcons: (self: Rayfield, provider: string, icons: { [string]: string }) -> (),
    CreateWindow: (self: Rayfield, props: WindowProps) -> Window,
}
return {}
end
__ensureNode("Rayfield/components/action")
__factories["Rayfield/components/action"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Action = {}
Action.__index = Action
Action.__type = "Action"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local log = require(utility.log)
local hapticEngine = require(utility.HapticEngine)
function Action.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        name = properties.name or properties.Name or "Action",
        icon = assert(properties.icon or properties.Icon, "Missing argument (Icon expected)"),
        callback = assert(properties.callback or properties.Callback, "Missing argument (Function expected)"),
        linkedTab = properties.linkedTab or properties.LinkedTab,
    }, Action)
    self.action = self.window:Create("Frame", {
        Name = self.name,
        BorderSizePixel = 0,
        LayoutOrder = -(properties.order or 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundTransparency = 1,
        Parent = self.window.actionContainer,
    })
    self.iconLabel = self.window:Create("ImageLabel", {
        -- Configurables
        Image = self.icon,
        Size = UDim2.fromOffset(20, 20),
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        -- Animation
        ImageTransparency = 1, -- In = 0.6
        Parent = self.action,
    }, { ImageColor3 = "ActionColor" })
    self.interact = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        TextTransparency = 1,
        Parent = self.action,
    })
    -- drop the icon back to its resting brightness, unless this action opens a tab that's
    -- currently selected (the settings cog stays lit while its page is open), or it reports
    -- itself lit some other way (the search action while the field is open)
    local function settleIcon()
        if not self.window:_settled() then
            return -- mid reveal/hide: those repaint the icons themselves, dont fight them
        end
        if self.linkedTab and self.window.selectedTab == self.linkedTab then
            return
        end
        if self.isLit and self:isLit() then
            return
        end
        variables.tweenService
            :Create(
                self.iconLabel,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { ImageTransparency = 0.6 }
            )
            :Play()
    end
    self.window:Connect(self.interact.MouseButton1Click, function()
        hapticEngine.click()
        task.spawn(function()
            local success, result = pcall(self.callback)
            if not success then
                log.warn(
                    `Rayfield encountered an error, with the callback for a {self.__type} component named '{self.name}':`
                )
                log.print(result)
            end
            -- undo the hover brighten now (the callback has run, so selectedTab is up to date),
            -- otherwise the icon stays lit until the mouse happens to move off it
            settleIcon()
        end)
    end)
    self.window:Connect(self.interact.MouseEnter, function()
        if not self.window:_interactive() then
            return -- window still revealing/hiding: dont light up mid-animation
        end
        variables.tweenService
            :Create(
                self.iconLabel,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { ImageTransparency = 0.2 }
            )
            :Play()
    end)
    self.window:Connect(self.interact.MouseLeave, settleIcon)
    return self
end
return Action
end
__ensureNode("Rayfield/components/button")
__factories["Rayfield/components/button"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Button = {}
Button.__index = Button
Button.__type = "Button"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
function Button.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Button",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        compact = tab.compact or false, -- true when the host is a Row
        callback = properties.callback or properties.Callback or function() end,
    }, Button)
    if self.compact then
        self:_buildCompact()
    else
        self:_buildFull()
    end
    -- Descriptions don't belong on a compact row element.
    if self.description and not self.compact then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    return self
end
-- callback + red error-flash, shared by both layouts
function Button:_runCallback()
    self.window:_siaUsed(self, "press")
    self.window:_runGuarded(self, self.callback)
end
-- full-width: title/icon left, width-bounce on press
function Button:_buildFull()
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 43),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self.hoverOverlay = self.window:CreateHoverOverlay(self.main)
    self.container = self.window:Create("Frame", {
        BorderSizePixel = 0,
        Parent = self.main,
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
    })
    self.containerLayout = self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animations
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(250, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.interact = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        TextTransparency = 1,
        Parent = self.main,
    })
    self.window:_wireElementHover(self)
    -- press: ghost the stroke + squeeze the width around the callback
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        hapticEngine.click()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = 1 }
            )
            :Play()
        variables.tweenService
            :Create(
                self.main,
                TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { Size = UDim2.new(1, -26, 0, 43) }
            )
            :Play()
        self:_runCallback()
        task.wait(0.11)
        variables.tweenService
            :Create(
                self.main,
                TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { Size = UDim2.new(1, -20, 0, 43) }
            )
            :Play()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = self.window.theme.ElementStrokeTransparency }
            )
            :Play()
    end)
end
-- compact (row): content-sized, centred icon+title, no width-bounce
function Button:_buildCompact()
    local window = self.window
    self.main, self.stroke, self.interact = window:_buildCompactRow(self.tab, self.name)
    self.hoverOverlay = self.interact
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16),
        Parent = self.interact,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = self.interact,
    })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            ImageTransparency = 1, -- In = 0
            Parent = self.interact,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 1,
        TextTransparency = 1, -- In = 0
        Parent = self.interact,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- grows to its text, shrinks + ellipsizes when the row's tight
    window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.title,
    })
    self.window:_wireElementHover(self)
    -- press: ghost the stroke around the callback
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        hapticEngine.click()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = 1 }
            )
            :Play()
        self:_runCallback()
        task.wait(0.11)
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = self.window.theme.ElementStrokeTransparency }
            )
            :Play()
    end)
end
function Button:_setShown(shown, animate)
    if shown then
        self.window:_revealCommon(self, animate)
    else
        self.window:_hideCommon(self, animate)
    end
end
-- Room the compact button needs before its label would clip: side padding + icon
-- (and its gap) if shown + the title text. A horizontal group uses this to wrap.
function Button:_minWidth()
    local w = 32 -- interact padding, 16 each side
    if self.icon then
        w += 22 -- 16 icon + 6 gap to title
    end
    -- measure what actually renders: the title shows the translated string
    w += functions.textWidth(self.window.theme.Font, 16, locale.resolve(self.name))
    return w
end
moveable(Button)
lockable(Button)
return Button
end
__ensureNode("Rayfield/components/chrome")
__factories["Rayfield/components/chrome"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Window furniture: the collapsed "Show" face main wears while hidden (window.collapsed*
-- fields), plus the first-open new-user check. The welcome greeting itself is just a toast now.
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local filesystem = require(utility.filesystem)
local constants = require(utility.constants)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
local chrome = {}
-- How far the cursor may travel before a press on the collapsed pill counts as a drag rather
-- than a click. Small enough that a deliberate tap always opens, big enough to survive a
-- shaky finger on a phone.
local dragThreshold = 5
-- The face main wears once collapsed: an icon + "name"/"Tap to show", drawn straight onto
-- the window frame itself. main already carries the pill's background (its own WindowColor
-- gradient reads the same as the old standalone pill), so shrinking main IS becoming the
-- pill - nothing to hand off to, nothing to swap.
function chrome.buildCollapsedFace(window)
    local iconOnly = window.showIconOnly
    window.collapsedIcon = window:Create("ImageLabel", {
        Name = "CollapsedIcon",
        AnchorPoint = if iconOnly then Vector2.new(0.5, 0.5) else Vector2.new(0, 0.5),
        Position = if iconOnly then UDim2.fromScale(0.5, 0.5) else UDim2.new(0, 16, 0.5, 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundTransparency = 1,
        -- raw value: Create routes Image through image.resolve (concat would double the prefix)
        Image = window.showIcon,
        ZIndex = constants.zIndex.restoreContent,
        ImageTransparency = 1, -- shown = 0, set by chrome.setCollapsedShown
        Parent = window.main,
    }, { ImageColor3 = "TitlingColor" })
    window:Create("UICorner", {
        Parent = window.collapsedIcon,
    }, { CornerRadius = "PillCornerRadius" })
    local textContainer = window:Create("Frame", {
        Name = "CollapsedText",
        Visible = not iconOnly,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 50, 0.5, 0),
        Size = UDim2.new(1, -60, 0, 32),
        BackgroundTransparency = 1,
        ZIndex = constants.zIndex.restoreContent,
        Parent = window.main,
    })
    window:Create("UIListLayout", {
        Padding = UDim.new(0, 1),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = textContainer,
    })
    window.collapsedTitle = window:Create("TextLabel", {
        Name = "Title",
        Text = window.showName,
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        FontFace = variables.brandFont(Enum.FontWeight.Medium),
        RichText = true,
        TextSize = 16,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = constants.zIndex.restoreContent,
        TextTransparency = 1, -- shown = 0, set by chrome.setCollapsedShown
        Parent = textContainer,
    }, { TextColor3 = "TitlingColor" })
    window.collapsedSubtitle = window:Create("TextLabel", {
        Name = "Subtitle",
        Text = locale.t("Tap to show"),
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        FontFace = variables.brandFont(Enum.FontWeight.Medium),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 2,
        ZIndex = constants.zIndex.restoreContent,
        TextTransparency = 1, -- shown = 0.5, set by chrome.setCollapsedShown
        Parent = textContainer,
    }, { TextColor3 = "TitlingColor" })
    -- covers the whole window but only takes clicks while collapsed - Window:Hide/Show flip
    -- Visible as the morph starts/settles so it can never eat a click mid-animation or while
    -- the window is fully open. Active alone doesn't stop a GuiButton from still receiving
    -- clicks here, so Visible is what actually keeps it out of hit-testing.
    window.collapsedInteract = window:Create("TextButton", {
        Name = "CollapsedInteract",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextTransparency = 1,
        Visible = false,
        ZIndex = constants.zIndex.restoreInteract,
        Parent = window.main,
    })
    chrome.bindCollapsedDrag(window)
end
-- Drag the collapsed pill around. A press only counts as a click if the cursor barely moved -
-- past dragThreshold it was a drag, and the window stays shut.
function chrome.bindCollapsedDrag(window)
    local uis = variables.userInputService
    local dragging, moved = false, false
    local grabOffset, grabMouse = Vector2.zero, Vector2.zero
    -- main.Position sits in a space shifted from AbsolutePosition by the gui inset, even though
    -- the ScreenGui ignores it - add it back or the pill jumps on the first move
    local function insetOffset()
        if window.screenGui and window.screenGui.IgnoreGuiInset then
            return variables.guiService:GetGuiInset()
        end
        return Vector2.zero
    end
    window:Connect(window.collapsedInteract.InputBegan, function(input, processed)
        if processed or not window.hidden or window.animating then
            return
        end
        local inputType = input.UserInputType.Name
        if inputType ~= "MouseButton1" and inputType ~= "Touch" then
            return
        end
        dragging, moved = true, false
        grabMouse = uis:GetMouseLocation()
        grabOffset = window.main.AbsolutePosition + window.main.AbsoluteSize * window.main.AnchorPoint - grabMouse
    end)
    window:Connect(uis.InputEnded, function(input)
        local inputType = input.UserInputType.Name
        if inputType ~= "MouseButton1" and inputType ~= "Touch" then
            return
        end
        if not dragging then
            return
        end
        dragging = false
        if moved then
            window._collapsedPosition = window.main.Position -- stay where it was put
            return
        end
        hapticEngine.click()
        window:ToggleHide()
    end)
    -- a release that never arrives (alt-tab with the button down) would otherwise leave the
    -- pill stuck to the cursor
    window:Connect(uis.WindowFocusReleased, function()
        dragging = false
    end)
    window:Connect(variables.runService.RenderStepped, function()
        if not dragging then
            return
        end
        if not window.hidden or window.animating then
            dragging = false -- the grab went stale under us
            return
        end
        local mouse = uis:GetMouseLocation()
        if not moved and (mouse - grabMouse).Magnitude < dragThreshold then
            return -- still inside the slop: it might yet be a click
        end
        moved = true
        local target = mouse + grabOffset + insetOffset()
        window.main.Position = UDim2.fromOffset(target.X, target.Y)
    end)
end
function chrome.isNewUser()
    local localPlayer = variables.localPlayer
    if not localPlayer then
        return false
    end
    -- No filesystem available - just show the banner every launch.
    if typeof(filesystem.isfile) ~= "function" or typeof(filesystem.writefile) ~= "function" then
        return true
    end
    local path = variables.fileSystemManager:getPath("lastuser.txt")
    local currentId = tostring(localPlayer.UserId)
    local isNew = true
    pcall(function()
        if filesystem.isfile(path) then
            isNew = filesystem.readfile(path) ~= currentId
        end
    end)
    pcall(function()
        filesystem.writefile(path, currentId)
    end)
    return isNew
end
-- Fade the collapsed face (icon + labels) in or out as main morphs into/out of the pill.
-- When tweenInfo is nil the values snap instantly.
function chrome.setCollapsedShown(window, shown, tweenInfo)
    local targets = {
        [window.collapsedIcon] = { ImageTransparency = if shown then 0 else 1 },
    }
    if not window.showIconOnly then
        targets[window.collapsedTitle] = { TextTransparency = if shown then 0 else 1 }
        targets[window.collapsedSubtitle] = { TextTransparency = if shown then 0.5 else 1 }
    end
    for instance, props in targets do
        if tweenInfo then
            variables.tweenService:Create(instance, tweenInfo, props):Play()
        else
            for property, value in props do
                instance[property] = value
            end
        end
    end
end
return chrome
end
__ensureNode("Rayfield/components/colorpicker")
__factories["Rayfield/components/colorpicker"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local ColorPicker = {}
ColorPicker.__index = ColorPicker
ColorPicker.__type = "ColorPicker"
-- Utility
local utility = script.Parent.Parent.utility
local valueEvents = require(utility.valueEvents)
-- Variables
local variables = require(utility.variables)
local pointerDrag = require(utility.pointerDrag)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local constants = require(utility.constants)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
-- Full hue wheel top (red) to bottom (back to red) for the vertical hue bar.
local hueSequence = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
})
-- Layout. The card is one frame that grows from a header row into the full picker; every
-- offset below is measured from the card's own top-left, no inner padding frame.
local headerHeight = 41
local contentY = 52 -- picker controls start just under the header
local mapSize = Vector2.new(150, 120)
local hueX = 184 -- map left (20) + 150 + 14 gap
local hueWidth = 10
-- big gap so the two handles (which overhang their bars by ~6px each, more when held) never touch
local alphaX = 214 -- hue right (194) + 20 gap
local alphaWidth = 10
local rightX = 240 -- alpha right (224) + 16 gap: left edge of the wide preview/field column
local alphaFieldWidth = 62 -- the alpha % input, sits right of the hex field
local fieldGap = 8
-- below this element width the preview + fields cant sit beside the map/bars without getting
-- too narrow, so they reflow to a full-width row under the map (see _applyLayout)
local narrowWidth = 400
-- Per-mode geometry for the bits that move between layouts. map + hue + alpha stay top-left in
-- both. "open" rects are where the preview morphs to and where the hex + alpha fields sit;
-- "height" is the card's open height. The preview morphs between its closed pill and this rect.
local layoutSpec = {
    wide = {
        height = 190,
        previewPos = UDim2.new(1, -20, 0, contentY + 39),
        previewSize = UDim2.new(1, -(rightX + 20), 0, 78),
        hexPos = UDim2.new(0, rightX, 0, contentY + 90),
        hexSize = UDim2.new(1, -(rightX + 20 + alphaFieldWidth + fieldGap), 0, 30),
        alphaFieldPos = UDim2.new(1, -(20 + alphaFieldWidth), 0, contentY + 90),
        alphaFieldSize = UDim2.new(0, alphaFieldWidth, 0, 30),
    },
    narrow = {
        height = 296,
        previewPos = UDim2.new(1, -20, 0, contentY + mapSize.Y + 40),
        previewSize = UDim2.new(1, -40, 0, 56),
        hexPos = UDim2.new(0, 20, 0, contentY + mapSize.Y + 78),
        hexSize = UDim2.new(1, -(40 + alphaFieldWidth + fieldGap), 0, 30),
        alphaFieldPos = UDim2.new(1, -(20 + alphaFieldWidth), 0, contentY + mapSize.Y + 78),
        alphaFieldSize = UDim2.new(0, alphaFieldWidth, 0, 30),
    },
}
-- The preview is a single frame that morphs between the closed header pill and the mode's open
-- rect. AnchorPoint stays (1, 0.5) so only pos/size tween.
local previewClosedPos = UDim2.new(1, -16, 0, headerHeight / 2)
local previewClosedSize = UDim2.fromOffset(40, 22)
local openInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local fadeInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local followInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- short enough to track the mouse tightly, long enough that the cursor glides instead of
-- snapping. this is the "animated" feel a hard snap lost.
local dragInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local heldInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local function clamp01(n)
    return math.clamp(n, 0, 1)
end
local function clampByte(n)
    return math.clamp(math.round(n), 0, 255)
end
-- named colours accepted by the smart field
local namedColors = {
    black = Color3.fromRGB(0, 0, 0),
    white = Color3.fromRGB(255, 255, 255),
    red = Color3.fromRGB(255, 0, 0),
    green = Color3.fromRGB(0, 255, 0),
    blue = Color3.fromRGB(0, 0, 255),
    yellow = Color3.fromRGB(255, 255, 0),
    cyan = Color3.fromRGB(0, 255, 255),
    magenta = Color3.fromRGB(255, 0, 255),
    orange = Color3.fromRGB(255, 165, 0),
    purple = Color3.fromRGB(128, 0, 128),
    pink = Color3.fromRGB(255, 105, 180),
    brown = Color3.fromRGB(139, 69, 19),
    gray = Color3.fromRGB(128, 128, 128),
    grey = Color3.fromRGB(128, 128, 128),
}
-- hsl -> Color3 (h/s/l all 0..1). hsv has a built-in, hsl doesnt.
local function hslToColor(h, s, l)
    if s <= 0 then
        return Color3.new(l, l, l)
    end
    local function hue2(p, q, t)
        t = t % 1
        if t < 1 / 6 then
            return p + (q - p) * 6 * t
        elseif t < 1 / 2 then
            return q
        elseif t < 2 / 3 then
            return p + (q - p) * (2 / 3 - t) * 6
        end
        return p
    end
    local q = if l < 0.5 then l * (1 + s) else l + s - l * s
    local p = 2 * l - q
    return Color3.new(hue2(p, q, h + 1 / 3), hue2(p, q, h), hue2(p, q, h - 1 / 3))
end
-- pull every number (ints or floats) out of a string, in order
local function numbersIn(s)
    local out = {}
    for n in s:gmatch("[%d%.]+") do
        table.insert(out, tonumber(n))
    end
    return out
end
-- Smart, forgiving colour parse. Handles hex (#fff, ffffff, 0xffffff), rgb (rgb(...),
-- "255,0,0", "255 0 0"), hsv/hsb, hsl, plain 0..1 float triplets, and named colours.
-- Returns a Color3 or nil.
local function parseColor(input)
    if typeof(input) ~= "string" then
        return nil
    end
    local s = (input:lower():match("^%s*(.-)%s*$")) or ""
    if s == "" then
        return nil
    end
    if namedColors[s] then
        return namedColors[s]
    end
    local model = s:match("^(%a+)")
    local nums = numbersIn(s)
    if (model == "hsv" or model == "hsb") and #nums >= 3 then
        local h = (nums[1] % 360) / 360
        local sat = if nums[2] > 1 then nums[2] / 100 else nums[2]
        local v = if nums[3] > 1 then nums[3] / 100 else nums[3]
        return Color3.fromHSV(h, clamp01(sat), clamp01(v))
    end
    if model == "hsl" and #nums >= 3 then
        local h = (nums[1] % 360) / 360
        local sat = if nums[2] > 1 then nums[2] / 100 else nums[2]
        local l = if nums[3] > 1 then nums[3] / 100 else nums[3]
        return hslToColor(h, clamp01(sat), clamp01(l))
    end
    if (model == "rgb" or model == "rgba") and #nums >= 3 then
        return Color3.fromRGB(clampByte(nums[1]), clampByte(nums[2]), clampByte(nums[3]))
    end
    -- hex: with or without # / 0x, 3 or 6 digits
    local hex = s:match("^#?(%x%x%x%x%x%x)$") or s:match("^#?(%x%x%x)$") or s:match("^0x(%x%x%x%x%x%x)$")
    if hex then
        local ok, color = pcall(Color3.fromHex, hex)
        if ok then
            return color
        end
    end
    -- bare triplet, no model word: 0..1 floats read as raw channels, otherwise 0..255
    if #nums >= 3 and not model then
        if nums[1] <= 1 and nums[2] <= 1 and nums[3] <= 1 then
            return Color3.new(clamp01(nums[1]), clamp01(nums[2]), clamp01(nums[3]))
        end
        return Color3.fromRGB(clampByte(nums[1]), clampByte(nums[2]), clampByte(nums[3]))
    end
    return nil
end
-- accept a Color3, or anything parseColor understands, or fall back to the given default
local function coerceColor(value, fallback)
    if typeof(value) == "Color3" then
        return value
    end
    if typeof(value) == "string" then
        return parseColor(value) or fallback
    end
    return fallback
end
function ColorPicker.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Color Picker",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState,
        callback = properties.callback or properties.Callback or function() end,
        _isOpen = false,
    }, ColorPicker)
    self.value = coerceColor(
        properties.color or properties.Color or properties.value or properties.Value or properties.default,
        Color3.fromRGB(255, 255, 255)
    )
    -- hue is kept alongside sat/val so dragging into a grey (where hue is undefined) doesnt
    -- lose the colour you were on, same as the classic pickers
    self.hue, self.sat, self.val = self.value:ToHSV()
    -- alpha (0..1). the callback gets it as a second arg; opacity of the preview + alpha slider
    local a = properties.alpha or properties.Alpha
    self.alpha = if type(a) == "number" then clamp01(a) else 1
    self.flag = properties.flag
        or properties.Flag
        or (not self.forgetState and functions.deriveFlagFromName(self.name) or nil)
    self.window:_registerControl(self)
    -- One card that grows from the header row into the full picker. No clip: the controls
    -- below the header just sit fully transparent while collapsed, so nothing shows through.
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, headerHeight),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self.hoverOverlay = self.window:CreateHoverOverlay(self.main)
    self:_buildHeader()
    self:_buildPicker()
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        hapticEngine.click()
        if self._isOpen then
            self:_close()
        else
            self:_open()
        end
    end)
    -- Hover: brighten stroke + title + overlay, but not while open (the picker's the focus then)
    self.window:ConnectFor(self, self.main.MouseEnter, function()
        if self._isOpen or not self.window:_interactive() then
            return
        end
        local theme = self.window.theme
        variables.tweenService
            :Create(self.stroke, fadeInfo, {
                Transparency = theme.ElementStrokeHoverTransparency,
                Color = theme.ElementStrokeHover,
            })
            :Play()
        variables.tweenService:Create(self.title, fadeInfo, { TextColor3 = theme.ElementTextHoverColor }):Play()
        variables.tweenService:Create(self.hoverOverlay, fadeInfo, { BackgroundTransparency = 0.97 }):Play()
    end)
    self.window:ConnectFor(self, self.main.MouseLeave, function()
        local theme = self.window.theme
        variables.tweenService
            :Create(
                self.stroke,
                fadeInfo,
                { Transparency = theme.ElementStrokeTransparency, Color = theme.ElementStroke }
            )
            :Play()
        variables.tweenService:Create(self.title, fadeInfo, { TextColor3 = theme.ContentColor }):Play()
        variables.tweenService:Create(self.hoverOverlay, fadeInfo, { BackgroundTransparency = 1 }):Play()
    end)
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    -- establish the picker's hidden state once, from the single visibility list
    self:_applyPickerVisibility(false, false)
    self:_setControlsVisible(false) -- and keep the collapsed controls out of input entirely
    -- pick wide/narrow from the real width and keep it in sync as that width changes (the
    -- column resolves a frame after we build, and the window can be resized). Ignore the
    -- transient widths swept while the window animates/hides, same as the slider.
    self.window:ConnectFor(self, self.main:GetPropertyChangedSignal("AbsoluteSize"), function()
        -- hasShownOnce: the initial layout pass happens while the window is still hidden,
        -- and blocking it would freeze the width-0 layout mode (same fix as the slider)
        if self.window.animating or (self.window.hidden and self.window.hasShownOnce) then
            return
        end
        self:_applyLayout()
    end)
    self:_applyLayout()
    self:_render("instant")
    return self
end
-- Header row: icon + title on the left, the morphing colour preview on the right.
function ColorPicker:_buildHeader()
    self.container = self.window:Create("Frame", {
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0, headerHeight / 2),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 5,
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(150, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = 5,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- The colour preview. Starts as the header pill; on open it morphs (pos + size) into the
    -- big swatch. No stroke - it reads as pure colour.
    self.preview = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = previewClosedPos,
        Size = previewClosedSize,
        BackgroundColor3 = self.value,
        BorderSizePixel = 0,
        ZIndex = 3,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 8),
        Parent = self.preview,
    })
    -- Soft glow behind the preview, tinted to the colour. Its transparency tracks alpha
    -- (0.6 solid -> 1 fully clear). One shadow follows the preview through the mini<->full morph.
    self.previewShadow = self.window:CreateGlow(self.preview, self.value, 20, 1)
    -- Shown centred on the (open) preview once alpha reaches 0, since the swatch is fully clear
    -- then: an icon + "Invisible" so it doesnt just look empty.
    self.invisibleGroup = self.window:Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.preview,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.invisibleGroup,
    })
    self.invisibleIcon = self.window:Create("ImageLabel", {
        Image = constants.icons.colorpicker,
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        ImageTransparency = 1, -- fades in near alpha 0
        Parent = self.invisibleGroup,
    }, { ImageColor3 = "ContentColor" })
    self.invisibleText = self.window:Create("TextLabel", {
        Text = locale.t("Invisible"),
        Size = UDim2.fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        LayoutOrder = 1,
        ZIndex = 5,
        TextTransparency = 1, -- fades in near alpha 0
        Parent = self.invisibleGroup,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- Covers only the header, so drags on the map/hue below dont toggle the card.
    self.interact = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, headerHeight),
        Position = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
        Text = "",
        TextTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 10,
        Parent = self.main,
    })
end
-- Sat/val field, built from gradients (no image asset): a hue-tinted Frame with a white
-- left->right saturation gradient and a black top->bottom value gradient layered on top. Each
-- layer rounds its own corners so nothing needs clipping (which would clip the cursor).
function ColorPicker:_buildMap()
    self.map = self.window:Create("Frame", {
        Position = UDim2.fromOffset(20, contentY),
        Size = UDim2.fromOffset(mapSize.X, mapSize.Y),
        BackgroundColor3 = Color3.fromHSV(self.hue, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.main,
    })
    self.window:Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = self.map })
    self.mapStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- Open = 0.9
        Parent = self.map,
    })
    -- saturation: white on the left, fading to the bare hue on the right
    self.satOverlay = self.window:Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 3,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.map,
    })
    self.window:Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = self.satOverlay })
    self.window:Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = self.satOverlay,
    })
    -- value: transparent at the top, fading to black at the bottom
    self.valOverlay = self.window:Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 4,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.map,
    })
    self.window:Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = self.valOverlay })
    self.window:Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Parent = self.valOverlay,
    })
end
-- The picker guts: sat/val map, hue bar and an editable hex field, all sitting under the
-- header. They're fully transparent while collapsed and fade in on open.
function ColorPicker:_buildPicker()
    self:_buildMap()
    self.satCursor = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 6,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.map,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.satCursor,
    })
    self.satCursorStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 2,
        Transparency = 1, -- Open = 0 (solid white)
        Parent = self.satCursor,
    })
    self.mapInteract = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 7,
        Parent = self.map,
    })
    -- Hue bar: vertical spectrum with a round handle tracking self.hue.
    self.hueBar = self.window:Create("Frame", {
        Position = UDim2.fromOffset(hueX, contentY),
        Size = UDim2.fromOffset(hueWidth, mapSize.Y),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.main,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.hueBar,
    })
    self.window:Create("UIGradient", {
        Color = hueSequence,
        Rotation = 90,
        Parent = self.hueBar,
    })
    self.hueHandle = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.fromOffset(hueWidth + 8, 8),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 4,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.hueBar,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.hueHandle,
    })
    self.hueHandleStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 2,
        Transparency = 1, -- Open = 0 (solid white)
        Parent = self.hueHandle,
    })
    self.hueInteract = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        -- pad the hit area sideways so the thin bar is easy to grab
        Size = UDim2.new(1, 16, 1, 8),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Text = "",
        TextTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = self.hueBar,
    })
    -- Alpha bar: the colour fading top(opaque)->bottom(transparent). The bar's own transparency
    -- gradient does the fade (0 at top -> 1 at bottom), so the card shows through as it clears.
    -- The round handle tracks self.alpha.
    self.alphaBar = self.window:Create("Frame", {
        Position = UDim2.fromOffset(alphaX, contentY),
        Size = UDim2.fromOffset(alphaWidth, mapSize.Y),
        BackgroundColor3 = self.value,
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- Open = 0 (then the gradient fades it down its length)
        Parent = self.main,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.alphaBar,
    })
    self.alphaGradient = self.window:Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = self.alphaBar,
    })
    self.alphaHandle = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.fromOffset(alphaWidth + 8, 8),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 4,
        BackgroundTransparency = 1, -- Open = 0
        Parent = self.alphaBar,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.alphaHandle,
    })
    self.alphaHandleStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 2,
        Transparency = 1, -- Open = 0 (solid white)
        Parent = self.alphaHandle,
    })
    self.alphaInteract = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 16, 1, 8),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Text = "",
        TextTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = self.alphaBar,
    })
    -- Hex field under the big preview.
    self.hexBox = self.window:Create("Frame", {
        Position = UDim2.new(0, rightX, 0, contentY + 90),
        Size = UDim2.new(1, -(rightX + 20), 0, 30),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- Open = 0.9
        Parent = self.main,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 8),
        Parent = self.hexBox,
    })
    self.hexBoxStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- Open = 0.85
        Parent = self.hexBox,
    })
    self.hexInput = self.window:Create("TextBox", {
        Text = "#" .. self.value:ToHex():upper(),
        PlaceholderText = locale.t("Smart Input"),
        Size = UDim2.new(1, -14, 1, 0),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
        ClearTextOnFocus = false,
        ZIndex = 3,
        TextTransparency = 1, -- Open = 0.4
        Parent = self.hexBox,
    }, { TextColor3 = "ContentColor", FontFace = "Font", PlaceholderColor3 = "PlaceholderColor" })
    -- Alpha % field, sits right of the hex field. Same styling as hexBox.
    self.alphaBox = self.window:Create("Frame", {
        Position = UDim2.new(0, rightX, 0, contentY + 90),
        Size = UDim2.fromOffset(alphaFieldWidth, 30),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- Open = 0.9
        Parent = self.main,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 8),
        Parent = self.alphaBox,
    })
    self.alphaBoxStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- Open = 0.85
        Parent = self.alphaBox,
    })
    self.alphaInput = self.window:Create("TextBox", {
        Text = tostring(math.round(self.alpha * 100)) .. "%",
        PlaceholderText = "100%",
        Size = UDim2.new(1, -10, 1, 0),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
        ClearTextOnFocus = false,
        ZIndex = 3,
        TextTransparency = 1, -- Open = 0.4
        Parent = self.alphaBox,
    }, { TextColor3 = "ContentColor", FontFace = "Font", PlaceholderColor3 = "PlaceholderColor" })
    for region, target in { sat = self.mapInteract, hue = self.hueInteract, alpha = self.alphaInteract } do
        self.window:ConnectFor(self, target.InputBegan, function(input)
            if not self._isOpen or self._drag then
                return
            end
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                self._drag = region
                self:_setHeld(region)
                pointerDrag(self, input, ColorPicker._pump, true)
            end
        end)
    end
    -- commit the field on enter/click-away, parsing whatever format they typed. anything
    -- unrecognised just snaps back to the current colour.
    self.window:ConnectFor(self, self.hexInput.FocusLost, function()
        local color = parseColor(self.hexInput.Text)
        if color then
            self:Set(color)
        else
            self.hexInput.Text = "#" .. self.value:ToHex():upper()
        end
    end)
    -- alpha field: take the first number as a percent, clamp 0..100, else snap back
    self.window:ConnectFor(self, self.alphaInput.FocusLost, function()
        local n = tonumber((self.alphaInput.Text:gsub("[^%d%.]", "")))
        if n then
            self:SetAlpha(clamp01(n / 100))
        else
            self.alphaInput.Text = tostring(math.round(self.alpha * 100)) .. "%"
        end
    end)
end
function ColorPicker:_endDrag()
    self._drag = nil
    self:_setHeld(nil)
    if self._dragConnection then
        self._dragConnection:Disconnect()
        self._dragConnection = nil
    end
    self.window:_siaUsed(self, "set")
    self.window:_persist(self)
end
-- grow only the grabbed control a touch while dragging, so it reads as a press (same idea as
-- the slider handle swelling when held). region is "sat"/"hue"/"alpha" while held, nil on release.
function ColorPicker:_setHeld(region)
    local satSize = if region == "sat" then UDim2.fromOffset(16, 16) else UDim2.fromOffset(12, 12)
    local hueSize = if region == "hue" then UDim2.fromOffset(hueWidth + 12, 10) else UDim2.fromOffset(hueWidth + 8, 8)
    local alphaSize = if region == "alpha"
        then UDim2.fromOffset(alphaWidth + 12, 10)
        else UDim2.fromOffset(alphaWidth + 8, 8)
    variables.tweenService:Create(self.satCursor, heldInfo, { Size = satSize }):Play()
    variables.tweenService:Create(self.hueHandle, heldInfo, { Size = hueSize }):Play()
    variables.tweenService:Create(self.alphaHandle, heldInfo, { Size = alphaSize }):Play()
end
-- Mouse in AbsolutePosition space. GetMouseLocation() sits one gui-inset below where
-- AbsolutePosition measures from (verified in play: GetGuiObjectsAtPosition lines up with
-- AbsolutePosition, and GetMouseLocation is +inset.Y off it), so subtract the inset. Only Y
-- matters here since the inset is vertical, but subtract both to be safe.
function ColorPicker:_mouseLocation()
    local mouse = variables.userInputService:GetMouseLocation()
    local screenGui = self.window.screenGui
    if screenGui and screenGui.IgnoreGuiInset then
        return mouse - variables.guiService:GetGuiInset()
    end
    return mouse
end
-- Touch InputObject.Position is already in GUI coordinates.
function ColorPicker:_pump(touchPosition)
    -- the branches below mutate these in place
    local prevHue, prevSat, prevVal, prevAlpha = self.hue, self.sat, self.val, self.alpha
    if self._drag == "sat" then
        local size = self.map.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then
            return
        end
        local mouse = touchPosition or self:_mouseLocation()
        self.sat = clamp01((mouse.X - self.map.AbsolutePosition.X) / size.X)
        self.val = 1 - clamp01((mouse.Y - self.map.AbsolutePosition.Y) / size.Y)
    elseif self._drag == "hue" then
        local height = self.hueBar.AbsoluteSize.Y
        if height <= 0 then
            return
        end
        local mouse = touchPosition or self:_mouseLocation()
        self.hue = clamp01((mouse.Y - self.hueBar.AbsolutePosition.Y) / height)
    elseif self._drag == "alpha" then
        local height = self.alphaBar.AbsoluteSize.Y
        if height <= 0 then
            return
        end
        local mouse = touchPosition or self:_mouseLocation()
        -- top of the bar is fully opaque (alpha 1), bottom is clear (alpha 0)
        self.alpha = 1 - clamp01((mouse.Y - self.alphaBar.AbsolutePosition.Y) / height)
    else
        return
    end
    -- held but stationary: nothing moved, so dont re-render and hammer the callback every frame.
    -- compare the channels, not the colour they make: at val 0 (or sat 0) every hue is the same
    -- black, so a colour check would freeze the handles for the whole drag.
    if self.hue == prevHue and self.sat == prevSat and self.val == prevVal and self.alpha == prevAlpha then
        return
    end
    self.value = Color3.fromHSV(self.hue, self.sat, self.val)
    self:_render("drag")
    valueEvents.changed(self)
    self:_fireCallback()
end
-- paint every surface from the current hue/sat/val/alpha.
-- mode "instant": everything snaps (initial build / Set while collapsed).
-- mode "drag":    map tint + cursors glide on a short tween so they track the mouse smoothly.
-- mode "animate": everything eases on the slower tween (a discrete Set while the picker's open).
-- Cursors/handles are tinted to the colour under them; the preview shows the colour at its alpha.
function ColorPicker:_render(mode)
    local mapHue = Color3.fromHSV(self.hue, 1, 1)
    local satPos = UDim2.new(self.sat, 0, 1 - self.val, 0)
    local huePos = UDim2.new(0.5, 0, self.hue, 0)
    local alphaPos = UDim2.new(0.5, 0, 1 - self.alpha, 0)
    local previewT = 1 - self.alpha -- preview opacity tracks alpha
    local shadowT = 1 - 0.4 * self.alpha -- 0.6 (solid) at full alpha -> 1 (gone) at zero alpha
    if mode == "instant" then
        self.map.BackgroundColor3 = mapHue
        self.satCursor.Position, self.satCursor.BackgroundColor3 = satPos, self.value
        self.hueHandle.Position, self.hueHandle.BackgroundColor3 = huePos, mapHue
        self.alphaBar.BackgroundColor3 = self.value
        self.alphaHandle.Position, self.alphaHandle.BackgroundColor3 = alphaPos, self.value
        self.preview.BackgroundColor3 = self.value
        self.previewShadow.Color = self.value
        if not self.window.hidden then
            self.preview.BackgroundTransparency = previewT
            self.previewShadow.Transparency = shadowT
        end
    else
        local moveInfo = if mode == "drag" then dragInfo else followInfo
        variables.tweenService:Create(self.map, moveInfo, { BackgroundColor3 = mapHue }):Play()
        variables.tweenService
            :Create(self.satCursor, moveInfo, { Position = satPos, BackgroundColor3 = self.value })
            :Play()
        variables.tweenService:Create(self.hueHandle, moveInfo, { Position = huePos, BackgroundColor3 = mapHue }):Play()
        variables.tweenService
            :Create(self.alphaHandle, moveInfo, { Position = alphaPos, BackgroundColor3 = self.value })
            :Play()
        -- the preview + its glow morph colour and opacity together on the softer follow tween
        variables.tweenService:Create(self.alphaBar, followInfo, { BackgroundColor3 = self.value }):Play()
        local previewGoal = { BackgroundColor3 = self.value }
        local shadowGoal = { Color = self.value }
        if not self.window.hidden then
            previewGoal.BackgroundTransparency = previewT
            shadowGoal.Transparency = shadowT
        end
        variables.tweenService:Create(self.preview, followInfo, previewGoal):Play()
        variables.tweenService:Create(self.previewShadow, followInfo, shadowGoal):Play()
    end
    -- dont fight the user while they're typing in a field
    if not self.hexInput:IsFocused() then
        self.hexInput.Text = "#" .. self.value:ToHex():upper()
    end
    if not self.alphaInput:IsFocused() then
        self.alphaInput.Text = tostring(math.round(self.alpha * 100)) .. "%"
    end
    self:_renderInvisible(mode ~= "instant")
end
-- Fade the "Invisible" overlay in as alpha nears 0 (only on the open preview - it wouldnt fit
-- the header pill). Fully in at alpha 0, gone by ~12% alpha.
function ColorPicker:_renderInvisible(animate)
    local inv = 0
    if self._isOpen and not self.window.hidden then
        inv = clamp01((0.12 - self.alpha) / 0.12)
    end
    local t = 1 - inv
    if animate then
        variables.tweenService:Create(self.invisibleIcon, fadeInfo, { ImageTransparency = t }):Play()
        variables.tweenService:Create(self.invisibleText, fadeInfo, { TextTransparency = t }):Play()
    else
        self.invisibleIcon.ImageTransparency = t
        self.invisibleText.TextTransparency = t
    end
end
function ColorPicker:_fireCallback()
    self.window:_runGuarded(self, self.callback, self.value, self.alpha)
end
function ColorPicker:_open()
    if self._isOpen then
        return
    end
    self._isOpen = true
    self:_setControlsVisible(true) -- back into input before they fade in
    if self._outsideClickConn then
        self.window:Disconnect(self._outsideClickConn)
    end
    self._outsideClickConn = self.window:Connect(variables.userInputService.InputBegan, function(input)
        if
            input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch
        then
            return
        end
        local pos = input.Position
        local mainPos = self.main.AbsolutePosition
        local mainSize = self.main.AbsoluteSize
        if
            pos.X < mainPos.X
            or pos.X > mainPos.X + mainSize.X
            or pos.Y < mainPos.Y
            or pos.Y > mainPos.Y + mainSize.Y
        then
            self:_close()
        end
    end)
    variables.tweenService:Create(self.main, openInfo, { Size = UDim2.new(1, -20, 0, self._openHeight) }):Play()
    -- the header pill morphs out into the big swatch as the card grows
    variables.tweenService
        :Create(self.preview, openInfo, { Position = self._previewOpenPos, Size = self._previewOpenSize })
        :Play()
    self:_applyPickerVisibility(true, true)
    self:_renderInvisible(true)
end
function ColorPicker:_close()
    if not self._isOpen then
        return
    end
    self._isOpen = false
    if self._outsideClickConn then
        self.window:Disconnect(self._outsideClickConn)
        self._outsideClickConn = nil
    end
    -- a drag in progress shouldnt keep running once the picker is gone
    if self._drag then
        self:_endDrag()
    end
    if self.hexInput:IsFocused() then
        self.hexInput:ReleaseFocus()
    end
    if self.alphaInput:IsFocused() then
        self.alphaInput:ReleaseFocus()
    end
    self:_applyPickerVisibility(false, true)
    self:_renderInvisible(true)
    variables.tweenService
        :Create(self.preview, openInfo, { Position = previewClosedPos, Size = previewClosedSize })
        :Play()
    variables.tweenService:Create(self.main, openInfo, { Size = UDim2.new(1, -20, 0, headerHeight) }):Play()
    -- once the controls have faded, drop them out of input so a transparent field below the
    -- collapsed header cant grab the cursor
    task.delay(fadeInfo.Time, function()
        if not self._isOpen then
            self:_setControlsVisible(false)
        end
    end)
end
-- One source of truth for the picker controls' shown/hidden transparencies. Used both to hide
-- them instantly at build and to fade them on open/close, so every control is listed in exactly
-- one place - adding one cant re-introduce the bleed-through we'd get from a stray opaque fill
-- (there's no clip). The card height + preview morph animate separately.
function ColorPicker:_applyPickerVisibility(open, animate)
    local set = {
        [self.map] = { BackgroundTransparency = if open then 0 else 1 },
        [self.satOverlay] = { BackgroundTransparency = if open then 0 else 1 },
        [self.valOverlay] = { BackgroundTransparency = if open then 0 else 1 },
        [self.mapStroke] = { Transparency = if open then 0.9 else 1 },
        [self.satCursor] = { BackgroundTransparency = if open then 0 else 1 },
        [self.satCursorStroke] = { Transparency = if open then 0 else 1 },
        [self.hueBar] = { BackgroundTransparency = if open then 0 else 1 },
        [self.hueHandle] = { BackgroundTransparency = if open then 0 else 1 },
        [self.hueHandleStroke] = { Transparency = if open then 0 else 1 },
        [self.alphaBar] = { BackgroundTransparency = if open then 0 else 1 },
        [self.alphaHandle] = { BackgroundTransparency = if open then 0 else 1 },
        [self.alphaHandleStroke] = { Transparency = if open then 0 else 1 },
        [self.hexBox] = { BackgroundTransparency = if open then 0.9 else 1 },
        [self.hexBoxStroke] = { Transparency = if open then 0.85 else 1 },
        [self.hexInput] = { TextTransparency = if open then 0.4 else 1 },
        [self.alphaBox] = { BackgroundTransparency = if open then 0.9 else 1 },
        [self.alphaBoxStroke] = { Transparency = if open then 0.85 else 1 },
        [self.alphaInput] = { TextTransparency = if open then 0.4 else 1 },
    }
    for instance, props in set do
        if animate then
            variables.tweenService:Create(instance, fadeInfo, props):Play()
        else
            for prop, value in props do
                instance[prop] = value
            end
        end
    end
end
-- The picker controls sit below the header even while collapsed (the card doesnt clip), so a
-- transparent TextBox or button down there would still catch the cursor and clicks. Toggling the
-- top control frames off drops the whole cluster out of input when closed. The preview pill is
-- separate, so it stays.
function ColorPicker:_setControlsVisible(visible)
    for _, frame in { self.map, self.hueBar, self.alphaBar, self.hexBox, self.alphaBox } do
        frame.Visible = visible
    end
end
-- Pick side-by-side (wide) vs stacked (narrow) from the real width and apply the mode's
-- geometry. map + hue stay top-left in both; only the preview's open rect, the hex field and
-- the open height change. Re-tweens live if the mode flips while open.
function ColorPicker:_applyLayout()
    local width = self.main.AbsoluteSize.X
    local mode = if width > 0 and width < narrowWidth then "narrow" else "wide"
    if mode == self._layoutMode then
        return
    end
    self._layoutMode = mode
    local l = layoutSpec[mode]
    self._openHeight = l.height
    self._previewOpenPos = l.previewPos
    self._previewOpenSize = l.previewSize
    self.hexBox.Position = l.hexPos
    self.hexBox.Size = l.hexSize
    self.alphaBox.Position = l.alphaFieldPos
    self.alphaBox.Size = l.alphaFieldSize
    if self._isOpen then
        variables.tweenService:Create(self.main, openInfo, { Size = UDim2.new(1, -20, 0, self._openHeight) }):Play()
        variables.tweenService
            :Create(self.preview, openInfo, { Position = self._previewOpenPos, Size = self._previewOpenSize })
            :Play()
    end
end
function ColorPicker:Set(color, skipCallback)
    self.value = coerceColor(color, self.value)
    self.hue, self.sat, self.val = self.value:ToHSV()
    -- ease the cursors only when the picker is open, otherwise theres nothing on screen to move
    self:_render(if self._isOpen then "animate" else "instant")
    valueEvents.changed(self, skipCallback)
    if not skipCallback then
        self:_fireCallback()
        self.window:_persist(self)
    end
end
function ColorPicker:SetAlpha(alpha, skipCallback)
    self.alpha = clamp01(if type(alpha) == "number" then alpha else self.alpha)
    self:_render(if self._isOpen then "animate" else "instant")
    valueEvents.changed(self, skipCallback)
    if not skipCallback then
        self:_fireCallback()
        self.window:_persist(self)
    end
end
-- Persistence: RRGGBB plus an alpha byte (AA) so alpha round-trips.
function ColorPicker:_serialize()
    return self.value:ToHex() .. string.format("%02x", math.clamp(math.round((self.alpha or 1) * 255), 0, 255))
end
-- Restore colour + alpha from that hex. Old 6-char configs (no alpha byte) still load. Alpha is
-- set silently first so the Set fires the callback just once, with the final colour and alpha.
function ColorPicker:_deserialize(raw)
    local hex = tostring(raw)
    local alpha = nil
    if #hex >= 8 then
        alpha = (tonumber(hex:sub(7, 8), 16) or 255) / 255
        hex = hex:sub(1, 6)
    end
    -- resolve the colour before applying anything: fromHex throws on a malformed string, and
    -- an alpha set first would stick while the colour fell back to the default
    local ok, color = pcall(Color3.fromHex, hex)
    if not ok then
        return
    end
    if alpha then
        self:SetAlpha(alpha, true)
    end
    self:Set(color)
end
function ColorPicker:_setShown(shown, animate)
    local w = self.window
    if shown then
        w:_revealCommon(self, animate)
        -- the preview shows the colour at its alpha, so its opacity tracks alpha even in the header
        w:_reveal(self.preview, { BackgroundTransparency = 1 - self.alpha }, animate)
        w:_reveal(self.previewShadow, { Transparency = 1 - 0.4 * self.alpha }, animate)
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.preview, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.previewShadow, { Transparency = 1 }, animate)
        -- if the window hides while we're open, collapse so we dont reopen mid-air
        if self._isOpen then
            self:_close()
        end
    end
end
moveable(ColorPicker)
lockable(ColorPicker)
return ColorPicker
end
__ensureNode("Rayfield/components/console")
__factories["Rayfield/components/console"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- A monospaced block for code or log output. It holds the height it's given and scrolls inside
-- itself, so a console that fills up doesn't push the rest of the page down the screen.
--
-- One label per line, not one label for the whole body: a single auto-sized label inside a
-- fixed-height scroller gets clamped to one viewport, and the canvas then has nothing to
-- scroll. A row each keeps every label short enough that its own height is never the thing
-- being clamped, and the list layout measures the canvas for us.
local Console = {}
Console.__index = Console
Console.__type = "Console"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local moveable = require(utility.moveable)
local locale = require(utility.locale)
local defaultHeight = 120
local minHeight = 48
local titleHeight = 24 -- the row the name sits on, when there is one
local padding = 17
local textPadding = 12 -- inside the panel; log output sits close to its edge
local textSize = 12
local lineHeight = 1.25 -- dense, the way a real log reads
-- How many lines the block keeps. Past this the oldest roll off the top, so a console left
-- running all session cant grow without end.
local defaultMaxLines = 200
-- Monospace, so columns line up. Not the brand font: this is output, not copy.
local monoFont = Font.fromEnum(Enum.Font.Code)
function Console.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name,
        description = properties.description or properties.Description,
        height = math.max(tonumber(properties.height or properties.Height) or defaultHeight, minHeight),
        -- a log pins itself to the newest line; a code sample stays where you left it
        follow = properties.follow or properties.Follow or false,
        maxLines = math.max(tonumber(properties.maxLines or properties.MaxLines) or defaultMaxLines, 1),
        lines = {},
        -- Pooled and recycled in a ring. Appending at capacity rewrites one label and gives it
        -- the next LayoutOrder, so a line costs the same whether the buffer holds ten or a
        -- thousand - rewriting every row on every append is what makes a console crawl.
        lineLabels = {},
        head = 1, -- the pooled label holding the oldest line
        nextOrder = 1,
        textDirty = true,
    }, Console)
    self:_build()
    self:_setLines(properties.text or properties.Text or "")
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    return self
end
-- The body as one string. Built on demand: joining every line on each append would put an O(n)
-- cost on the one path that has to stay cheap.
function Console:Get(): string
    if self.textDirty then
        self.text = table.concat(self.lines, "\n")
        self.textDirty = false
    end
    return self.text
end
-- Split a body into lines and keep only the newest maxLines of them.
function Console:_setLines(text)
    text = if type(text) == "string" then text else tostring(text)
    table.clear(self.lines)
    if text ~= "" then
        for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
            table.insert(self.lines, line)
        end
    end
    self:_trim()
    self:_flush()
end
-- Drop from the front until the buffer fits. table.move rather than repeated table.remove, so
-- a burst of output doesn't turn into a quadratic shuffle.
function Console:_trim()
    local excess = #self.lines - self.maxLines
    if excess <= 0 then
        return
    end
    table.move(self.lines, excess + 1, #self.lines, 1)
    for index = #self.lines, #self.lines - excess + 1, -1 do
        self.lines[index] = nil
    end
end
-- A row for a line. Created once and then recycled; the pool never exceeds maxLines.
function Console:_makeLabel()
    return self.window:Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        FontFace = monoFont,
        TextSize = textSize,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        LineHeight = lineHeight,
        RichText = false, -- it's output; angle brackets are text, not markup
        -- a line added after the reveal comes in at whatever the rest are already at
        TextTransparency = self._textTransparency or 1,
        Parent = self.scroll,
    }, { TextColor3 = "ContentColor" })
end
-- a blank line still has to take a row, and an empty label collapses to nothing
local function rowText(line: string): string
    return if line == "" then " " else line
end
-- Rebuild every row from the buffer. Only the paths that replace the whole body use this;
-- Append has its own O(1) route below.
function Console:_flush()
    self.textDirty = true
    for index, line in self.lines do
        local label = self.lineLabels[index]
        if not label then
            label = self:_makeLabel()
            self.lineLabels[index] = label
        end
        label.LayoutOrder = index
        label.Text = rowText(line)
        label.Visible = true
    end
    for index = #self.lines + 1, #self.lineLabels do
        self.lineLabels[index].Visible = false
    end
    self.head = 1
    self.nextOrder = #self.lines + 1
    self:_follow()
end
-- One line, one label write. At capacity the oldest row is recycled into the newest position
-- rather than every row shuffling up, so the cost doesn't grow with the buffer.
function Console:_pushLine(line: string)
    self.textDirty = true
    if #self.lines < self.maxLines then
        table.insert(self.lines, line)
        local index = #self.lines
        local label = self.lineLabels[index]
        if not label then
            label = self:_makeLabel()
            self.lineLabels[index] = label
        end
        label.LayoutOrder = self.nextOrder
        label.Text = rowText(line)
        label.Visible = true
        self.nextOrder += 1
        return
    end
    -- full: drop the oldest line and hand its row to the newest one. table.move rather than
    -- table.remove so the shift is one bulk copy instead of a per-element slide.
    table.move(self.lines, 2, #self.lines, 1)
    self.lines[#self.lines] = line
    local label = self.lineLabels[self.head]
    label.LayoutOrder = self.nextOrder
    label.Text = rowText(line)
    label.Visible = true
    self.nextOrder += 1
    self.head = (self.head % #self.lineLabels) + 1
end
function Console:_build()
    local top = if self.name then titleHeight else 0
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, self.height + top + padding * 2),
        BorderSizePixel = 0,
        Name = self.name or "Console",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    if self.name then
        self.container = self.window:Create("Frame", {
            Size = UDim2.new(1, -padding * 2, 0, 16),
            Position = UDim2.new(0, padding, 0, padding),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = self.main,
        })
        self.title = self.window:Create("TextLabel", {
            Text = locale.t(self.name),
            Size = UDim2.fromScale(1, 1),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            -- Animation
            TextTransparency = 1, -- In = 0
            Parent = self.container,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
    end
    -- The inset panel the text scrolls inside. Darker than the element it sits on, the way a
    -- terminal reads against the window around it.
    self.panel = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -padding),
        Size = UDim2.new(1, -padding * 2, 0, self.height),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    }, { BackgroundColor3 = "StatBackground" })
    self.window:Create("UICorner", {
        Parent = self.panel,
    }, { CornerRadius = "ElementCornerRadius" })
    self.panelStroke = self.window:Create("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        -- Animation
        Transparency = 1, -- In = 0.9
        Parent = self.panel,
    }, { Color = "SurfaceStroke" })
    self.scroll = self.window:Create("ScrollingFrame", {
        Size = UDim2.new(1, -textPadding * 2, 1, -textPadding * 2),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = self.panel,
    })
    -- the layout is what measures the canvas, so the rows themselves can stay simple
    self.scrollLayout = self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.scroll,
    })
    self:_watchCanvas()
end
-- Pin to the bottom. Asking for a position past the end is fine: Roblox clamps it to the real
-- maximum, which saves working out the viewport height ourselves.
function Console:_pin()
    local scroll = self.scroll
    if not scroll or not scroll.Parent then
        return
    end
    scroll.CanvasPosition = Vector2.new(0, scroll.AbsoluteCanvasSize.Y)
end
function Console:_follow()
    if not self.follow then
        return
    end
    self:_pin()
    task.defer(function()
        self:_pin()
    end)
end
-- The canvas only settles a frame or two after the rows change, so pinning once on Append is a
-- race. The layout's content size is the thing that actually moves, so follow that instead.
function Console:_watchCanvas()
    self.window:ConnectFor(self, self.scrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        if self.follow then
            self:_pin()
        end
    end)
end
-- Replace the whole body.
function Console:Set(text)
    self:_setLines(text)
end
-- Add a line to the end, the way a console does. Once the buffer is full the oldest line rolls
-- off the top, so what you see is always the newest output.
function Console:Append(line)
    line = if type(line) == "string" then line else tostring(line)
    for part in string.gmatch(line .. "\n", "([^\n]*)\n") do
        self:_pushLine(part)
    end
    self:_follow()
end
function Console:Clear()
    table.clear(self.lines)
    self:_flush()
end
-- Put the body on the clipboard, where the executor gives us one. Returns whether it landed.
function Console:Copy(): boolean
    local clipboard = (getgenv and getgenv().setclipboard) or setclipboard
    if typeof(clipboard) ~= "function" then
        return false
    end
    return (pcall(clipboard, self:Get()))
end
-- Change how tall the block stands. The panel takes the height; the element grows around it.
function Console:SetHeight(height)
    self.height = math.max(tonumber(height) or defaultHeight, minHeight)
    local top = if self.name then titleHeight else 0
    self.panel.Size = UDim2.new(1, -padding * 2, 0, self.height)
    self.main.Size = UDim2.new(1, -20, 0, self.height + top + padding * 2)
end
function Console:_setShown(shown, animate)
    local w = self.window
    -- no icon and (usually) no title, so the shared reveal doesn't fit; drive the parts directly
    w:_reveal(self.main, { BackgroundTransparency = if shown then w.theme.ElementTransparency or 0 else 1 }, animate)
    w:_reveal(self.stroke, { Transparency = if shown then w.theme.ElementStrokeTransparency else 1 }, animate)
    w:_reveal(self.panel, { BackgroundTransparency = if shown then 0 else 1 }, animate)
    w:_reveal(self.panelStroke, { Transparency = if shown then 0.9 else 1 }, animate)
    self._textTransparency = if shown then 0.15 else 1
    for _, label in self.lineLabels do
        w:_reveal(label, { TextTransparency = self._textTransparency }, animate)
    end
    if self.title then
        w:_reveal(self.title, { TextTransparency = if shown then 0 else 1 }, animate)
    end
    if self.descriptor then
        w:_reveal(self.descriptor.titleLabel, { TextTransparency = if shown then 0.7 else 1 }, animate)
    end
end
function Console:Remove()
    if self.Destroy then
        self:Destroy()
        return
    end
    if self.descriptor then
        self.descriptor:Remove()
    end
    self.main:Destroy()
end
moveable(Console)
return Console
end
__ensureNode("Rayfield/components/custom")
__factories["Rayfield/components/custom"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local utility = script.Parent.Parent.utility
local events = require(utility.valueEvents)
local lifecycle = require(script.Parent.element)
local Custom = {}
Custom.__index = Custom
Custom.__type = "Custom"
-- The frame belongs to the tab. The renderer owns its contents and may return
-- a cleanup function for resources outside that subtree.
function Custom.new(tab, props)
    assert(type(props.render) == "function", "Custom.render is required")
    local valueType = type(props.value)
    assert(
        valueType == "boolean" or valueType == "number" or valueType == "string",
        "Expected a boolean, number or string"
    )
    local self = setmetatable({
        tab = tab,
        window = tab.window,
        name = props.name or "Custom",
        flag = props.flag,
        forgetState = props.forgetState or tab.forgetState,
        value = props.value,
        callback = props.callback,
        update = props.update,
        _customShown = not tab.window.hidden,
    }, Custom)
    self.main = self.window:Create("Frame", {
        Name = self.name,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, props.height or 40),
        Visible = not self.window.hidden,
        Parent = tab.tabPage,
    })
    local ok, err = pcall(function()
        local cleanup = props.render(self.main, self, self.window.theme)
        assert(cleanup == nil or type(cleanup) == "function", "Expected a cleanup function or nil")
        self._cleanup = cleanup
        self:_refreshTheme()
    end)
    if not ok then
        lifecycle.teardown(self.window, { self })
        self.window:DestroySubtree(self.main)
        error(err, 2)
    end
    self.window:_registerControl(self)
    return self
end
function Custom:Connect(signal, callback)
    return self.window:ConnectFor(self, signal, function(...)
        if not self.locked and not self.tab.locked and not self._destroyed then
            callback(...)
        end
    end)
end
function Custom:_refreshTheme()
    if self.update then
        self.update(self.main, self.value, self.window.theme)
    end
end
function Custom:Set(value, silent)
    if self._destroyed or type(value) ~= type(self.value) or value == self.value then
        return
    end
    self.value = value
    self:_refreshTheme()
    events.changed(self, silent)
    if not silent and self.callback then
        self.window:_runGuarded(self, self.callback, value)
    end
    if not silent then
        self.window:_persist(self)
    end
end
function Custom:_setShown(shown)
    self._customShown = shown
    self.main.Visible = shown and self._effectiveVisible ~= false
end
require(utility.lockable)(Custom)
require(utility.moveable)(Custom)
return Custom
end
__ensureNode("Rayfield/components/descriptor")
__factories["Rayfield/components/descriptor"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Descriptor = {}
Descriptor.__index = Descriptor
Descriptor.__type = "Descriptor"
local locale = require(script.Parent.Parent.utility.locale)
function Descriptor.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        description = properties.description or properties.Description or "",
    }, Descriptor)
    self.main = self.window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -30, 0, 0),
        Parent = self.tab.tabPage,
    })
    self.window:Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.main,
    })
    self.titleLabel = self.window:Create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        RichText = true,
        Size = UDim2.new(1, -90, 0, 0),
        Text = locale.t(self.description),
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        -- Animation
        TextTransparency = 1, -- In = 0.7
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- Bottom spacing
    self.window:Create("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1,
        Size = UDim2.fromOffset(0, 15),
        Parent = self.main,
    })
    return self
end
return Descriptor
end
__ensureNode("Rayfield/components/divider")
__factories["Rayfield/components/divider"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- A rule across the page. A Section groups by naming what follows it, so breaking a page into
-- parts meant giving every part a heading whether it wanted one or not. This breaks without
-- saying anything, takes a word in the middle when there is one worth saying, and with no line
-- at all is simply room, which nothing else offered either.
local Divider = {}
Divider.__index = Divider
Divider.__type = "Divider"
local moveable = require(script.Parent.Parent.utility.moveable)
local locale = require(script.Parent.Parent.utility.locale)
local lineThickness = 1
local defaultSpacing = 12
local labelGap = 10
local labelHeight = 14
local textSize = 12
-- Faint on purpose. A rule is there to be noticed only when looked for; anything heavier reads
-- as a border and starts competing with the element strokes either side of it.
local lineShown = 0.88
local labelShown = 0.55
function Divider.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local spacing = properties.spacing or properties.Spacing
    local text = properties.text or properties.Text
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        text = if text ~= nil then tostring(text) else "",
        spacing = if type(spacing) == "number" then math.max(spacing, 0) else defaultSpacing,
        -- no rule is a divider that only takes room, which is the other thing people reach a
        -- divider for and the only way to get it
        line = properties.line ~= false and properties.Line ~= false,
    }, Divider)
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -40, 0, 0),
        BorderSizePixel = 0,
        Name = "Divider",
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, labelGap),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Parent = self.main,
    })
    if self.line then
        self.left = self:_buildHalf(1)
    end
    if self.text ~= "" then
        self:_buildLabel()
    end
    self:_applyHeight()
    return self
end
-- One side of the rule. The halves share whatever the label leaves, so the line stays centred
-- whatever the word in the middle is.
function Divider:_buildHalf(order)
    local rule = self.window:Create("Frame", {
        Size = UDim2.new(0, 0, 0, lineThickness),
        BorderSizePixel = 0,
        LayoutOrder = order,
        -- Animation
        BackgroundTransparency = 1, -- In = lineShown
        Parent = self.main,
    }, { BackgroundColor3 = "ContentColor" })
    self.window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Fill,
        Parent = rule,
    })
    return rule
end
-- The word in the middle and the far half it splits the rule into, built the first time one is
-- wanted. A plain rule is a single span with nothing to write to, so a divider that gains a
-- word later grows the parts then rather than every rule carrying ones it never shows.
function Divider:_buildLabel()
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.text),
        Size = UDim2.fromOffset(0, labelHeight),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = textSize,
        TextXAlignment = Enum.TextXAlignment.Center,
        LayoutOrder = 2,
        -- Animation
        TextTransparency = 1, -- In = labelShown
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    if self.line then
        self.right = self:_buildHalf(3)
    end
end
-- Spacing is the room above and below, so the height is that twice over plus whatever sits
-- between: a label if there is one, the rule if not, nothing at all on a spacer.
function Divider:_applyHeight()
    local content = if self.text ~= "" then labelHeight elseif self.line then lineThickness else 0
    self.main.Size = UDim2.new(1, -40, 0, self.spacing * 2 + content)
end
-- Swap the word in the middle, or clear it with "". A divider built without one builds its
-- label here on the first call, so this always lands.
--
-- It rebinds rather than writing the label directly: the window remembers the source each
-- localised property was built from and re-resolves them all on SetLocale, so a direct write
-- would be undone by the next language change.
function Divider:Set(text)
    self.text = if text ~= nil then tostring(text) else ""
    if self.text ~= "" and not self.title then
        self:_buildLabel()
        -- built after the page was revealed, so it has to be brought in on its own or it stays
        -- fully transparent
        if not self.window.hidden then
            self:_setShown(true, true)
        end
    end
    -- nothing to write to only when there is nothing to write, which is the state asked for
    if self.title then
        self.window:_bindLocale(self.title, "Text", self.text)
        -- clearing the word closes the rule back up. The halves sit either side of the label
        -- with a gap between them, so hiding the label alone leaves that gap in the middle of
        -- the line. The layout skips what it cannot see, so dropping the far half leaves the
        -- near one filling the width on its own, which is the plain rule again.
        local named = self.text ~= ""
        self.title.Visible = named
        if self.right then
            self.right.Visible = named
        end
    end
    self:_applyHeight()
end
function Divider:_setShown(shown, animate)
    local w = self.window
    local ruleTransparency = if shown then lineShown else 1
    w:_reveal(self.left, { BackgroundTransparency = ruleTransparency }, animate)
    w:_reveal(self.right, { BackgroundTransparency = ruleTransparency }, animate)
    w:_reveal(self.title, { TextTransparency = if shown then labelShown else 1 }, animate)
end
moveable(Divider)
return Divider
end
__ensureNode("Rayfield/components/drag")
__factories["Rayfield/components/drag"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Drag = {}
Drag.__index = Drag
Drag.__type = "Drag"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local constants = require(utility.constants)
function Drag.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
    }, Drag)
    -- Drag Point
    self.drag = self.window:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(150, 20),
        AnchorPoint = Vector2.new(0.5, 0.5),
        -- hangs under the window's bottom edge; derived from the real size so it's right on the
        -- first open too (Show/minimise recompute the same way against self.size)
        Position = UDim2.new(0.5, 0, 0.5, self.window.size.Y.Offset / 2 + 15),
        ZIndex = constants.zIndex.drag,
        -- Animation
        Visible = false, -- In = true
        Parent = self.window.screenGui,
    })
    self.dragCosmetic = self.window:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.3),
        ZIndex = constants.zIndex.drag,
        -- Animation
        BackgroundTransparency = 1, -- In = 0.7
        Size = UDim2.fromOffset(0, 4), -- In = 100, 4
        Parent = self.drag,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 20),
        Parent = self.dragCosmetic,
    })
    -- White glow behind the drag bar
    self.window:CreateGlow(self.dragCosmetic, Color3.fromRGB(255, 255, 255), 10, 0.5)
    self.dragInteract = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        TextTransparency = 1,
        ZIndex = constants.zIndex.drag,
        Parent = self.drag,
    })
    local dragging = nil
    local relative = nil
    -- main.Position offsets live in a space shifted from AbsolutePosition by the gui inset,
    -- even though the ScreenGui ignores inset. so the drag target has to add the inset back
    -- or the window lands ~inset px too high (measured in play: without it, jumps up ~58px).
    local offset = Vector2.zero
    local screenGui = self.window.screenGui
    if screenGui and screenGui.IgnoreGuiInset then
        offset = variables.guiService:GetGuiInset()
    end
    local function pointerPosition()
        if dragging.UserInputType == Enum.UserInputType.Touch then
            local position = dragging.Position
            return Vector2.new(position.X, position.Y)
        end
        return variables.userInputService:GetMouseLocation()
    end
    -- main sits at the cursor target, the drag bar hangs under its bottom edge
    local function getTargets()
        local position = pointerPosition() + relative + offset
        local x, y = position.X, position.Y
        -- keepOnScreen: clamp the centre so it cant be pulled off screen
        if self.window.settings and self.window.settings.keepOnScreen then
            local size = self.window.main.AbsoluteSize
            local screen = self.window.screenGui.AbsoluteSize
            local margin = 8
            local halfX, halfY = size.X / 2, size.Y / 2
            -- math.max in case the window is bigger than the screen
            x = math.clamp(x, halfX + margin, math.max(halfX + margin, screen.X - halfX - margin))
            y = math.clamp(y, halfY + margin, math.max(halfY + margin, screen.Y - halfY - margin))
        end
        local mainTarget = UDim2.fromOffset(x, y)
        local dragTarget = UDim2.fromOffset(x, y + (self.window.main.Size.Y.Offset / 2 + 15))
        return mainTarget, dragTarget
    end
    self.window:Connect(self.drag.MouseEnter, function()
        if not dragging and not self.window.hidden then
            self.window:_transition(
                self.dragCosmetic,
                TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { BackgroundTransparency = 0.5, Size = UDim2.new(0, 120, 0, 4) }
            )
        end
    end)
    self.window:Connect(self.drag.MouseLeave, function()
        if not dragging and not self.window.hidden then
            self.window:_transition(
                self.dragCosmetic,
                TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { BackgroundTransparency = 0.7, Size = UDim2.new(0, 100, 0, 4) }
            )
        end
    end)
    -- Letting go, however it happens: the button coming up, the client losing focus, or the
    -- window going away out from under the grab. Only settle the bar back into line when
    -- theres something to look at, otherwise theres a tween to fight.
    local function releaseDrag()
        if not dragging then
            return
        end
        if not self.window:_interactive() then
            dragging = nil
            return
        end
        self.window:_transition(
            self.dragCosmetic,
            TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = UDim2.new(0, 100, 0, 4), BackgroundTransparency = 0.7 }
        )
        -- main lags while dragging, so settle both into line on release
        local settle = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local mainTarget, dragTarget = getTargets()
        dragging = nil
        self.window:_transition(self.window.main, settle, { Position = mainTarget })
        self.window:_transition(self.drag, settle, { Position = dragTarget })
    end
    self.window:Connect(self.dragInteract.InputBegan, function(input, processed)
        if processed or dragging then
            return
        end
        local inputType = input.UserInputType.Name
        if inputType == "MouseButton1" or inputType == "Touch" then
            -- a grab started mid-reveal would fight the tween thats still moving the window
            if not self.window:_interactive() then
                return
            end
            dragging = input
            -- refetch in case the inset changed (e.g. topbar toggled) since construction
            if screenGui and screenGui.IgnoreGuiInset then
                offset = variables.guiService:GetGuiInset()
            end
            relative = self.window.main.AbsolutePosition
                + self.window.main.AbsoluteSize * self.window.main.AnchorPoint
                - pointerPosition()
            if not self.window.hidden then
                self.window:_transition(
                    self.dragCosmetic,
                    TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 110, 0, 4), BackgroundTransparency = 0 }
                )
            end
        end
    end)
    self.window:Connect(variables.userInputService.InputEnded, function(input)
        if
            dragging
            and (
                input == dragging
                or (
                    dragging.UserInputType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseButton1
                )
            )
        then
            releaseDrag()
        end
    end)
    -- alt-tabbing with the button still down never delivers InputEnded, so without this the
    -- grab stays armed and the window snaps to the cursor the moment youre back
    self.window:Connect(variables.userInputService.WindowFocusReleased, releaseDrag)
    -- exponential smoothing per frame instead of a new tween each frame. constant is the
    -- fraction of the gap left after 1s, so smaller = snappier. main lags, the bar tracks tight
    local mainRemaining = 1e-7
    local barRemaining = 1e-60
    self.window:Connect(variables.runService.RenderStepped, function(dt)
        if not dragging then
            return
        end
        if
            dragging.UserInputState == Enum.UserInputState.Cancel
            or dragging.UserInputState == Enum.UserInputState.End
        then
            releaseDrag()
            return
        end
        -- hidden or mid-animation means the grab went stale under us, so drop it here rather
        -- than let it wake up later and yank the window to wherever the cursor drifted
        if not self.window:_interactive() then
            releaseDrag()
            return
        end
        local mainTarget, dragTarget = getTargets()
        if self.window.settings.reducedMotion then
            self.window.main.Position = mainTarget
            self.drag.Position = dragTarget
            return
        end
        self.window.main.Position = self.window.main.Position:Lerp(mainTarget, 1 - mainRemaining ^ dt)
        self.drag.Position = self.drag.Position:Lerp(dragTarget, 1 - barRemaining ^ dt)
    end)
    return self
end
return Drag
end
__ensureNode("Rayfield/components/dropdown")
__factories["Rayfield/components/dropdown"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Dropdown = {}
Dropdown.__index = Dropdown
Dropdown.__type = "Dropdown"
-- Utility
local utility = script.Parent.Parent.utility
local valueEvents = require(utility.valueEvents)
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local image = require(utility.image)
local constants = require(utility.constants)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
local windowSizing = require(utility.windowSizing)
local lockable = require(utility.lockable)
local chevronIcon = constants.icons.chevron
local checkIcon = constants.icons.check
local dotIcon = constants.icons.dot
local searchIconAsset = constants.icons.search
-- Per-corner radii: an option's edge is rounded when nothing sits next to it, sharp otherwise
local roundRadius = UDim.new(0, 12)
local flatRadius = UDim.new(0, 7)
local searchCollapsedHeight = 30
local searchExpandedHeight = 38
-- Option row geometry. The open height is added up from these, so a cap written as a bare
-- number cant drift out of step with the rows its meant to be counting.
local optionHeight = 38
local optionGap = 5
local listPadding = 2 -- above and below the rows, so the first and last strokes clear the clip
-- Everything the card owes around its rows: the header pill it sits under, the gap between
-- them, and its own padding.
local headerHeight = 41
local headerGap = 6
local cardPaddingTop = 7
local cardPaddingBottom = 6
local cardPadding = cardPaddingTop + cardPaddingBottom
-- Most rows we'll ever show at once. Past this the list scrolls rather than the card growing.
local maxVisibleOptions = 4
-- Keep short lists ready to open. Longer lists can cost hundreds of instances
-- before the player has even visited their tab.
local eagerOptionLimit = 32
-- The row of bulk actions a multi-select card carries above its list.
local actionsHeight = 22
local hintTween = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local hoverTween = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- How visible the scrollbar is while there is list left to reach. Faint on purpose: it is there
-- to say the list carries on, not to be furniture.
local scrollbarShown = 0.4
local searchTween = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local function dedupStrings(arr)
    local seen = {}
    local out = {}
    for _, v in arr do
        if typeof(v) == "string" and not seen[v] then
            seen[v] = true
            table.insert(out, v)
        end
    end
    return out
end
local function normalizeValue(value, multi)
    if value == nil then
        return {}
    end
    if typeof(value) == "string" then
        return { value }
    end
    if typeof(value) == "table" then
        local out = dedupStrings(value)
        if not multi and #out > 1 then
            return { out[1] }
        end
        return out
    end
    return {}
end
-- The visible selection is always the intent narrowed to options that currently exist.
local function intersectWithOptions(value, options)
    local out = {}
    for _, v in value do
        if table.find(options, v) then
            table.insert(out, v)
        end
    end
    return out
end
local function sameSelection(a, b)
    if #a ~= #b then
        return false
    end
    for _, v in a do
        if not table.find(b, v) then
            return false
        end
    end
    return true
end
function Dropdown.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local options = properties.options or properties.Options or {}
    local multiSelect = properties.multiSelect or properties.MultiSelect or properties.MultipleOptions or false
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Dropdown",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState, -- dont save config for this element if true.
        flag = properties.flag
            or properties.Flag
            or (
                not (properties.forgetState or properties.ForgetState or tab.forgetState)
                    and functions.deriveFlagFromName(properties.name or properties.Name or "Dropdown")
                or nil
            ),
        callback = properties.callback or properties.Callback or function() end,
        options = dedupStrings(options),
        multiSelect = multiSelect,
        placeholderText = locale.resolve(properties.placeholder or properties.Placeholder or "None"),
        value = normalizeValue(
            properties.value or properties.Value or properties.currentOption or properties.CurrentOption,
            multiSelect
        ),
        _isOpen = false,
        _optionFrames = {},
    }, Dropdown)
    -- Remember the full intent so a selection survives options that only load later (via
    -- Refresh), while self.value stays narrowed to options that currently exist.
    self._desiredValue = self.value
    self.value = intersectWithOptions(self.value, self.options)
    -- Register as a saveable control if flagged
    self.window:_registerControl(self)
    -- Outer wrapper: transparent, just holds the two cards and animates its height
    -- open <-> closed. It does not clip: a UIStroke is drawn outside the frame it belongs to,
    -- and both cards fill this exactly, so a clip here takes the border off both of them. The
    -- options card cant overflow it anyway, since its height is this one's less the header.
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 41),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    })
    -- Header card: the always-visible pill (icon + title + selected value + chevron)
    self.top = self.window:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 41),
        Position = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        ZIndex = 1,
        Parent = self.main,
    }, { BackgroundTransparency = "ElementTransparency" })
    -- the same stroke every other element gets. The panel below keeps the tinted one, so the
    -- card only stops matching its neighbours once it's actually open.
    self.stroke = self.window:StyleElementBody(self.top)
    self.hoverOverlay = self.window:CreateHoverOverlay(self.top)
    self.flashTarget = self.top -- main is a transparent wrapper, so the error-flash tints the pill
    self.container = self.window:Create("Frame", {
        BorderSizePixel = 0,
        Parent = self.top,
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 5,
    })
    self.containerLayout = self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animation
            ImageTransparency = 1, -- In = 0
            ZIndex = 5,
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        -- Configurables
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(150, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0
        ZIndex = 5,
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.selectedLabel = self.window:Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -41, 0.5, 0),
        Size = UDim2.fromOffset(168, 15),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextWrapped = true,
        -- Animation
        TextTransparency = 1, -- In = 0.5
        ZIndex = 5,
        Parent = self.top,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.chevron = self.window:Create("ImageLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Image = "rbxassetid://" .. tostring(chevronIcon),
        Rotation = 180,
        -- Animation
        ImageTransparency = 1, -- In = 0.5
        ZIndex = 5,
        Parent = self.top,
    }, { ImageColor3 = "ContentColor" })
    -- Covers only the header, so option clicks in the open panel below don't hit it.
    self.interact = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 41),
        Position = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
        Text = "",
        TextTransparency = 1,
        ZIndex = 10,
        AutoButtonColor = false,
        Parent = self.main,
    })
    -- Options card: a second (full-width) pill below the header, revealed as the wrapper
    -- grows. Anchored to the wrapper's bottom (top edge sits 6px under the header), and it
    -- clips its own contents: collapsed it is zero height, so the search bar and the list are
    -- cut off here while its own border still draws outside it, like every other element's.
    self.panel = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        Size = UDim2.new(1, 0, 1, -(headerHeight + headerGap)),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 1,
        BackgroundTransparency = 1, -- Open = ElementTransparency
        Parent = self.main,
    })
    self.panelStroke = self.window:StyleElementPanel(self.panel)
    -- The card stacks the search bar over the list. The search bar is always present in
    -- the layout (it just grows/shrinks), so the gap under it is stable; the list is a
    -- flex-fill item, so it takes whatever height is left and slides down as search grows.
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.panel,
    })
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, cardPaddingTop),
        PaddingBottom = UDim.new(0, cardPaddingBottom),
        Parent = self.panel,
    })
    self:_buildSearch()
    self:_buildActions()
    self.list = self.window:Create("ScrollingFrame", {
        Active = true,
        Size = UDim2.new(1, 0, 0, 0), -- height comes from the UIFlexItem below
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ScrollBarImageColor3 = Color3.fromRGB(240, 240, 240),
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 1, -- _syncScrollHint shows it while theres more below
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = 3,
        ZIndex = 1,
        Parent = self.panel,
    })
    self.window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Fill,
        Parent = self.list,
    })
    self.window:ConnectFor(self, self.list:GetPropertyChangedSignal("CanvasPosition"), function()
        self:_syncScrollHint()
    end)
    self.window:ConnectFor(self, self.list:GetPropertyChangedSignal("AbsoluteCanvasSize"), function()
        self:_syncScrollHint()
    end)
    -- the card opens on a tween, so the list is still its collapsed height when _open asks. Its
    -- window height is the other half of "is there more below", and without watching it the
    -- scrollbar stays hidden until something else happens to trigger a sync.
    self.window:ConnectFor(self, self.list:GetPropertyChangedSignal("AbsoluteWindowSize"), function()
        self:_syncScrollHint()
    end)
    self.listLayout = self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Parent = self.list,
    })
    -- top as well as bottom: the list clips, and a row's stroke is drawn outside it, so the
    -- first row lost its top border to the clip edge without this
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, listPadding),
        PaddingBottom = UDim.new(0, listPadding),
        Parent = self.list,
    })
    -- Said when a search matches nothing. Without it the card is a search box over an empty
    -- space, which reads as broken rather than as no matches.
    self.emptyLabel = self.window:Create("TextLabel", {
        Name = "Empty",
        Size = UDim2.new(1, -12, 0, optionHeight),
        BackgroundTransparency = 1,
        Text = locale.t("No matches"),
        TextSize = 14,
        TextTransparency = 0.55,
        Visible = false,
        LayoutOrder = 1,
        Parent = self.list,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    local function isOptionSelected(name)
        return table.find(self.value, name) ~= nil
    end
    local function renderOptionState(data, animate)
        local selected = isOptionSelected(data.name)
        local bgT = if self._isOpen then (selected and 0.9 or 0.95) else 1
        local titleT = if self._isOpen then (selected and 0 or 0.3) else 1
        -- Selected shows a bright check; unselected shows a faint dot
        local iconT = if self._isOpen then (selected and 0 or 0.7) else 1
        local strokeT = if self._isOpen then (selected and 0.85 or 0.93) else 1
        image.assign(data.checkIcon, "Image", if selected then checkIcon else dotIcon)
        if animate then
            local info = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
            variables.tweenService:Create(data.frame, info, { BackgroundTransparency = bgT }):Play()
            variables.tweenService:Create(data.title, info, { TextTransparency = titleT }):Play()
            variables.tweenService:Create(data.checkIcon, info, { ImageTransparency = iconT }):Play()
            variables.tweenService:Create(data.stroke, info, { Transparency = strokeT }):Play()
        else
            data.frame.BackgroundTransparency = bgT
            data.title.TextTransparency = titleT
            data.checkIcon.ImageTransparency = iconT
            data.stroke.Transparency = strokeT
        end
    end
    local function updateSelectedLabel()
        if self.multiSelect then
            local n = #self.value
            if n == 0 then
                self.selectedLabel.Text = self.placeholderText
            elseif n == 1 then
                self.selectedLabel.Text = self.value[1]
            else
                self.selectedLabel.Text = locale.resolve("Various")
            end
        else
            self.selectedLabel.Text = self.value[1] or self.placeholderText
        end
    end
    self._renderOptionState = renderOptionState
    self._updateSelectedLabel = updateSelectedLabel
    local function buildOption(optionName)
        local frame = self.window:Create("Frame", {
            Size = UDim2.new(1, -12, 0, optionHeight),
            BorderSizePixel = 0,
            -- set explicitly: the list sorts on LayoutOrder, and a reused row has to be able to
            -- take a new position without relying on the order it happened to be created in
            LayoutOrder = #self._optionFrames + 1,
            BackgroundTransparency = 1,
            Parent = self.list,
        }, { BackgroundColor3 = "DropdownHighlight" })
        -- Radius is driven by adjacency in _updateCorners (7 flat / 12 rounded)
        local corner = self.window:Create("UICorner", {
            CornerRadius = flatRadius,
            Parent = frame,
        })
        -- Subtle stroke, only shown on the selected option
        local optionStroke = self.window:Create("UIStroke", {
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 1, -- selected = 0.85
            Parent = frame,
        })
        local interact = self.window:Create("TextButton", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextTransparency = 1,
            ZIndex = 50,
            Parent = frame,
        })
        local container = self.window:Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(170, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 5,
            Parent = frame,
        })
        self.window:Create("UIListLayout", {
            Padding = UDim.new(0, 5),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = container,
        })
        local checkIcon = self.window:Create("ImageLabel", {
            Image = "rbxassetid://" .. tostring(checkIcon),
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ImageTransparency = 1,
            ZIndex = 5,
            Parent = container,
        }, { ImageColor3 = "ContentColor" })
        local title = self.window:Create("TextLabel", {
            Text = optionName,
            Size = UDim2.fromOffset(170, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            TextTransparency = 1,
            ZIndex = 5,
            Parent = container,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
        local data = {
            name = optionName,
            frame = frame,
            interact = interact,
            title = title,
            checkIcon = checkIcon,
            container = container,
            stroke = optionStroke,
            corner = corner,
            -- tracked per option so a rebuild tears them down with the frame
            connections = {},
        }
        table.insert(
            data.connections,
            self.window:ConnectFor(self, frame.MouseEnter, function()
                if not self._isOpen or not self.window:_interactive() then
                    return
                end
                if isOptionSelected(data.name) then
                    return
                end
                variables.tweenService
                    :Create(
                        frame,
                        TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { BackgroundTransparency = 0.9 }
                    )
                    :Play()
                variables.tweenService
                    :Create(
                        title,
                        TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { TextTransparency = 0.15 }
                    )
                    :Play()
            end)
        )
        table.insert(
            data.connections,
            self.window:ConnectFor(self, frame.MouseLeave, function()
                if not self._isOpen then
                    return
                end
                if isOptionSelected(data.name) then
                    return
                end
                variables.tweenService
                    :Create(
                        frame,
                        TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { BackgroundTransparency = 0.95 }
                    )
                    :Play()
                variables.tweenService
                    :Create(
                        title,
                        TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { TextTransparency = 0.3 }
                    )
                    :Play()
            end)
        )
        table.insert(
            data.connections,
            self.window:ConnectFor(self, interact.MouseButton1Click, function()
                -- options stay visible through the close tween; a click mid-fade must not land
                if not self._isOpen then
                    return
                end
                hapticEngine.click()
                local sel = isOptionSelected(data.name)
                if not self.multiSelect then
                    if sel then
                        self:_close()
                        return
                    end
                    table.clear(self.value)
                    table.insert(self.value, data.name)
                else
                    if sel then
                        local idx = table.find(self.value, data.name)
                        if idx then
                            table.remove(self.value, idx)
                        end
                    else
                        table.insert(self.value, data.name)
                    end
                end
                -- the visible selection is now the player's intent; a later Refresh must build
                -- on this, not revert to whatever was restored before they touched it
                self._desiredValue = table.clone(self.value)
                for _, d in self._optionFrames do
                    renderOptionState(d, true)
                end
                updateSelectedLabel()
                local position = table.find(self.options, optionName)
                self.window:_siaUsed(
                    self,
                    "pick",
                    if position and #self.options > 1 then (position - 1) / (#self.options - 1) else 0
                )
                valueEvents.changed(self)
                self.window:_runGuarded(self, self.callback, self:_callbackValue())
                self.window:_persist(self)
                if not self.multiSelect then
                    task.wait(0.1)
                    self:_close()
                end
            end)
        )
        return data
    end
    self._buildOption = buildOption
    self:_ensureRows()
    updateSelectedLabel()
    self:_updateCorners()
    -- Function
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        hapticEngine.click()
        if self._isOpen then
            self:_close()
        else
            self:_open()
        end
    end)
    -- Hover feedback: overlay, title and stroke, the same lift Window:_wireElementHover gives
    -- every other element, colour included.
    self.window:ConnectFor(self, self.main.MouseEnter, function()
        if self._isOpen or not self.window:_interactive() then
            return
        end
        variables.tweenService
            :Create(self.title, hoverTween, { TextColor3 = self.window.theme.ElementTextHoverColor })
            :Play()
        variables.tweenService:Create(self.hoverOverlay, hoverTween, { BackgroundTransparency = 0.97 }):Play()
        variables.tweenService
            :Create(self.stroke, hoverTween, {
                Transparency = self.window.theme.ElementStrokeHoverTransparency,
                Color = self.window.theme.ElementStrokeHover,
            })
            :Play()
    end)
    self.window:ConnectFor(self, self.main.MouseLeave, function()
        variables.tweenService:Create(self.title, hoverTween, { TextColor3 = self.window.theme.ContentColor }):Play()
        variables.tweenService:Create(self.hoverOverlay, hoverTween, { BackgroundTransparency = 1 }):Play()
        variables.tweenService
            :Create(self.stroke, hoverTween, {
                Transparency = self.window.theme.ElementStrokeTransparency,
                Color = self.window.theme.ElementStroke,
            })
            :Play()
    end)
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    return self
end
-- Search bar: collapsed it's just the icon (centred, no bar); tapping expands it into a
-- full field. It's always in the card's layout - only its height/fills animate - so the
-- list below just flexes down as it grows.
-- what the dev's callback receives. multiSelect hands out a copy: the live table is our
-- selection state, and a dev who keeps or mutates it would corrupt the dropdown.
function Dropdown:_callbackValue()
    if self.multiSelect then
        return table.clone(self.value)
    end
    return self.value[1]
end
function Dropdown:_buildSearch()
    self._searchOpen = false
    self.searchbar = self.window:Create("Frame", {
        Name = "Search",
        Size = UDim2.new(1, -12, 0, searchCollapsedHeight),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- expanded = 0.92
        LayoutOrder = 1,
        ClipsDescendants = false,
        ZIndex = 1,
        Parent = self.panel,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 12),
        Parent = self.searchbar,
    })
    self.searchStroke = self.window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- expanded = 0.86
        Parent = self.searchbar,
    })
    self.searchShadow = self.window:CreateGlow(self.searchbar, Color3.fromRGB(255, 255, 255), 20, 1) -- expanded = 0.92
    -- Full-bar tap target: expands the bar while it's collapsed. Kept above the option
    -- hit-targets (ZIndex 50) so taps here never bleed through to an option under them.
    self.searchToggle = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextTransparency = 1,
        ZIndex = 51,
        Parent = self.searchbar,
    })
    self.searchInput = self.window:Create("TextBox", {
        Text = "",
        PlaceholderText = locale.t("Search..."),
        Size = UDim2.new(1, -58, 0, 16),
        Position = UDim2.new(0, 44, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        TextEditable = false, -- enabled on expand
        Interactable = false, -- collapsed: let taps fall through to the toggle
        ZIndex = 52,
        TextTransparency = 1, -- expanded = 0.3
        Parent = self.searchbar,
    }, { TextColor3 = "ContentColor", FontFace = "Font", PlaceholderColor3 = "PlaceholderColor" })
    self.searchIcon = self.window:Create("ImageButton", {
        Image = "rbxassetid://" .. tostring(searchIconAsset),
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0, 24, 0.5, 0), -- left-aligned (centre at x=24, edge at 14)
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
        AutoButtonColor = false,
        ZIndex = 53,
        ImageTransparency = 1, -- In = 0.5
        Parent = self.searchbar,
    }, { ImageColor3 = "ContentColor" })
    self.window:ConnectFor(self, self.searchToggle.MouseButton1Click, function()
        if not self._searchOpen then
            self:_expandSearch()
        end
    end)
    self.window:ConnectFor(self, self.searchIcon.MouseButton1Click, function()
        if self._searchOpen then
            self:_collapseSearch()
        else
            self:_expandSearch()
        end
    end)
    self.window:ConnectFor(self, self.searchInput:GetPropertyChangedSignal("Text"), function()
        self:_applyFilter(self.searchInput.Text)
    end)
    self.window:ConnectFor(self, self.searchInput.FocusLost, function()
        if self.searchInput.Text == "" then
            self:_collapseSearch()
        end
    end)
end
function Dropdown:_expandSearch()
    if self._searchOpen then
        return
    end
    self._searchOpen = true
    self.searchInput.TextEditable = true
    self.searchInput.Interactable = true
    variables.tweenService
        :Create(
            self.searchbar,
            searchTween,
            { Size = UDim2.new(1, -12, 0, searchExpandedHeight), BackgroundTransparency = 0.92 }
        )
        :Play()
    variables.tweenService:Create(self.searchStroke, searchTween, { Transparency = 0.86 }):Play()
    variables.tweenService:Create(self.searchShadow, searchTween, { Transparency = 0.92 }):Play()
    variables.tweenService:Create(self.searchInput, searchTween, { TextTransparency = 0.3 }):Play()
    self:_resizeToOptions() -- the bar is taller now, so the card owes it the difference
    self.searchInput:CaptureFocus()
end
function Dropdown:_collapseSearch()
    if not self._searchOpen then
        return
    end
    self._searchOpen = false
    self.searchInput.TextEditable = false
    self.searchInput.Interactable = false
    self.searchInput:ReleaseFocus()
    self.searchInput.Text = "" -- fires the filter, showing everything again
    variables.tweenService
        :Create(
            self.searchbar,
            searchTween,
            { Size = UDim2.new(1, -12, 0, searchCollapsedHeight), BackgroundTransparency = 1 }
        )
        :Play()
    variables.tweenService:Create(self.searchStroke, searchTween, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.searchShadow, searchTween, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.searchInput, searchTween, { TextTransparency = 1 }):Play()
    self:_resizeToOptions()
end
local function matches(name, query)
    return query == "" or string.find(string.lower(name), query, 1, true) ~= nil
end
function Dropdown:_applyFilter(query)
    query = string.lower(query or "")
    self._filter = query
    if #self._optionFrames == 0 and not self._isOpen then
        self.emptyLabel.Visible = query ~= "" and #self:_visibleOptions() == 0
        return
    end
    local shown = 0
    for _, data in self._optionFrames do
        local visible = matches(data.name, query)
        data.frame.Visible = visible
        if visible then
            shown += 1
        end
    end
    -- only a search that found nothing gets told so. A dropdown built with no options, or one
    -- emptied by Refresh, is a list waiting to be filled rather than a failed search.
    self.emptyLabel.Visible = shown == 0 and query ~= ""
    self:_updateCorners()
    self:_resizeToOptions()
    self:_syncScrollHint()
end
-- Show the scrollbar only while there is list left to reach. Measured rather than assumed: a
-- filter can take a list that was scrolling down to two rows that arent.
function Dropdown:_syncScrollHint()
    -- a list that has not been laid out yet has nothing to measure, and nothing to hide either
    local canvasSize, windowSize, at =
        self.list.AbsoluteCanvasSize, self.list.AbsoluteWindowSize, self.list.CanvasPosition
    if not canvasSize or not windowSize or not at then
        return
    end
    local more = self._isOpen and windowSize.Y > 0 and canvasSize.Y - (at.Y + windowSize.Y) > 1
    variables.tweenService
        :Create(self.list, hintTween, { ScrollBarImageTransparency = if more then scrollbarShown else 1 })
        :Play()
end
-- Every option the search is currently letting through, which is what a bulk action applies to:
-- selecting all of a filtered list should not quietly take the ones it is hiding as well.
function Dropdown:_visibleOptions(): { string }
    local names = {}
    for _, name in self.options do
        if matches(name, self._filter or "") then
            table.insert(names, name)
        end
    end
    return names
end
function Dropdown:_buildActions()
    if not self.multiSelect then
        return -- one choice at a time has nothing to select all of
    end
    self.actions = self.window:Create("Frame", {
        Name = "Actions",
        Size = UDim2.new(1, -12, 0, actionsHeight),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Parent = self.panel,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 12),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.actions,
    })
    local function action(label: string, order: number, apply: () -> ())
        local button = self.window:Create("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, actionsHeight),
            BackgroundTransparency = 1,
            Text = locale.t(label),
            TextSize = 13,
            TextTransparency = 0.45, -- hovered = 0.15
            LayoutOrder = order,
            Parent = self.actions,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
        self.window:ConnectFor(self, button.MouseEnter, function()
            variables.tweenService:Create(button, hintTween, { TextTransparency = 0.15 }):Play()
        end)
        self.window:ConnectFor(self, button.MouseLeave, function()
            variables.tweenService:Create(button, hintTween, { TextTransparency = 0.45 }):Play()
        end)
        self.window:ConnectFor(self, button.MouseButton1Click, function()
            apply()
            self:_afterBulkChange()
        end)
        return button
    end
    -- Both act on what the search is showing and leave the rest of the selection alone. Taking
    -- the visible list wholesale would drop every hidden pick, so a filter would quietly unselect
    -- what it was hiding, which is worse than not being able to select at all.
    action("Select all", 1, function()
        local shown = self:_visibleOptions()
        for _, name in shown do
            if not table.find(self.value, name) then
                table.insert(self.value, name)
            end
        end
    end)
    action("Clear", 2, function()
        local shown = self:_visibleOptions()
        for index = #self.value, 1, -1 do
            if table.find(shown, self.value[index]) then
                table.remove(self.value, index)
            end
        end
    end)
end
-- The tail every bulk action shares: repaint the rows, say what is selected, tell the dev, save.
function Dropdown:_afterBulkChange()
    -- the selection the player just made is the intent now, the same as a click on a row. Without
    -- this a later Refresh rebuilds from the old intent and undoes the whole bulk change.
    self._desiredValue = table.clone(self.value)
    for _, data in self._optionFrames do
        self._renderOptionState(data, true)
    end
    self:_updateSelectedLabel()
    self:_updateCorners()
    valueEvents.changed(self)
    self.window:_runGuarded(self, self.callback, self:_callbackValue())
    self.window:_persist(self)
    hapticEngine.click()
end
-- match the panel to whats visible. only while open: closed height is the header alone.
function Dropdown:_resizeToOptions()
    if not self._isOpen then
        return
    end
    variables.tweenService:Create(self.main, searchTween, { Size = UDim2.new(1, -20, 0, self:_openHeight()) }):Play()
end
-- Per-corner rounding: an option's top corners round off only when nothing sits above it,
-- and its bottom corners only when nothing sits below - so a run of options reads as one
-- grouped block with rounded outer edges and sharp seams (a lone option is fully rounded).
-- Runs over the currently VISIBLE options, so it re-groups correctly while searching.
function Dropdown:_updateCorners()
    local visible = {}
    for _, data in self._optionFrames do
        if data.frame.Visible then
            table.insert(visible, data)
        end
    end
    for i, data in visible do
        local topR = if i == 1 then roundRadius else flatRadius
        local botR = if i == #visible then roundRadius else flatRadius
        data.corner.TopLeftRadius = topR
        data.corner.TopRightRadius = topR
        data.corner.BottomLeftRadius = botR
        data.corner.BottomRightRadius = botR
    end
end
local function listHeight(count: number): number
    return count * optionHeight + math.max(0, count - 1) * optionGap + listPadding * 2
end
-- How many rows a given slice of list fits, at least one: a card with no room to show an
-- option is not a dropdown.
local function rowsThatFit(space: number): number
    return math.max(math.floor((space - listPadding * 2 + optionGap) / (optionHeight + optionGap)), 1)
end
-- The height the page can show. The window keeps its own size current with the screen, the
-- elements frame is that less the chrome above it, and the tab page fills it - so this is the
-- page's height without waiting on a layout pass to measure one.
function Dropdown:_pageHeight(): number
    local size = self.window.size
    return windowSizing.pageHeight(size and size.Y.Offset, self.window.layout.mode)
end
-- Open height sized to the options on screen (header + search + paddings + rows), so a search
-- filter or an Add/Remove while open grows and shrinks the card to fit. Capped at whichever
-- comes first: four rows, or what the page can actually show - a card taller than the page it
-- sits on cant be scrolled into view, it just runs off both ends.
function Dropdown:_openHeight()
    local n = 0
    for _, data in self._optionFrames do
        if data.frame.Visible then
            n += 1
        end
    end
    -- the search bar grows when it takes focus, so the card owes it the difference. Without
    -- that the list is pushed down and its last row goes over the card's own edge.
    local searchHeight = if self._searchOpen then searchExpandedHeight else searchCollapsedHeight
    local overhead = headerHeight
        + headerGap
        + cardPadding
        + searchHeight
        + optionGap
        + (if self.actions then actionsHeight + optionGap else 0)
    local available = self:_pageHeight()
    -- a search that matches nothing still has a line to say so, so one row is the floor
    local rows = math.min(math.max(n, 1), maxVisibleOptions, rowsThatFit(available - overhead))
    return math.min(overhead + listHeight(rows), available)
end
-- Once opened, keep the rows for subsequent opens and Refresh. Before that,
-- a list populated by Add or Refresh gets the same limit as an initial list.
function Dropdown:_ensureRows()
    if not self._hasOpened and #self.options > eagerOptionLimit then
        if #self._optionFrames > 0 then
            self:_destroyOptionsFrom(1)
        end
        return
    end
    for index = #self._optionFrames + 1, #self.options do
        table.insert(self._optionFrames, self._buildOption(self.options[index]))
    end
end
function Dropdown:_open()
    if self._isOpen then
        return
    end
    self._hasOpened = true
    if #self._optionFrames < #self.options then
        self:_ensureRows()
        self:_applyFilter(self._filter)
    end
    self._isOpen = true
    if self._outsideClickConn then
        self.window:Disconnect(self._outsideClickConn)
    end
    self._outsideClickConn = self.window:Connect(variables.userInputService.InputBegan, function(input)
        if
            input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch
        then
            return
        end
        local pos = input.Position
        local mainPos = self.main.AbsolutePosition
        local mainSize = self.main.AbsoluteSize
        if
            pos.X < mainPos.X
            or pos.X > mainPos.X + mainSize.X
            or pos.Y < mainPos.Y
            or pos.Y > mainPos.Y + mainSize.Y
        then
            self:_close()
        end
    end)
    variables.tweenService
        :Create(
            self.main,
            TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Size = UDim2.new(1, -20, 0, self:_openHeight()) }
        )
        :Play()
    variables.tweenService
        :Create(
            self.chevron,
            TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Rotation = 0 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.panel,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { BackgroundTransparency = self.window.theme.ElementTransparency or 0 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.panelStroke,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Transparency = self.window.theme.ElementStrokeTransparency }
        )
        :Play()
    variables.tweenService
        :Create(
            self.searchIcon,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { ImageTransparency = 0.5 }
        )
        :Play()
    for _, data in self._optionFrames do
        self._renderOptionState(data, true)
    end
    self:_syncScrollHint()
    self:_bringIntoView()
end
-- A card low down a page opens into whatever is below the fold, and the options it just showed
-- are off screen. Rather than flip it above the header, which only moves the problem to the top
-- edge, the page comes to it: scroll just far enough that the open card ends inside the view.
function Dropdown:_bringIntoView()
    local page = self.tab and self.tab.tabPage
    if not page then
        return
    end
    -- a page that has not been laid out has no view to fit anything into yet
    local view, at, pageAt, cardAt =
        page.AbsoluteWindowSize, page.CanvasPosition, page.AbsolutePosition, self.main.AbsolutePosition
    if not view or not at or not pageAt or not cardAt or view.Y <= 0 then
        return
    end
    -- measured against the canvas, not the screen, so it does not matter where the window is
    local top = cardAt.Y - pageAt.Y + at.Y
    local bottom = top + self:_openHeight()
    local overflow = bottom - (at.Y + view.Y)
    if overflow <= 0 then
        return -- it already ends inside the view
    end
    -- never past the card's own top. The open height is capped to the page (_openHeight), so
    -- the card always fits once it's scrolled to, and this only ever trims the 8px of room.
    local target = math.min(at.Y + overflow + 8, top)
    variables.tweenService
        :Create(page, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            CanvasPosition = Vector2.new(at.X, target),
        })
        :Play()
end
function Dropdown:_close()
    if not self._isOpen then
        return
    end
    self._isOpen = false
    if self._outsideClickConn then
        self.window:Disconnect(self._outsideClickConn)
        self._outsideClickConn = nil
    end
    self:_collapseSearch()
    self:_syncScrollHint()
    variables.tweenService
        :Create(
            self.chevron,
            TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Rotation = 180 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.panel,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.panelStroke,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Transparency = 1 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.searchIcon,
            TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { ImageTransparency = 1 }
        )
        :Play()
    for _, data in self._optionFrames do
        self._renderOptionState(data, true)
    end
    variables.tweenService
        :Create(
            self.main,
            TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Size = UDim2.new(1, -20, 0, 41) }
        )
        :Play()
end
-- tear an option down through the window registries, so rebuild churn doesnt leak tracked
-- instances (which would slow ChangeTheme forever) or dead connections
function Dropdown:_destroyOption(data)
    if data.connections then
        for _, connection in data.connections do
            local idx = table.find(self.connections, connection)
            if idx then
                table.remove(self.connections, idx)
            end
            self.window:Disconnect(connection)
        end
        data.connections = nil
    end
    self.window:DestroySubtree(data.frame)
end
-- re-derive the visible selection from the full intent: an option that loads now (or
-- comes back) re-selects, one that's genuinely gone drops out. self.value only ever holds
-- real options, so the saved config never carries a stale selection across sessions.
function Dropdown:_deriveSelection()
    local previous = self.value
    self.value = intersectWithOptions(self._desiredValue or self.value, self.options)
    return not sameSelection(self.value, previous)
end
-- Put every row's LayoutOrder back in step with its index. Removing from the middle leaves
-- gaps, and a later Add takes its order from the row count, so without this a new option can
-- land in a gap rather than at the end.
function Dropdown:_reindexOptions()
    for index, data in self._optionFrames do
        data.frame.LayoutOrder = index
    end
end
-- Point an existing row at a different option. Everything that reads the option reads
-- data.name, so this is the whole of it; the row keeps its instances and its connections.
function Dropdown:_rebindOption(data, name, index)
    data.name = name
    data.title.Text = name
    data.frame.LayoutOrder = index
end
-- Tear down every row from `first` on, in one pass. One at a time means re-walking the
-- window's whole instance list per row, which is what makes a big shrink expensive.
function Dropdown:_destroyOptionsFrom(first)
    local roots, connections = {}, {}
    for index = #self._optionFrames, first, -1 do
        local data = self._optionFrames[index]
        table.insert(roots, data.frame)
        if data.connections then
            table.move(data.connections, 1, #data.connections, #connections + 1, connections)
            data.connections = nil
        end
        self._optionFrames[index] = nil
    end
    self.window:DisconnectMany(self, connections)
    self.window:DestroySubtrees(roots)
end
function Dropdown:Refresh(newOptions)
    self.options = dedupStrings(newOptions or {})
    local selectionChanged = self:_deriveSelection()
    -- Rows are reused rather than torn down and rebuilt. Rebuilding a long list is the
    -- expensive part by a wide margin, and it is pure waste when the row that would be
    -- destroyed is identical to the one about to take its place.
    local existing = #self._optionFrames
    local wanted = #self.options
    for index = 1, math.min(existing, wanted) do
        self:_rebindOption(self._optionFrames[index], self.options[index], index)
    end
    if wanted < existing then
        self:_destroyOptionsFrom(wanted + 1)
    else
        self:_ensureRows()
    end
    -- every row, reused or new: its selection may have moved, and a reused one may have been
    -- left mid-hover. Closed paints exactly what a freshly built row starts at, so this is
    -- right either way round.
    for _, data in self._optionFrames do
        self._renderOptionState(data, false)
    end
    self._updateSelectedLabel()
    -- reconcile with any active search (also refreshes corners); empty query shows all
    self:_applyFilter(if self._searchOpen then self.searchInput.Text else self._filter)
    -- the visible selection changed (options arrived or dropped): tell the dev and save it
    if selectionChanged then
        valueEvents.changed(self)
        self.window:_runGuarded(self, self.callback, self:_callbackValue())
        self.window:_persist(self)
    end
end
function Dropdown:Add(option)
    if typeof(option) ~= "string" or option == "" then
        return
    end
    if table.find(self.options, option) then
        return
    end
    table.insert(self.options, option)
    self:_ensureRows()
    -- the new option may satisfy pending intent from an earlier Set or config load
    local selectionChanged = self:_deriveSelection()
    if self._isOpen then
        self._renderOptionState(self._optionFrames[#self.options], true)
    end
    -- reconcile with any active search rather than showing an option the query excludes,
    -- and resize for the new row (also refreshes corners)
    self:_applyFilter(if self._searchOpen then self.searchInput.Text else self._filter)
    -- the visible selection changed (the pending option arrived): tell the dev and save it
    if selectionChanged then
        self._updateSelectedLabel()
        valueEvents.changed(self)
        self.window:_runGuarded(self, self.callback, self:_callbackValue())
        self.window:_persist(self)
    end
end
function Dropdown:Remove(option)
    local idx = table.find(self.options, option)
    if not idx then
        return
    end
    table.remove(self.options, idx)
    for i, data in self._optionFrames do
        if data.name == option then
            self:_destroyOption(data)
            table.remove(self._optionFrames, i)
            self:_reindexOptions()
            break
        end
    end
    -- drop the removed option from the pending intent too, but leave intent for options
    -- that just aren't present right now so they can still restore later
    if self._desiredValue then
        local desiredIdx = table.find(self._desiredValue, option)
        if desiredIdx then
            table.remove(self._desiredValue, desiredIdx)
        end
    end
    local valueIdx = table.find(self.value, option)
    if valueIdx then
        table.remove(self.value, valueIdx)
        self._updateSelectedLabel()
        -- removing a selected option changes the selection; surface and save that
        valueEvents.changed(self)
        self.window:_runGuarded(self, self.callback, self:_callbackValue())
        self.window:_persist(self)
    end
    -- one row shorter; resize and re-corner around whats left
    self:_applyFilter(if self._searchOpen then self.searchInput.Text else self._filter)
end
function Dropdown:Set(value, skipCallback)
    local newValue = normalizeValue(value, self.multiSelect)
    -- keep the full request so options that arrive later can restore it (see Refresh)
    self._desiredValue = newValue
    self.value = intersectWithOptions(newValue, self.options)
    for _, data in self._optionFrames do
        self._renderOptionState(data, true)
    end
    self._updateSelectedLabel()
    valueEvents.changed(self, skipCallback)
    if not skipCallback then
        self.window:_runGuarded(self, self.callback, self:_callbackValue())
        self.window:_persist(self) -- skipCallback means apply quietly, so dont autosave either
    end
end
function Dropdown:_setShown(shown, animate)
    -- Custom reveal: main is a transparent wrapper, so reveal the header card (self.top)
    -- rather than main. The options card fades in on open, not here.
    local w = self.window
    w:_reveal(self.stroke, { Transparency = if shown then w.theme.ElementStrokeTransparency else 1 }, animate)
    w:_reveal(self.title, { TextTransparency = if shown then 0 else 1 }, animate)
    w:_reveal(self.top, { BackgroundTransparency = if shown then (w.theme.ElementTransparency or 0) else 1 }, animate)
    if self.iconLabel then
        w:_reveal(self.iconLabel, { ImageTransparency = if shown then 0 else 1 }, animate)
    end
    if self.descriptor then
        w:_reveal(self.descriptor.titleLabel, { TextTransparency = if shown then 0.7 else 1 }, animate)
    end
    w:_reveal(self.selectedLabel, { TextTransparency = if shown then 0.5 else 1 }, animate)
    w:_reveal(self.chevron, { ImageTransparency = if shown then 0.5 else 1 }, animate)
    -- if the window hides while we're open, collapse so we dont reopen mid-air
    if not shown and self._isOpen then
        self:_close()
    end
end
function Dropdown:MoveTo(index)
    self.tab:_moveElement(self, index)
end
function Dropdown:MoveToTop()
    self.tab:_moveElement(self, 1)
end
function Dropdown:MoveToBottom()
    self.tab:_moveElement(self, #self.tab.elements)
end
function Dropdown:MoveUp()
    local idx = table.find(self.tab.elements, self)
    if idx then
        self.tab:_moveElement(self, idx - 1)
    end
end
function Dropdown:MoveDown()
    local idx = table.find(self.tab.elements, self)
    if idx then
        self.tab:_moveElement(self, idx + 1)
    end
end
lockable(Dropdown)
return Dropdown
end
__ensureNode("Rayfield/components/element")
__factories["Rayfield/components/element"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local utility = script.Parent.Parent.utility
local events = require(utility.valueEvents)
local image = require(utility.image)
local assignOrder = require(utility.ordering)
local search = require(script.Parent.search)
local Descriptor = require(script.Parent.descriptor)
local element = {}
local function settle(host)
    if host._folding then
        host._folding:_finishFold()
    end
end
local function refresh(control, folded)
    control._folded = folded
    local visible = not folded and control._visible ~= false and control._conditionVisible ~= false
    control._effectiveVisible = visible
    control.main.Visible = visible and control._customShown ~= false
    if control.descriptor then
        control.descriptor.main.Visible = visible
    end
end
-- Membership follows the current order, including after moves and section removal.
function element.refreshVisibility(host)
    settle(host)
    local folded = false
    for _, child in host.elements do
        if child.__type == "Section" then
            refresh(child, false)
            folded = child.collapsed == true
        else
            refresh(child, folded)
        end
    end
    host._foldedTail = folded
    search.refresh(host.window)
end
local function setVisible(self, visible)
    settle(self.tab)
    self._visible = visible
    refresh(self, self._folded)
    search.refresh(self.window)
end
local function setEnabled(self, enabled)
    self._enabled = enabled
    self.window:_setElementLocked(
        self,
        self._manualLock or enabled == false or self._conditionEnabled == false,
        self._lockReason
    )
end
local function bind(control, condition, field)
    if condition == nil then
        return
    end
    local source = condition.source or condition
    local function update()
        local result = source.value
        if source.__type == "Dropdown" then
            result = if source.multiSelect then table.clone(result) else result[1]
        end
        if condition.test then
            local ok, value = pcall(condition.test, result)
            result = ok and value
        end
        control[field] = not not result
        if field == "_conditionEnabled" then
            setEnabled(control, control._enabled)
        else
            setVisible(control, control._visible)
        end
    end
    control._dependencies = control._dependencies or {}
    table.insert(control._dependencies, events.observe(source, update))
    update()
end
local function remeasure(self)
    if self.tab.compact and self._minWidth then
        self.tab:_wrapChild(self)
    end
end
local function setName(self, name)
    if self.SetTitle then
        self:SetTitle(name)
    else
        self.name = name
        if self.title then
            self.window:_bindLocale(self.title, "Text", name)
        end
    end
    remeasure(self)
    search.refresh(self.window)
end
local function setIcon(self, icon)
    self.icon = icon
    if not self.title then
        return
    end
    if not self.iconLabel and icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(16, 16),
            LayoutOrder = self.title.LayoutOrder - 1,
            ImageTransparency = if self.window.hidden then 1 elseif self.__type == "Section" then 0.65 else 0,
            Parent = self.title.Parent,
        }, { ImageColor3 = "ContentColor" })
    end
    if self.iconLabel then
        self.iconLabel.Visible = icon ~= nil
        image.assign(self.iconLabel, "Image", icon or "")
    end
    if self.__type == "Text" then
        self.title.Size = UDim2.new(1, if icon then -22 else 0, 0, 0)
        self:_applyPresence()
    end
    remeasure(self)
end
local function setDescription(self, text)
    settle(self.tab)
    self.description = text
    local w = self.window
    search.refresh(w)
    if self.tab.compact or self.minimal then
        return
    end
    if not text or text == "" then
        if self.descriptor then
            w:DestroySubtree(self.descriptor.main)
            self.descriptor = nil
        end
        return
    end
    if not self.descriptor then
        self.descriptor = Descriptor.new(self.tab, { description = text })
        self.descriptor.main.Parent = self.main.Parent
        self.descriptor.main.LayoutOrder = self.main.LayoutOrder + 1
        self.descriptor.main.Visible = self.main.Visible
        self.descriptor.titleLabel.TextTransparency = if w.hidden then 1 else 0.7
    end
    self.descriptor.description = text
    if self.locked then
        w:_setElementLocked(self, true, self._lockReason or "This element is locked.")
    else
        w:_bindLocale(self.descriptor.titleLabel, "Text", text)
    end
end
function element.teardown(window, elements)
    for _, child in elements do
        if child._destroyed then
            continue
        end
        if child._fold then
            child:_finishFold()
        end
        child._destroyed = true
        if child.__type == "Group" then
            element.teardown(window, child.elements)
            table.clear(child.elements)
        else
            window:_unregisterControl(child)
        end
        if child._stopSweep then
            child:_stopSweep()
        end
        if child._cleanup then
            local ok, err = pcall(child._cleanup)
            if not ok then
                warn(err)
            end
            child._cleanup = nil
        end
        for _, connection in child._dependencies or {} do
            connection:Disconnect()
        end
        events.detach(child)
        child._holdPress = nil
        if child.connections then
            for _, connection in child.connections do
                window:Disconnect(connection)
            end
            child.connections = nil
        end
        if child._dragConnection then
            child._dragConnection:Disconnect()
            child._dragConnection = nil
        end
        if window._recordingKeybind == child then
            window._recordingKeybind = nil
        end
        if child._outsideClickConn then
            window:Disconnect(child._outsideClickConn)
            child._outsideClickConn = nil
        end
    end
end
local function destroy(self)
    if self._destroyed then
        return
    end
    local host, window = self.tab, self.window
    local index = table.find(host.elements, self)
    if not index then
        return
    end
    if window._searching then
        search.close(window)
    end
    settle(host)
    table.remove(host.elements, index)
    element.teardown(window, { self })
    if self.descriptor then
        window:DestroySubtree(self.descriptor.main)
    end
    window:DestroySubtree(self.main)
    for i = index, #host.elements do
        assignOrder(host.elements[i], i * 10)
    end
    if host._reflowRow then
        host:_reflowRow()
    end
    host:_refreshVisibility()
end
function element.attach(control, props)
    settle(control.tab)
    props = if type(props) == "table" then props else {}
    control.aliases = props.aliases or props.Aliases
    control.Destroy = destroy
    control.SetVisible = setVisible
    if control.title or control.__type == "Slider" then
        control.SetName = setName
        control.SetIcon = setIcon
    end
    if control.Lock or control.__type == "Statistic" or control.__type == "Progress" or control.__type == "Console" then
        control.SetDescription = setDescription
    end
    events.attach(control)
    local host = control.tab
    if control.__type == "Section" then
        host._foldedTail = control.collapsed == true
    end
    if host._foldedTail and control.__type ~= "Section" then
        refresh(control, true)
    end
    bind(control, props.visibleWhen, "_conditionVisible")
    if control.Lock then
        control.SetEnabled = setEnabled
        local locked = props.locked or props.Locked
        if locked then
            control:Lock(if type(locked) == "string" then locked else nil)
        end
        bind(control, props.enabledWhen, "_conditionEnabled")
    end
end
return element
end
__ensureNode("Rayfield/components/group")
__factories["Rayfield/components/group"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Group = {}
Group.__index = Group
Group.__type = "Group"
-- A layout container. Lays its children along one axis and nests, so a row of columns
-- gives you a grid. A row wraps when it runs out of width instead of shrinking forever.
-- Mimics the Tab fields components read (window, tabPage, elements, compact, direction,
-- _moveElement) so the exact same element code builds inside it, and flags still register
-- on window.controls through the nesting.
--
-- row    -> children build compact and share the width, wrapping to new rows as needed
-- column -> children build full width, stacked top to bottom, and also take the full-only
--           elements (dropdown, section, text, divider)
-- The public API calls these "row"/"column"; "horizontal"/"vertical" work too.
local moveable = require(script.Parent.Parent.utility.moveable)
local log = require(script.Parent.Parent.utility.log)
local assignOrder = require(script.Parent.Parent.utility.ordering)
local lifecycle = require(script.Parent.element)
Group._refreshVisibility = lifecycle.refreshVisibility
local elementPadding = 8
-- these render fine side by side in a row: the compact builds (button/toggle/stat) and
-- the slider (it reflows to its narrow layout). dropdown/section/text/divider stay full-only.
local compactCapable = {
    button = true,
    toggle = true,
    stat = true,
    slider = true,
}
function Group.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local dir = string.lower(properties.direction or properties.Direction or "row")
    local vertical = dir == "column" or dir == "vertical"
    local horizontal = not vertical
    local direction = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"), -- host: a Tab or a parent Group
        window = tab.window,
        direction = direction,
        compact = horizontal, -- row children pack side by side
        forgetState = tab.forgetState, -- inherit the host's config-persistence stance
        elements = {},
    }, Group)
    -- if our host is a row we're a column, so we hand our width to its flex
    local nestedInRow = tab.direction == Enum.FillDirection.Horizontal
    self.main = self.window:Create("Frame", {
        Name = "Group",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        -- row matches a normal element's inset (1,-20). column is full width so its
        -- full-build children (1,-20) line up with the rest of the tab.
        Size = if horizontal then UDim2.new(1, -20, 0, 0) else UDim2.new(1, 0, 0, 0),
        Parent = self.tab.tabPage,
    })
    if nestedInRow then
        -- let the parent row divide its width between columns
        self.main.Size = UDim2.new(0, 0, 0, 0)
        self.window:Create("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Fill,
            Parent = self.main,
        })
    end
    -- children parent here
    self.tabPage = self.main
    self.layout = self.window:Create("UIListLayout", {
        FillDirection = direction,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, elementPadding),
        VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
        HorizontalAlignment = if horizontal then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Center,
        Parent = self.main,
    })
    return self
end
function Group:_add(componentName, properties)
    if self.compact and not compactCapable[componentName] then
        log.warn(
            `Rayfield: a row only holds compact elements (button/toggle/stat/slider), ignoring '{componentName}'. Use a column for it.`
        )
        return nil
    end
    local element = require(script.Parent[componentName]).new(self, properties)
    table.insert(self.elements, element)
    assignOrder(element, #self.elements * 10)
    lifecycle.attach(element, properties)
    self.window:_restoreLate(element)
    if self.compact then
        self:_wrapChild(element)
    end
    self:_reflowRow() -- a leaf landing in a row of columns has to widen the gap back out
    -- same as Tab:_register: elements added after Window:Show must be revealed here
    -- or they stay fully transparent
    if not self.window.hidden then
        element:_setShown(true, true)
    end
    return element
end
-- Padding is one property for the whole row, so it has to suit whatever the row ends up
-- holding. Columns carry their own 10px side margin (the 1,-20), so where two meet the gutter
-- is 10+10=20, twice the 10px outer margin - pull them together by one margin's worth to match.
-- Leaves carry no margin, so the same pull would just overlap them: a row holding any leaf
-- keeps the leaf gap and lets the columns sit a touch wider apart.
function Group:_reflowRow()
    if self.direction ~= Enum.FillDirection.Horizontal then
        return
    end
    local onlyGroups = #self.elements > 0
    for _, element in self.elements do
        if element.__type ~= "Group" then
            onlyGroups = false
            break
        end
    end
    self.layout.Padding = if onlyGroups then UDim.new(0, -10) else UDim.new(0, elementPadding)
end
-- A row wraps instead of shrinking forever. Each child is frozen to the width it actually
-- needs (element:_minWidth counts its icon, text, control + padding), so the row breaks on
-- real bounds, and HorizontalFlex grows each row's items to fill it.
function Group:_wrapChild(element)
    self.layout.Wraps = true
    self.layout.HorizontalFlex = Enum.UIFlexAlignment.Fill
    -- tells a width-owning element (the slider) that we drive its width now, so its own
    -- reflow stops fighting us. plain compact elements ignore the flag.
    element._widthManaged = true
    local minWidth = if element._minWidth then element:_minWidth() else 0
    if minWidth > 0 then
        element.main.AutomaticSize = Enum.AutomaticSize.None
        element.main.Size = UDim2.new(0, minWidth, element.main.Size.Y.Scale, element.main.Size.Y.Offset)
    end
end
function Group:CreateButton(properties)
    return self:_add("button", properties)
end
function Group:CreateToggle(properties)
    return self:_add("toggle", properties)
end
function Group:CreateSwitch(properties)
    return self:_add("toggle", properties)
end
function Group:CreateStat(properties)
    return self:_add("stat", properties)
end
function Group:CreateSlider(properties)
    return self:_add("slider", properties)
end
function Group:CreateDropdown(properties)
    return self:_add("dropdown", properties)
end
function Group:CreateSection(properties)
    return self:_add("section", properties)
end
function Group:CreateText(properties)
    return self:_add("text", properties)
end
function Group:CreateDivider(properties)
    return self:_add("divider", properties)
end
function Group:CreateProgress(properties)
    return self:_add("progress", properties)
end
function Group:CreateConsole(properties)
    return self:_add("console", properties)
end
-- a nested group: a column (for a grid) or another row inside this one
function Group:_addGroup(properties)
    properties = if typeof(properties) == "table" then table.clone(properties) else {}
    -- adapt a row that's about to hold columns instead of compact leaves:
    if self.direction == Enum.FillDirection.Horizontal then
        -- top-align, not centre: a column growing (e.g. a dropdown opening) must push down,
        -- not re-centre and shove the other column around.
        self.layout.VerticalAlignment = Enum.VerticalAlignment.Top
        -- full width (unless we're ourselves a nested column sharing a parent's flex) so
        -- column content lines up with the tab's normal elements instead of sitting 10px in.
        if self.tab.direction ~= Enum.FillDirection.Horizontal then
            self.main.Size = UDim2.new(1, 0, 0, 0)
        end
    end
    local group = Group.new(self, properties)
    table.insert(self.elements, group)
    lifecycle.attach(group, properties)
    group.main.LayoutOrder = #self.elements * 10
    self:_reflowRow()
    return group
end
function Group:CreateGroup(properties)
    return self:_addGroup(properties)
end
-- reorder a child within this group
function Group:_moveElement(element, targetIndex)
    local idx = table.find(self.elements, element)
    if not idx then
        return
    end
    table.remove(self.elements, idx)
    targetIndex = math.clamp(targetIndex, 1, #self.elements + 1)
    table.insert(self.elements, targetIndex, element)
    for i, el in self.elements do
        assignOrder(el, i * 10)
    end
    self:_refreshVisibility()
end
-- children live in group.elements, not tab.elements, so forward the reveal down.
-- nested groups forward it again, so a whole grid reveals in one call.
function Group:_setShown(shown, animate)
    for _, el in self.elements do
        el:_setShown(shown, animate)
    end
end
-- same reason: forward a runtime theme refresh down to the children (nested groups recurse).
function Group:_refreshTheme()
    for _, el in self.elements do
        if el._refreshTheme then
            el:_refreshTheme()
        end
    end
end
-- reorder the group within its host
moveable(Group)
return Group
end
__ensureNode("Rayfield/components/input")
__factories["Rayfield/components/input"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Input = {}
Input.__index = Input
Input.__type = "Input"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local valueEvents = require(utility.valueEvents)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local locale = require(utility.locale)
local constants = require(utility.constants)
local hapticEngine = require(utility.HapticEngine)
local resizeInfo = constants.pillResizeInfo
-- text is muted at rest, opaque while typing
local focusInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- Parse a simple exponent expression like "5^3" → 125. Falls back to tonumber for
-- plain numbers and scientific notation ("9e9" → 9000000000).
local function parseExp(text)
    local a, b = text:match("^([%d%.%-]+)%^([%d%.%-]+)$")
    if a and b then
        local na, nb = tonumber(a), tonumber(b)
        if na and nb then
            return na ^ nb
        end
    end
    return tonumber(text)
end
function Input.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Input",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState,
        placeholder = properties.placeholder or properties.Placeholder or "",
        numeric = properties.numeric or properties.Numeric or false,
        min = properties.min or properties.Min,
        max = properties.max or properties.Max,
        maxLength = properties.maxLength or properties.MaxLength,
        pattern = properties.pattern or properties.Pattern,
        validate = properties.validate or properties.Validate,
        clearOnFocus = properties.clearOnFocus or properties.ClearOnFocus or false,
        callback = properties.callback or properties.Callback or function() end,
    }, Input)
    self.value =
        tostring(properties.value or properties.Value or properties.currentValue or properties.CurrentValue or "")
    if self.min or self.max then
        self.numeric = true
    end
    self.flag = properties.flag
        or properties.Flag
        or (not self.forgetState and functions.deriveFlagFromName(self.name) or nil)
    self.window:_registerControl(self)
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 41),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self.hoverOverlay = self.window:CreateHoverOverlay(self.main)
    -- Left: title (+ icon)
    self.container = self.window:Create("Frame", {
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 5,
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(150, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = 5,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- Right: the field. A faint white pill pinned to the right that hugs its text.
    self.box = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0, 20),
        Size = UDim2.fromOffset(85, 30),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = FieldTransparency
        Parent = self.main,
    }, { BackgroundColor3 = "FieldBackground" })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.box,
    })
    self.boxStroke = self.window:Create("UIStroke", {
        Transparency = 1, -- In = 0.85
        Parent = self.box,
    }, { Color = "SurfaceStroke" })
    -- glow behind the box, invisible until a set flashes it green/red
    self.glow = self.window:CreateGlow(self.box, "FieldGlow", 20, 1)
    self._glowIdle = 1 -- glow hidden at rest (used by the set-result flash)
    self.input = self.window:Create("TextBox", {
        Text = self.value,
        PlaceholderText = locale.t(self.placeholder),
        Size = UDim2.new(1, -15, 0, 15),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClearTextOnFocus = self.clearOnFocus,
        TextTransparency = 1, -- In = 0.6
        Parent = self.box,
    }, { TextColor3 = "ContentColor", FontFace = "Font", PlaceholderColor3 = "PlaceholderColor" })
    -- resize to hug the text; numeric mode also strips non-number chars as they're typed
    self.window:ConnectFor(self, self.input:GetPropertyChangedSignal("Text"), function()
        if self.numeric then
            local cleaned = (self.input.Text:gsub("[^%d%.%-eE%^]", ""))
            if cleaned ~= self.input.Text then
                self.input.Text = cleaned
                return -- the reassignment re-fires this, we size on that pass
            end
        end
        self:_sizeBox(true)
    end)
    -- opaque while the field is focused, back to muted when you click away
    self.window:ConnectFor(self, self.input.Focused, function()
        self:_showError(nil)
        variables.tweenService:Create(self.input, focusInfo, { TextTransparency = 0 }):Play()
    end)
    -- commit on focus loss (enter or click away)
    self.window:ConnectFor(self, self.input.FocusLost, function()
        variables.tweenService:Create(self.input, focusInfo, { TextTransparency = 0.6 }):Play()
        -- clearOnFocus blanks the box on focus, so a click in and straight back out would
        -- commit "" over a good value. nothing typed means nothing to commit.
        if self.clearOnFocus and self.input.Text == "" and self.value ~= "" then
            self.input.Text = self.value
            return
        end
        if self.input.Text == self.value then
            return -- unchanged: dont re-fire the devs callback for a stray click
        end
        self.window:_siaUsed(self, "submit")
        self:_commit(self.input.Text)
    end)
    self.window:_wireElementHover(self)
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    self:_sizeBox(false) -- initial hug, no animation
    return self
end
-- width the pill needs to hug its text (placeholder when empty), floored so it stays a
-- readable pill and capped so a long value can't run over the title
function Input:_sizeBox(animate)
    local shown = self.input.Text ~= "" and self.input.Text or self.placeholder
    local width = math.clamp(functions.textWidth(self.window.theme.Font, 15, shown) + 30, 70, 220)
    if animate then
        variables.tweenService:Create(self.box, resizeInfo, { Size = UDim2.fromOffset(width, 30) }):Play()
    else
        self.box.Size = UDim2.fromOffset(width, 30)
    end
end
function Input:_sizeError()
    local height = if self.errorLabel.Visible then 48 + math.max(14, self.errorLabel.AbsoluteSize.Y) else 41
    self.main.Size = UDim2.new(1, -20, 0, height)
    self.container.Position = UDim2.fromOffset(20, 20.5)
end
-- Keep the error inside the row so search, ordering and lock descriptions stay independent.
function Input:_showError(message)
    if not message then
        if self.errorLabel then
            self.errorLabel.Visible = false
            self:_sizeError()
        end
        return
    end
    if not self.errorLabel then
        self.errorLabel = self.window:Create("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(20, 40),
            Size = UDim2.new(1, -40, 0, 0),
            Text = "",
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
            Parent = self.main,
        }, { TextColor3 = "ErrorColor", FontFace = "Font" })
        self.window:ConnectFor(self, self.errorLabel:GetPropertyChangedSignal("AbsoluteSize"), function()
            self:_sizeError()
        end)
    end
    self.errorLabel.Text = message
    self.errorLabel.Visible = true
    self:_sizeError()
end
-- Check the exact string that callbacks and saved configurations will receive.
function Input:_validate(text)
    if self.numeric then
        local n = parseExp(text)
        if not n or n ~= n or math.abs(n) == math.huge then
            return nil, "Enter a number."
        end
        if self.min and n < self.min then
            return nil, "Minimum value is " .. self.min .. "."
        end
        if self.max and n > self.max then
            return nil, "Maximum value is " .. self.max .. "."
        end
        text = tostring(n)
    end
    if self.maxLength then
        local length = utf8.len(text)
        if not length or length > self.maxLength then
            return nil,
                "Maximum length is " .. self.maxLength .. (self.maxLength == 1 and " character." or " characters.")
        end
    end
    if self.pattern then
        local ok, match = pcall(string.find, text, self.pattern)
        if not ok or not match then
            return nil, "Invalid format."
        end
    end
    if self.validate then
        local ok, accepted, reason = pcall(self.validate, text)
        if not ok or accepted ~= true then
            return nil, if type(reason) == "string" and reason ~= "" then reason else "Invalid value."
        end
    end
    return text
end
function Input:_commit(value, silent)
    local text, reason = self:_validate(tostring(value))
    if not text then
        if self.input.Text ~= self.value then
            self.input.Text = self.value
        end
        if
            not silent
            and not self.window._loading
            and (self.min or self.max or self.validate or self.pattern or self.maxLength)
        then
            self:_showError(reason)
        end
        return false, reason
    end
    return self:_resetValue(text, silent)
end
-- Reset can restore the original empty field even when submitted values must be numbers.
function Input:_resetValue(text, silent)
    self:_showError(nil)
    local changed = text ~= self.value
    self.value = text
    if self.input.Text ~= text then
        self.input.Text = text
    end
    valueEvents.changed(self, silent)
    if not silent then
        self.window:_runGuarded(self, self.callback, text)
        self.window:_persist(self)
        -- green flash to confirm the value landed (only when it actually changed, and not while a
        -- config restore is applying every field at once)
        if changed and not self.window._loading then
            hapticEngine.click()
            self.window:_flashResult(self, true)
        end
    end
    return true, nil
end
function Input:Set(value, skipCallback)
    return self:_commit(value, skipCallback)
end
function Input:_setShown(shown, animate)
    local w = self.window
    if self.errorLabel then
        w:_reveal(self.errorLabel, { TextTransparency = if shown then 0 else 1 }, animate)
    end
    if shown then
        w:_revealCommon(self, animate)
        w:_reveal(self.box, { BackgroundTransparency = w.theme.FieldTransparency }, animate)
        w:_reveal(self.boxStroke, { Transparency = 0.85 }, animate)
        w:_reveal(self.input, { TextTransparency = 0.6 }, animate)
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.box, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.boxStroke, { Transparency = 1 }, animate)
        w:_reveal(self.input, { TextTransparency = 1 }, animate)
    end
end
-- Re-apply the field's theme-driven fill transparency on a runtime ChangeTheme (its colour
-- rides a themeProperty). Called on the visible tab only, so the field is shown.
function Input:_refreshTheme()
    variables.tweenService
        :Create(
            self.box,
            TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { BackgroundTransparency = self.window.theme.FieldTransparency }
        )
        :Play()
end
moveable(Input)
lockable(Input)
return Input
end
__ensureNode("Rayfield/components/keybind")
__factories["Rayfield/components/keybind"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Keybind = {}
Keybind.__index = Keybind
Keybind.__type = "Keybind"
-- Utility
local utility = script.Parent.Parent.utility
local valueEvents = require(utility.valueEvents)
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local locale = require(utility.locale)
local constants = require(utility.constants)
local hapticEngine = require(utility.HapticEngine)
local enums = require(utility.enums)
local log = require(utility.log)
local resizeInfo = constants.pillResizeInfo
local recordInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- shorter labels for the mouse buttons (KeyCodes already read fine)
local mouseNames = {
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}
local function keyName(value)
    if typeof(value) ~= "EnumItem" or value == Enum.KeyCode.Unknown then
        return "None"
    end
    return mouseNames[value] or value.Name
end
-- accept an EnumItem, a KeyCode name, or a mouse button name, fall back to unbound.
-- mouse buttons bind like any other key, so a string has to reach them too.
local function coerceKey(value)
    if typeof(value) == "EnumItem" then
        return value
    end
    if type(value) == "string" then
        local ok, key = pcall(function()
            return Enum.KeyCode[value]
        end)
        if ok and key then
            return key
        end
        local mouseOk, button = pcall(function()
            return Enum.UserInputType[value]
        end)
        if mouseOk and button and mouseNames[button] then
            return button
        end
    end
    return Enum.KeyCode.Unknown
end
function Keybind.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Keybind",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState,
        -- The settings control drives settings.toggleKeybind and can keep its own key.
        isMenuToggle = properties.isMenuToggle or properties.IsMenuToggle or false,
        -- fires when the bound key is pressed (or, in hold mode, with true/false)
        callback = properties.callback or properties.Callback or function() end,
        -- fires when the binding changes (rebind or :Set), gets the new key
        onChanged = properties.onChanged or properties.OnChanged or function() end,
        -- hold mode: callback(true) once the key survives holdThreshold, callback(false) on release.
        -- the threshold means a quick accidental tap fires nothing.
        hold = properties.hold or properties.Hold or false,
        holdThreshold = properties.holdThreshold or properties.HoldThreshold or 0.2,
        recording = false,
    }, Keybind)
    self.value = coerceKey(properties.value or properties.Value or properties.default or properties.Default)
    if not self.isMenuToggle and self.value == self.window.settings.toggleKeybind then
        self.value = Enum.KeyCode.Unknown
    end
    self.flag = properties.flag
        or properties.Flag
        or (not self.forgetState and functions.deriveFlagFromName(self.name) or nil)
    self.window:_registerControl(self)
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 41),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self.hoverOverlay = self.window:CreateHoverOverlay(self.main)
    -- Left: title (+ icon)
    self.container = self.window:Create("Frame", {
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 5,
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(150, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = 5,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- Right: the key box. A faint white pill pinned right that hugs the key name.
    self.box = self.window:Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0, 20),
        Size = UDim2.fromOffset(40, 30),
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = FieldTransparency
        Parent = self.main,
    }, { BackgroundColor3 = "FieldBackground" })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.box,
    })
    self.boxStroke = self.window:Create("UIStroke", {
        Transparency = 1, -- In = 0.85
        Parent = self.box,
    }, { Color = "SurfaceStroke" })
    -- soft white glow behind the box: 0.9 idle, 0.7 while recording
    self.glow = self.window:CreateGlow(self.box, "FieldGlow", 20, 1)
    self._glowIdle = 0.9 -- glow Transparency at rest (used by the set-result flash)
    self.keyLabel = self.window:Create("TextLabel", {
        Text = keyName(self.value),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 2,
        TextTransparency = 1, -- In = 0.6
        Parent = self.box,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.window:ConnectFor(self, self.box.MouseButton1Click, function()
        hapticEngine.click()
        if self.recording then
            self:_stopRecording()
        else
            self:_startRecording()
        end
    end)
    -- one persistent listener: captures the next key while recording, otherwise fires the
    -- callback when the bound key is pressed. `processed` is Roblox's gameProcessedEvent, true
    -- when the input was already consumed (typing in a box, core UI), so we skip it either way
    -- and keybinds never go off mid-type.
    self.window:ConnectFor(self, variables.userInputService.InputBegan, function(input, processed)
        if processed or self.locked or self.tab.locked then
            return
        end
        if self.recording then
            self:_capture(input)
            return
        end
        -- another keybind is mid-rebind: the key being pressed is meant for it, dont let it
        -- also trigger us
        if self.window._recordingKeybind then
            return
        end
        if self:_matches(input) then
            if self.hold then
                self.window:_siaUsed(self, "press")
                self:_beginHold(input)
            else
                self.window:_runGuarded(self, self.callback, self.value)
            end
        end
    end)
    self.window:_wireElementHover(self)
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    self:_sizeBox(false) -- initial hug, no animation
    return self
end
-- width the box needs to hug the current label, floored so a single key still reads as a pill
function Keybind:_sizeBox(animate)
    local width = math.clamp(functions.textWidth(self.window.theme.Font, 15, self.keyLabel.Text) + 28, 40, 200)
    if animate then
        variables.tweenService:Create(self.box, resizeInfo, { Size = UDim2.fromOffset(width, 30) }):Play()
    else
        self.box.Size = UDim2.fromOffset(width, 30)
    end
end
-- deepen the glow, light the label fully and prompt for a key
function Keybind:_startRecording()
    -- only one keybind records at a time; cancel whoever was listening before us
    local current = self.window._recordingKeybind
    if current and current ~= self then
        current:_stopRecording()
    end
    self.recording = true
    self.window._recordingKeybind = self -- window skips its toggle key while we listen
    self.keyLabel.Text = locale.resolve("Recording")
    self:_sizeBox(true)
    variables.tweenService:Create(self.glow, recordInfo, { Transparency = 0.7 }):Play()
    variables.tweenService:Create(self.keyLabel, recordInfo, { TextTransparency = 0 }):Play()
end
-- revert the glow + label and relabel to whatever value we ended up with
function Keybind:_stopRecording()
    self.recording = false
    -- clear next frame, not now: the key that stops us (a toggle-key clash) is still being
    -- dispatched, and the window's toggle listener may run after us. keep the flag up so it
    -- still bails instead of hiding the window on the same press.
    if self.window._recordingKeybind == self then
        local window = self.window
        task.defer(function()
            if window._recordingKeybind == self then
                window._recordingKeybind = nil
            end
        end)
    end
    self.keyLabel.Text = keyName(self.value)
    self:_sizeBox(true)
    variables.tweenService:Create(self.glow, recordInfo, { Transparency = 0.9 }):Play()
    variables.tweenService:Create(self.keyLabel, recordInfo, { TextTransparency = 0.6 }):Play()
end
-- capture the next input while recording. Esc cancels, Backspace clears, MB1 is the click
-- that opened us so it's ignored
function Keybind:_capture(input)
    local key
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.Escape then
            self:_stopRecording()
            return
        end
        if input.KeyCode == Enum.KeyCode.Backspace then
            self:_bind(Enum.KeyCode.Unknown)
            return
        end
        key = input.KeyCode
    elseif
        input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
    then
        key = input.UserInputType
    end
    if not key then
        return
    end
    local conflict
    if not self.isMenuToggle and key == self.window.settings.toggleKeybind then
        conflict =
            string.format(locale.resolve("%s is the menu toggle key. Kept %s."), keyName(key), keyName(self.value))
    else
        local clash = self.window:_keybindUsing(key, self)
        if clash then
            conflict = string.format(
                locale.resolve("%s is bound to %s. Kept %s."),
                keyName(key),
                locale.resolve(clash.name),
                keyName(self.value)
            )
        end
    end
    if conflict then
        self.window:Notify({ title = locale.resolve("Keybind unavailable"), content = conflict })
        self:_stopRecording()
        self.window:_flashResult(self, false) -- red: rejected
        return
    end
    self:_bind(key)
end
-- commit a new binding from the user: store, relabel, notify + autosave
function Keybind:_bind(key)
    self.window:_siaUsed(self, "bind")
    self.value = key
    self:_stopRecording()
    valueEvents.changed(self)
    self.window:_runGuarded(self, self.onChanged, key)
    self.window:_persist(self)
    self.window:_flashResult(self, true) -- green: bound
end
-- does this input match the bound key (either a KeyCode or a mouse button)
function Keybind:_matches(input)
    local v = self.value
    if typeof(v) ~= "EnumItem" or v == Enum.KeyCode.Unknown then
        return false
    end
    if v.EnumType == Enum.KeyCode then
        return input.KeyCode == v
    elseif v.EnumType == Enum.UserInputType then
        return input.UserInputType == v
    end
    return false
end
-- hold mode: arm after holdThreshold (a quick tap never counts), fire callback(true) then
-- callback(false) once, edge-triggered off this exact press ending.
function Keybind:_beginHold(input)
    if self._holding or self._holdPress then
        return -- already tracking a hold
    end
    local press = {}
    self._holdPress = press
    -- match the release against the exact key that started this hold, not self.value, so a
    -- rebind mid-hold still lets the original key release and fire callback(false).
    local heldKeyCode = input.KeyCode
    local heldInputType = input.UserInputType
    task.delay(self.holdThreshold, function()
        if self.window.unloaded or self._holdPress ~= press then
            return -- released (or rebound) before it armed
        end
        self._holding = true
        self.window:_runGuarded(self, self.callback, true)
    end)
    -- release edge off the global InputEnded (robust to synthetic input, where the original
    -- InputObject's state doesnt always transition). filed on the element so Tab:Remove drops it
    -- and a release cant fire the callback against a torn-down keybind.
    local conn
    conn = self.window:ConnectFor(self, variables.userInputService.InputEnded, function(ended)
        local released = if heldKeyCode ~= Enum.KeyCode.Unknown
            then ended.KeyCode == heldKeyCode
            else ended.UserInputType == heldInputType
        if not released then
            return
        end
        -- ConnectFor files it on our list too, so drop it there or repeated holds pile up
        if self.connections then
            local index = table.find(self.connections, conn)
            if index then
                table.remove(self.connections, index)
            end
        end
        self.window:Disconnect(conn)
        if self._holdPress == press then
            self._holdPress = nil
        end
        if self._holding then
            self._holding = false
            self.window:_runGuarded(self, self.callback, false)
        end
    end)
end
function Keybind:Set(value, skipChanged)
    local key = coerceKey(value)
    -- Scripts and saved configurations may share keys between actions. The menu stays exclusive.
    if key ~= Enum.KeyCode.Unknown then
        if self.isMenuToggle then
            local clash = self.window:_keybindUsing(key, self)
            if clash then
                log.warn(
                    "Rayfield: "
                        .. keyName(key)
                        .. " is bound to '"
                        .. tostring(clash.name)
                        .. "'; kept "
                        .. keyName(self.value)
                )
                return
            end
        elseif key == self.window.settings.toggleKeybind then
            log.warn("Rayfield: " .. keyName(key) .. " is the menu toggle key; kept " .. keyName(self.value))
            return
        end
    end
    self.value = key
    if self.recording then
        self:_stopRecording() -- also relabels + resizes for us
    else
        self.keyLabel.Text = keyName(self.value)
        self:_sizeBox(true)
    end
    valueEvents.changed(self, skipChanged)
    if not skipChanged then
        self.window:_runGuarded(self, self.onChanged, self.value)
        self.window:_persist(self)
    end
end
-- Persistence: store the enum type + value so any bound KeyCode or mouse button round-trips.
function Keybind:_serialize()
    return { tostring(self.value.EnumType), self.value.Value }
end
function Keybind:_deserialize(raw)
    -- the saved type is tostring(EnumType), e.g. "Enum.KeyCode", so strip the prefix before lookup
    local enumName = tostring(raw[1]):gsub("^Enum%.", "")
    local enumOk, enumType = pcall(function()
        return Enum[enumName]
    end)
    if not enumOk or not enumType then
        return
    end
    local item = enums.itemFromValue(enumType, raw[2])
    if item then
        self:Set(item)
    end
end
function Keybind:_setShown(shown, animate)
    local w = self.window
    if shown then
        w:_revealCommon(self, animate)
        w:_reveal(self.box, { BackgroundTransparency = w.theme.FieldTransparency }, animate)
        w:_reveal(self.boxStroke, { Transparency = 0.85 }, animate)
        w:_reveal(self.keyLabel, { TextTransparency = 0.6 }, animate)
        w:_reveal(self.glow, { Transparency = 0.9 }, animate)
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.box, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.boxStroke, { Transparency = 1 }, animate)
        w:_reveal(self.keyLabel, { TextTransparency = 1 }, animate)
        w:_reveal(self.glow, { Transparency = 1 }, animate)
    end
end
-- Re-apply the box's theme-driven fill transparency on a runtime ChangeTheme (its colour rides
-- a themeProperty). Called on the visible tab only, so the box is shown.
function Keybind:_refreshTheme()
    variables.tweenService
        :Create(
            self.box,
            TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { BackgroundTransparency = self.window.theme.FieldTransparency }
        )
        :Play()
end
moveable(Keybind)
lockable(Keybind)
return Keybind
end
__ensureNode("Rayfield/components/notification")
__factories["Rayfield/components/notification"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Notification = {}
Notification.__index = Notification
Notification.__type = "Notification"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local constants = require(utility.constants)
local hapticEngine = require(utility.HapticEngine)
-- Timings/easings copied from Rayfield Gen1 (all Exponential, Out).
local growInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local fadeLong = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- bg + stroke
local fadeShort = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- title/icon/desc/shadow
-- entry: card slides in from the right as the slot opens
local swipeInInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
-- exit "scale": shrink width + collapse height while it fades
local shrinkInfo = TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local offscreenRight = UDim2.new(0.5, 360, 0.5, 0)
local centred = UDim2.new(0.5, 0, 0.5, 0)
-- Roughly what fits in the 800px stack. Past this the oldest is retired early rather than
-- left to march off the top of the screen still running its own dwell loop.
local maxLive = 6
-- Gap between stacked notifications. Applied INSIDE each notification (as top
-- padding on the outer frame) rather than on the container's UIListLayout, so
-- removing one collapses its gap with it instead of dropping an external gap
-- and making the notifications above jump up.
local stackPadding = 8
-- Auto duration from content length, clamped to a sensible window (Gen1-style)
local function autoDuration(content)
    return math.clamp(#content * 0.06 + 3, 3, 9)
end
function Notification.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        title = properties.title or properties.Title or "Notification",
        content = properties.content or properties.Content or "",
        icon = properties.icon or properties.Icon,
        _hovered = false,
        _dismissed = false,
    }, Notification)
    self.duration = properties.duration or properties.Duration or autoDuration(self.content)
    local hasIcon = self.icon ~= nil and self.icon ~= 0 and self.icon ~= ""
    -- Outer frame: the stack layout item. Invisible itself; only its height is
    -- animated (grow in / collapse the gap on exit).
    self.main = self.window:Create("Frame", {
        Name = "Notification",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = constants.zIndex.notification,
        Parent = self.window.notifications,
    })
    -- Inter-notification gap lives here (not on the stack layout) so it collapses
    -- with the card and its neighbours don't jump when it's removed.
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, stackPadding),
        Parent = self.main,
    })
    -- Inner body: the visible card. Centred so the exit width-shrink pulls in
    -- symmetrically from both sides.
    self.body = self.window:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Size = UDim2.new(1, 0, 1, 0),
        Position = offscreenRight, -- starts off to the right; _show slides it in
        AnchorPoint = Vector2.new(0.5, 0.5),
        Active = true, -- receives input for click-to-dismiss
        BorderSizePixel = 0,
        ZIndex = constants.zIndex.notification,
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    })
    self.window:Create("UIGradient", {
        Rotation = 270,
        Offset = Vector2.new(0, -0.1),
        Parent = self.body,
    }, { Color = { "WindowColor", functions.toColorSequence } })
    self.window:Create("UICorner", {
        Parent = self.body,
    }, { CornerRadius = "CornerRoundness" })
    self.stroke = self.window:Create("UIStroke", {
        Transparency = 1, -- In = 0.95
        Parent = self.body,
    }, { Color = "SurfaceStroke" })
    self.shadow = self.window:CreateGlow(self.body, "ShadowColor", 20, 1) -- In = 0.6
    -- Horizontal insets; vertical padding comes from centering the row in the grown height
    self.window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 20),
        PaddingRight = UDim.new(0, 20),
        Parent = self.body,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 14),
        Parent = self.body,
    })
    if hasIcon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(24, 24),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            ZIndex = constants.zIndex.notification,
            -- Animation
            ImageTransparency = 1, -- In = 0
            Parent = self.body,
        }, { ImageColor3 = "ContentColor" })
    end
    -- Text column fills the row minus icon + padding (container is 300 wide)
    self.container = self.window:Create("Frame", {
        Size = UDim2.fromOffset(hasIcon and 222 or 260, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 2,
        ZIndex = constants.zIndex.notification,
        Parent = self.body,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = self.container,
    })
    self.titleLabel = self.window:Create("TextLabel", {
        Text = self.title,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = constants.zIndex.notification,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "TitleFont" })
    if self.content ~= "" then
        self.descriptionLabel = self.window:Create("TextLabel", {
            Text = self.content,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextSize = 15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            LayoutOrder = 2,
            ZIndex = constants.zIndex.notification,
            -- Animation
            TextTransparency = 1, -- In = 0.35
            Parent = self.container,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
    end
    -- Newest sits at the bottom of the (bottom-anchored) stack
    self.window._notificationCount = (self.window._notificationCount or 0) + 1
    self.main.LayoutOrder = self.window._notificationCount
    -- a callback that notifies in a loop would stack cards forever, so retire the oldest once
    -- theres more than the stack can show
    local live = self.window._liveNotifications
    if not live then
        live = {}
        self.window._liveNotifications = live
    end
    table.insert(live, self)
    while #live > maxLive do
        local oldest = table.remove(live, 1)
        if oldest and oldest ~= self then
            task.spawn(oldest._dismiss, oldest)
        end
    end
    -- tracked so _dismiss can drop them; notifications come and go so we cant let their
    -- connections/instances sit in the window lists until Unload
    self._connections = {
        self.window:Connect(self.body.MouseEnter, function()
            self._hovered = true
        end),
        self.window:Connect(self.body.MouseLeave, function()
            self._hovered = false
        end),
        self.window:Connect(self.body.InputBegan, function(input)
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                self:_dismiss()
            end
        end),
    }
    task.spawn(function()
        self:_show()
    end)
    return self
end
-- Height the card needs, measured without rendering (so nothing flickers into
-- the stack before it's ready to animate).
function Notification:_measure()
    local colWidth = self.iconLabel and 222 or 260
    local contentH = functions.textHeight(self.window.theme.TitleFont, 16, self.title, colWidth)
    if self.descriptionLabel then
        contentH = contentH + 4 + functions.textHeight(self.window.theme.Font, 15, self.content, colWidth)
    end
    return math.max(contentH, self.iconLabel and 24 or 0) + 28
end
-- Enter: grow the height, then stagger the fades (Gen1 timing).
function Notification:_show()
    -- All sizing done before anything is visible: outer is height 0 and the body
    -- is fully transparent until the grow tween starts, so there's no flicker.
    -- +stackPadding because the outer's top padding holds the inter-card gap.
    local target = self:_measure() + stackPadding
    if self._dismissed or not self.main.Parent then
        return -- evicted mid-measure; dont replay the entrance over the exit
    end
    hapticEngine.notify()
    -- Open the slot and slide the card in from the right (body starts off-right), fading as it comes
    variables.tweenService:Create(self.main, growInfo, { Size = UDim2.new(1, 0, 0, target) }):Play()
    variables.tweenService:Create(self.body, swipeInInfo, { Position = centred }):Play()
    variables.tweenService:Create(self.body, fadeLong, { BackgroundTransparency = 0 }):Play()
    variables.tweenService:Create(self.titleLabel, fadeShort, { TextTransparency = 0 }):Play()
    variables.tweenService:Create(self.stroke, fadeLong, { Transparency = 0.95 }):Play()
    variables.tweenService:Create(self.shadow, fadeShort, { Transparency = 0.6 }):Play()
    task.wait(0.05)
    if self._dismissed or not self.main.Parent then
        return -- dismissed mid-stagger; dont fight the exit fade
    end
    if self.iconLabel then
        variables.tweenService:Create(self.iconLabel, fadeShort, { ImageTransparency = 0 }):Play()
    end
    task.wait(0.05)
    if self._dismissed or not self.main.Parent then
        return
    end
    if self.descriptionLabel then
        variables.tweenService:Create(self.descriptionLabel, fadeShort, { TextTransparency = 0.35 }):Play()
    end
    -- Dwell, pausing while hovered
    local elapsed = 0
    while elapsed < self.duration and not self._dismissed and self.main.Parent do
        local dt = task.wait()
        if not self._hovered then
            elapsed += dt
        end
    end
    self:_dismiss()
end
-- Exit: fade out while the card shrinks (width + height) - Gen1's exit.
function Notification:_dismiss()
    if self._dismissed then
        return
    end
    self._dismissed = true
    local live = self.window._liveNotifications
    local index = live and table.find(live, self)
    if live and index then
        table.remove(live, index)
    end
    if not self.main.Parent then
        return
    end
    -- Fade everything out (runs during the shrink -> "goes transparent as it scales")
    variables.tweenService:Create(self.body, fadeLong, { BackgroundTransparency = 1 }):Play()
    variables.tweenService:Create(self.stroke, fadeLong, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.shadow, fadeShort, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.titleLabel, fadeShort, { TextTransparency = 1 }):Play()
    if self.descriptionLabel then
        variables.tweenService:Create(self.descriptionLabel, fadeShort, { TextTransparency = 1 }):Play()
    end
    if self.iconLabel then
        variables.tweenService:Create(self.iconLabel, fadeShort, { ImageTransparency = 1 }):Play()
    end
    -- Shrink: narrow the card (width -90) and collapse the slot (height 0) together
    variables.tweenService:Create(self.body, shrinkInfo, { Size = UDim2.new(1, -90, 1, 0) }):Play()
    local collapse = variables.tweenService:Create(self.main, shrinkInfo, { Size = UDim2.new(1, 0, 0, 0) })
    collapse:Play()
    collapse.Completed:Wait()
    if not self.main.Parent then
        return
    end
    for _, connection in self._connections do
        self.window:Disconnect(connection)
    end
    self.window:DestroySubtree(self.main)
end
return Notification
end
__ensureNode("Rayfield/components/popup")
__factories["Rayfield/components/popup"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Popup: a modal that dims the screen and floats a card in the centre. Modular by design -
-- give it a title and buttons for a choice dialog, or a list of boxes for a changelog. Built
-- from the window's own gradient/corner/stroke/shadow so it reads as part of the same UI.
local Popup = {}
Popup.__index = Popup
Popup.__type = "Popup"
-- Utility
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local functions = require(utility.functions)
local constants = require(utility.constants)
local locale = require(utility.locale)
local log = require(utility.log)
local hapticEngine = require(utility.HapticEngine)
-- Timings (Exponential Out, matching the notification/toast feel).
local enterInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- card rise-in
local fadeLong = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- fill + stroke
local fadeShort = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- content + shadow
local backdropInfo = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
-- Card metrics.
local cardWidth = 400
local sidePadding = 22
local topPadding = 24
local bottomPadding = 22
local regionGap = 16 -- between header, content and footer
local innerWidth = cardWidth - sidePadding * 2
local titleSize = 18
local subtitleSize = 14
local contentSize = 15
local headerIconSize = 16
local headerIconGap = 12 -- icon to title-column
local maxContentHeight = 300 -- content region scrolls past this
-- a scrolling region clips its children; this inset keeps box strokes off the edge. The region
-- reaches the same distance into the card's side padding, so its contents still line up with
-- the title.
local contentInset = 4
local contentWidth = innerWidth
-- Box (changelog card) metrics.
local boxSidePad = 16
local boxVerticalPad = 13
local boxIconSize = 20
local boxIconGap = 10
local boxTitleSize = 15
local boxDescSize = 14
local boxGap = 8
local boxWidthInset = 10 -- boxes sit a touch narrower so they clear the scrollbar
-- Footer buttons.
local buttonHeight = 40
local buttonGap = 8
local buttonCorner = UDim.new(1, 0) -- pill
local buttonTextSize = 16
local backdropShown = 0.5 -- how dark the dim gets
-- Open popups, oldest first. Escape only ever closes the last one so two stacked popups dont
-- both vanish on a single press. A popup torn down some other way (its window went with it)
-- never runs Close, so entries are pruned by liveness rather than trusted to remove themselves.
local stack = {}
-- The Escape press that just closed a popup. Every open popup listens to the same InputBegan
-- and closing the top one synchronously makes the next one topmost, so without this a single
-- press would fall through the whole stack.
local consumedEscape = nil
-- Drop entries whose popup is gone. A popup torn down with its window never runs Close, so
-- liveness is the only thing that can be trusted here.
local function pruneStack()
    for index = #stack, 1, -1 do
        local open = stack[index]
        if open._closed or not open.screenGui.Parent then
            table.remove(stack, index)
        end
    end
end
local function topmost(popup)
    pruneStack()
    return stack[#stack] == popup
end
function Popup.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        title = properties.title or properties.Title or "Popup",
        subtitle = properties.subtitle or properties.Subtitle,
        content = properties.content or properties.Content,
        icon = properties.icon or properties.Icon,
        boxes = properties.boxes or properties.Boxes,
        options = properties.options or properties.Options,
        -- click the dim or press Escape to close (no callback fires). On by default.
        dismissable = if properties.dismissable ~= nil
            then properties.dismissable
            elseif properties.Dismissable ~= nil then properties.Dismissable
            else true,
        _reveal = {}, -- { instance, prop, to } fadeables, tweened in on show and out on close
        _connections = {},
        _closed = false,
    }, Popup)
    -- default to a single dismiss button so a bare popup still closes
    if not self.options or #self.options == 0 then
        self.options = { { text = "Okay" } }
    end
    self:_build()
    -- prune on the way in as well as on Escape: a window unloaded with popups open leaves
    -- dead entries behind, and nothing else would clear them until the next Escape
    pruneStack()
    table.insert(stack, self) -- built, so it has a screenGui for the liveness prune
    task.spawn(function()
        self:_show()
    end)
    return self
end
-- Register a transparency-driven instance so _show can fade it in (to `to`) and _dismiss can
-- fade it back out (to 1). Every fadeable funnels here so the two directions stay in sync.
function Popup:_fade(instance, prop, to)
    table.insert(self._reveal, { instance = instance, prop = prop, to = to })
    return instance
end
function Popup:_build()
    local window = self.window
    local hasIcon = self.icon ~= nil and self.icon ~= 0 and self.icon ~= ""
    -- Own ScreenGui so the modal sits above the window, toasts and notifications alike.
    self.screenGui = window:Create("ScreenGui", {
        Name = variables.httpService:GenerateGUID(false),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        Enabled = true,
        DisplayOrder = constants.displayOrder.popup,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        Parent = variables.guiContainer,
    })
    -- Dim backdrop, also the click-to-dismiss surface and the input sink for everything below.
    -- A plain Active frame, not a button - it only needs to swallow input, so a frame is the
    -- right primitive.
    self.backdrop = window:Create("Frame", {
        Name = "Backdrop",
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Active = true,
        BackgroundTransparency = 1, -- shown = backdropShown
        Parent = self.screenGui,
    })
    self:_fade(self.backdrop, "BackgroundTransparency", backdropShown)
    -- Card: the window's own look (white base + gradient + rounded corner + stroke + glow).
    self.card = window:Create("Frame", {
        Name = "Card",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 14), -- drifts up to centre on show
        Size = UDim2.fromOffset(cardWidth, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Active = true, -- clicks on the card never reach the backdrop
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- shown = 0
        Parent = self.screenGui,
    })
    self:_fade(self.card, "BackgroundTransparency", 0)
    window:Create("UIGradient", {
        Rotation = 270,
        Offset = Vector2.new(0, -0.1),
        Parent = self.card,
    }, { Color = { "WindowColor", functions.toColorSequence } })
    window:Create("UICorner", {
        Parent = self.card,
    }, { CornerRadius = "CornerRoundness" })
    self.cardStroke = window:Create("UIStroke", {
        Transparency = 1, -- shown = 0.95
        Parent = self.card,
    }, { Color = "SurfaceStroke" })
    self:_fade(self.cardStroke, "Transparency", 0.95)
    self.cardShadow = window:CreateGlow(self.card, "ShadowColor", 26, 1) -- shown = 0.55
    self:_fade(self.cardShadow, "Transparency", 0.55)
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, sidePadding),
        PaddingRight = UDim.new(0, sidePadding),
        PaddingTop = UDim.new(0, topPadding),
        PaddingBottom = UDim.new(0, bottomPadding),
        Parent = self.card,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, regionGap),
        Parent = self.card,
    })
    -- Pre-measure like the notifications do, then lock the card to a fixed height. Otherwise the
    -- card grows a few pixels a moment after it shows, as the brand font's glyphs finish loading
    -- and AutomaticSize re-measures the text - reads as the font "settling" after the reveal.
    local headerHeight = self:_measureHeader(hasIcon)
    self:_buildHeader(hasIcon, headerHeight)
    local contentHeight = self:_buildContent()
    self:_buildFooter()
    local regions = 2 + (contentHeight > 0 and 1 or 0) -- header, footer, and content if present
    local cardHeight = topPadding
        + headerHeight
        + contentHeight
        + buttonHeight
        + bottomPadding
        + regionGap * (regions - 1)
    self.card.Size = UDim2.fromOffset(cardWidth, cardHeight)
    self.card.AutomaticSize = Enum.AutomaticSize.None
    -- dismiss surfaces
    if self.dismissable then
        table.insert(
            self._connections,
            window:Connect(self.backdrop.InputBegan, function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                then
                    self:Close()
                end
            end)
        )
        table.insert(
            self._connections,
            window:Connect(variables.userInputService.InputBegan, function(input, processed)
                if not processed and input.KeyCode == Enum.KeyCode.Escape and topmost(self) then
                    if input == consumedEscape then
                        return
                    end
                    consumedEscape = input
                    self:Close()
                end
            end)
        )
    end
end
function Popup:_buildHeader(hasIcon, headerHeight)
    local window = self.window
    local header = window:Create("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, headerHeight),
        LayoutOrder = 1,
        Parent = self.card,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, headerIconGap),
        Parent = header,
    })
    if hasIcon then
        self:_fade(
            window:Create("ImageLabel", {
                Image = self.icon,
                Size = UDim2.fromOffset(headerIconSize, headerIconSize),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = 1,
                ImageTransparency = 1, -- shown = 0
                Parent = header,
            }, { ImageColor3 = "TitlingColor" }),
            "ImageTransparency",
            0
        )
    end
    local textColumn = window:Create("Frame", {
        Name = "Text",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, hasIcon and -(headerIconSize + headerIconGap) or 0, 0, self._columnH),
        LayoutOrder = 2,
        Parent = header,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = textColumn,
    })
    self:_fade(
        window:Create("TextLabel", {
            Text = locale.t(self.title),
            Size = UDim2.new(1, 0, 0, self._titleH),
            BackgroundTransparency = 1,
            TextSize = titleSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            TextTransparency = 1, -- shown = 0
            Parent = textColumn,
        }, { TextColor3 = "TitlingColor", FontFace = "Font" }),
        "TextTransparency",
        0
    )
    if self.subtitle and self.subtitle ~= "" then
        self:_fade(
            window:Create("TextLabel", {
                Text = locale.t(self.subtitle),
                Size = UDim2.new(1, 0, 0, self._subH),
                BackgroundTransparency = 1,
                TextSize = subtitleSize,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 2,
                TextTransparency = 1, -- shown = 0.55
                Parent = textColumn,
            }, { TextColor3 = "TitlingColor", FontFace = "Font" }),
            "TextTransparency",
            0.55
        )
    end
end
-- The middle region: a paragraph, a list of boxes, or nothing. Whichever it is, it lives in a
-- scrolling frame capped at maxContentHeight so a long changelog scrolls instead of running off.
function Popup:_buildContent()
    if (not self.content or self.content == "") and (not self.boxes or #self.boxes == 0) then
        return 0 -- title + buttons only (a plain confirm dialog)
    end
    local window = self.window
    local hasBoxes = self.boxes and #self.boxes > 0
    local measured = if hasBoxes then self:_measureBoxes() else self:_measureText()
    -- A paragraph that fits is a plain label at the header's width. Only a region that has to
    -- scroll goes in a ScrollingFrame: that clips, so a label sized off its canvas can run past
    -- the visible edge and lose the end of each line.
    if not hasBoxes and measured <= maxContentHeight then
        self:_buildParagraph(self.card, UDim2.new(1, 0, 0, measured)).LayoutOrder = 2
        return measured
    end
    local viewHeight = math.min(measured, maxContentHeight) + contentInset * 2
    local content = window:Create("ScrollingFrame", {
        Name = "Content",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, contentInset * 2, 0, viewHeight),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = 2,
        ScrollBarImageTransparency = 1, -- shown = 0.8, fades in with the rest
        Parent = self.card,
    })
    self:_fade(content, "ScrollBarImageTransparency", 0.8)
    -- the scroll clips, so pad the region to keep box strokes off the edge
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, contentInset),
        PaddingRight = UDim.new(0, contentInset),
        PaddingTop = UDim.new(0, contentInset),
        PaddingBottom = UDim.new(0, contentInset),
        Parent = content,
    })
    if hasBoxes then
        window:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, boxGap),
            Parent = content,
        })
        for index, box in self.boxes do
            self:_buildBox(content, box, index)
        end
    else
        -- fixed width, the same one it was measured at, rather than a share of the canvas
        self:_buildParagraph(content, UDim2.fromOffset(contentWidth, measured))
    end
    return viewHeight
end
function Popup:_buildParagraph(parent, size)
    return self:_fade(
        self.window:Create("TextLabel", {
            Text = locale.t(self.content),
            Size = size,
            BackgroundTransparency = 1,
            TextSize = contentSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            TextTransparency = 1, -- shown = 0.5
            Parent = parent,
        }, { TextColor3 = "ContentColor", FontFace = "Font" }),
        "TextTransparency",
        0.5
    )
end
-- One changelog box: a card in the element-panel style (gradient stroke sheen), icon optional,
-- a semibold title and a softer description.
function Popup:_buildBox(parent, box, order)
    local window = self.window
    box = if typeof(box) == "table" then box else { title = tostring(box) }
    local hasIcon = box.icon ~= nil and box.icon ~= 0 and box.icon ~= ""
    local frameH, titleH, descH, columnH = self:_measureBox(box)
    local frame = window:Create("Frame", {
        Name = "Box",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Size = UDim2.new(1, -boxWidthInset, 0, frameH),
        LayoutOrder = order,
        BackgroundTransparency = 1, -- shown = 0
        Parent = parent,
    })
    self:_fade(frame, "BackgroundTransparency", 0)
    local stroke = window:StyleElementPanel(frame)
    self:_fade(stroke, "Transparency", window.theme.ElementStrokeTransparency)
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, boxSidePad),
        PaddingRight = UDim.new(0, boxSidePad),
        PaddingTop = UDim.new(0, boxVerticalPad),
        PaddingBottom = UDim.new(0, boxVerticalPad),
        Parent = frame,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, boxIconGap),
        Parent = frame,
    })
    if hasIcon then
        self:_fade(
            window:Create("ImageLabel", {
                Image = box.icon,
                Size = UDim2.fromOffset(boxIconSize, boxIconSize),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = 1,
                ImageTransparency = 1, -- shown = 0
                Parent = frame,
            }, { ImageColor3 = "ContentColor" }),
            "ImageTransparency",
            0
        )
    end
    local textColumn = window:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, hasIcon and -(boxIconSize + boxIconGap) or 0, 0, columnH),
        LayoutOrder = 2,
        Parent = frame,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = textColumn,
    })
    self:_fade(
        window:Create("TextLabel", {
            Text = locale.t(box.title or box.Title or ""),
            Size = UDim2.new(1, 0, 0, titleH),
            BackgroundTransparency = 1,
            TextSize = boxTitleSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            TextTransparency = 1, -- shown = 0
            Parent = textColumn,
        }, { TextColor3 = "ContentColor", FontFace = "TitleFont" }),
        "TextTransparency",
        0
    )
    local description = box.description or box.Description
    if description and description ~= "" then
        self:_fade(
            window:Create("TextLabel", {
                Text = locale.t(description),
                Size = UDim2.new(1, 0, 0, descH),
                BackgroundTransparency = 1,
                TextSize = boxDescSize,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                LayoutOrder = 2,
                TextTransparency = 1, -- shown = 0.65
                Parent = textColumn,
            }, { TextColor3 = "ContentColor", FontFace = "Font" }),
            "TextTransparency",
            0.65
        )
    end
end
function Popup:_buildFooter()
    local window = self.window
    local footer = window:Create("Frame", {
        Name = "Footer",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, buttonHeight),
        LayoutOrder = 3,
        Parent = self.card,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        HorizontalFlex = Enum.UIFlexAlignment.Fill, -- buttons share the row evenly
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, buttonGap),
        Parent = footer,
    })
    for index, option in self.options do
        self:_buildButton(footer, option, index)
    end
end
-- One footer button. Neutral matches the element body; "primary" and "danger" tint it green/red
-- the way the library flags a good or destructive action.
function Popup:_buildButton(parent, option, order)
    local window = self.window
    option = if typeof(option) == "table" then option else { text = tostring(option) }
    local style = option.style or option.Style or "neutral"
    local label = option.text or option.Text or option.name or option.Name or "Okay"
    local callback = option.callback or option.Callback
    -- flat fills so hover just tweens the colour (no overlay). neutral takes a faint white edge
    -- so it recedes; the accents carry their own colour and a bolder edge.
    local restColor, hoverColor, edgeColor, strokeShown
    if style == "primary" then
        restColor, hoverColor, edgeColor, strokeShown =
            window.theme.AccentColor, window.theme.AccentStroke, window.theme.AccentStroke, 0.1
    elseif style == "danger" then
        restColor, hoverColor, edgeColor, strokeShown =
            window.theme.ErrorColor, window.theme.ErrorStrokeColor, window.theme.ErrorStrokeColor, 0
    else
        restColor, hoverColor, edgeColor, strokeShown =
            window.theme.NeutralButton, window.theme.NeutralButtonHover, window.theme.NeutralButtonStroke, 0.85
    end
    local button = window:Create("Frame", {
        Name = "Button",
        BackgroundColor3 = restColor,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 0, buttonHeight),
        LayoutOrder = order,
        BackgroundTransparency = 1, -- shown = 0
        Parent = parent,
    })
    self:_fade(button, "BackgroundTransparency", 0)
    window:Create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = button })
    window:Create("UICorner", { CornerRadius = buttonCorner, Parent = button })
    local stroke = window:Create("UIStroke", {
        Color = edgeColor,
        Transparency = 1, -- shown = strokeShown
        Parent = button,
    })
    self:_fade(stroke, "Transparency", strokeShown)
    self:_fade(
        window:Create("TextLabel", {
            Text = locale.t(label),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            TextSize = buttonTextSize,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            -- adaptive: black or white by the fill's luminance, so every style stays readable
            TextColor3 = functions.contrastText(restColor),
            TextTransparency = 1, -- shown = 0
            Parent = button,
        }, { FontFace = "Font" }),
        "TextTransparency",
        0
    )
    local interact = window:Create("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = button,
    })
    local hoverInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    table.insert(
        self._connections,
        window:Connect(interact.MouseEnter, function()
            if self._closed then
                return
            end
            variables.tweenService:Create(button, hoverInfo, { BackgroundColor3 = hoverColor }):Play()
        end)
    )
    table.insert(
        self._connections,
        window:Connect(interact.MouseLeave, function()
            variables.tweenService:Create(button, hoverInfo, { BackgroundColor3 = restColor }):Play()
        end)
    )
    table.insert(
        self._connections,
        window:Connect(interact.MouseButton1Click, function()
            if self._closed then
                return
            end
            hapticEngine.click()
            -- press feel: ghost the stroke, then run the callback and close
            variables.tweenService:Create(stroke, hoverInfo, { Transparency = 1 }):Play()
            if callback then
                task.spawn(function()
                    local ok, err = pcall(callback)
                    if not ok then
                        log.warn("Rayfield: popup button '" .. label .. "' callback errored:")
                        log.print(err)
                    end
                end)
            end
            self:Close()
        end)
    )
end
-- Measure the header parts once and stash them, so both the card height and the header's own
-- fixed layout use the same numbers. Everything is sized off these, so nothing re-measures on
-- screen once the font's glyphs land. Returns the header row height.
function Popup:_measureHeader(hasIcon)
    local textWidth = innerWidth - (if hasIcon then headerIconSize + headerIconGap else 0)
    self._titleH = functions.textHeight(self.window.theme.Font, titleSize, locale.resolve(self.title), textWidth)
    self._subH = if self.subtitle and self.subtitle ~= ""
        then functions.textHeight(self.window.theme.Font, subtitleSize, locale.resolve(self.subtitle), textWidth)
        else 0
    self._columnH = self._titleH + (if self._subH > 0 then 3 + self._subH else 0)
    return math.max(self._columnH, if hasIcon then headerIconSize else 0)
end
-- Height a paragraph needs at the content region's width.
function Popup:_measureText()
    -- measure what actually renders: the label shows the translated string
    return functions.textHeight(self.window.theme.Font, contentSize, locale.resolve(self.content), contentWidth)
end
-- Every measurement one box needs: its frame height (content + padding), its title and
-- description text heights, and the text column height. Both the card sizing and the box build
-- read from here, so a box is built at a fixed size rather than auto-sizing (which re-measures).
function Popup:_measureBox(box)
    box = if typeof(box) == "table" then box else { title = tostring(box) }
    local hasIcon = box.icon ~= nil and box.icon ~= 0 and box.icon ~= ""
    local textWidth = contentWidth - boxWidthInset - boxSidePad * 2 - (if hasIcon then boxIconSize + boxIconGap else 0)
    local titleH = functions.textHeight(
        self.window.theme.TitleFont,
        boxTitleSize,
        locale.resolve(box.title or box.Title or ""),
        textWidth
    )
    local descH = 0
    local description = box.description or box.Description
    if description and description ~= "" then
        descH = functions.textHeight(self.window.theme.Font, boxDescSize, locale.resolve(description), textWidth)
    end
    local columnH = titleH + (if descH > 0 then 3 + descH else 0)
    local frameH = math.max(columnH, if hasIcon then boxIconSize else 0) + boxVerticalPad * 2
    return frameH, titleH, descH, columnH
end
-- Total height every box stacks to, so the content region knows when to start scrolling.
function Popup:_measureBoxes()
    local total = 0
    for index, box in self.boxes do
        total += (self:_measureBox(box))
        if index < #self.boxes then
            total += boxGap
        end
    end
    return total
end
-- Enter: darken the backdrop, drift the card up into place and fade everything in. No UIScale -
-- scaling the card scales its text, which reads as the font size settling after the reveal.
function Popup:_show()
    if not self.screenGui.Parent then
        return
    end
    hapticEngine.notify()
    variables.tweenService:Create(self.card, enterInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
    for _, entry in self._reveal do
        local info = if entry.instance == self.backdrop then backdropInfo else fadeLong
        variables.tweenService:Create(entry.instance, info, { [entry.prop] = entry.to }):Play()
    end
end
-- Exit: fade everything back out while the card drifts down a touch, then tear it all down.
function Popup:Close()
    if self._closed then
        return
    end
    self._closed = true
    local index = table.find(stack, self)
    if index then
        table.remove(stack, index)
    end
    for _, connection in self._connections do
        self.window:Disconnect(connection)
    end
    self._connections = {}
    if not self.screenGui.Parent then
        return
    end
    variables.tweenService:Create(self.card, fadeShort, { Position = UDim2.new(0.5, 0, 0.5, 10) }):Play()
    for _, entry in self._reveal do
        variables.tweenService:Create(entry.instance, fadeShort, { [entry.prop] = 1 }):Play()
    end
    task.delay(fadeShort.Time, function()
        self.window:DestroySubtree(self.screenGui)
    end)
end
return Popup
end
__ensureNode("Rayfield/components/progress")
__factories["Rayfield/components/progress"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- A progress bar: a title with a readout beside it and a filled track underneath. Read-only,
-- so it carries no flag and saves nothing. It takes a range the way the slider does, and it
-- borrows the slider's track wholesale - same SliderBackground, same SliderProgress fill, same
-- accent glow - so the two read as one family and a theme for one already fits the other.
local Progress = {}
Progress.__index = Progress
Progress.__type = "Progress"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local locale = require(utility.locale)
local rowHeight = 60
local trackHeight = 8
local inset = 20 -- left and right, matching the other elements' content inset
-- Stepped bars run a little thinner than a continuous one, so a row of them doesn't read as
-- heavy as a single solid track.
local stepHeight = 6
local stepGap = 6
local titleSize = 16
local readoutSize = 14
local readoutTransparency = 0.4
local fillInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- The slider's fill gradient, so a filled track looks the same in both elements.
local fillTransparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(1, 0),
})
-- The waiting sweep: the fill grows out from the left edge and empties back into it, over and
-- over. Roblox repeats and reverses it natively, so there is no loop of ours to run, nothing to
-- cancel by hand, and nothing left running once the window goes. It also never leaves the
-- track, so the fill's rounded ends are never clipped square against the track's own corner.
local sweepSeconds = 0.9
local sweepInfo = TweenInfo.new(sweepSeconds, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut, -1, true)
local function finite(value: unknown): number?
    local number = tonumber(value)
    if number == nil or number ~= number or math.abs(number) == math.huge then
        return nil
    end
    return number
end
function Progress.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    -- steps: the track becomes that many segments, and unless a range says otherwise the value
    -- counts them, so Set(3) on a 5-step bar means three done.
    local steps = finite(properties.steps or properties.Steps)
    steps = if steps and steps >= 2 then math.floor(steps) else nil
    local range = properties.range or properties.Range
    local min = finite(range and range[1]) or 0
    local max = finite(range and range[2]) or steps or 1
    if min > max then
        min, max = max, min
    end
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Progress",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        min = min,
        max = max,
        steps = steps,
        value = 0, -- settled by the Set below, once the range is in place
        -- a readout of your own, or a formatter for it; without either it's a percentage
        text = properties.text or properties.Text,
        format = properties.format or properties.Format,
        showValue = if properties.showValue == nil then true else properties.showValue == true,
        indeterminate = properties.indeterminate or properties.Indeterminate or false,
    }, Progress)
    self.value = self:_clamp(finite(properties.value or properties.Value) or min)
    self:_build()
    if self.description then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    return self
end
function Progress:_clamp(value: number): number
    return math.clamp(finite(value) or self.min, self.min, self.max)
end
-- Where the value sits in its range, 0 to 1. An empty range is a full bar, not a divide by zero.
function Progress:_ratio(): number
    local span = self.max - self.min
    if span <= 0 then
        return 1
    end
    return (self.value - self.min) / span
end
-- How many segments are filled at the current value.
function Progress:_filledSteps(): number
    local count = self.steps :: number
    return math.clamp(math.round(self:_ratio() * count), 0, count)
end
function Progress:_readout(): string
    if self.text then
        return locale.resolve(self.text)
    end
    if self.format then
        local ok, formatted = pcall(self.format, self.value, self.min, self.max)
        if ok and type(formatted) == "string" then
            return formatted
        end
    end
    -- a stepped bar counts its stages; a continuous one is a percentage
    if self.steps then
        return string.format("%d/%d", self:_filledSteps(), self.steps)
    end
    return string.format("%d%%", math.round(self:_ratio() * 100))
end
function Progress:_build()
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, rowHeight),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    -- Title row: name left, readout hard right, both centred on the same line
    self.container = self.window:Create("Frame", {
        Size = UDim2.new(0, 170, 0, titleSize),
        Position = UDim2.new(0, inset, 0, 20),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animation
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(250, titleSize),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = titleSize,
        AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.readout = self.window:Create("TextLabel", {
        Text = self:_readout(),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -inset, 0, 20),
        Size = UDim2.fromOffset(50, readoutSize),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = readoutSize,
        TextXAlignment = Enum.TextXAlignment.Right,
        Visible = self.showValue,
        -- Animation
        TextTransparency = 1, -- In = readoutTransparency
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    if self.steps then
        self:_buildSteps()
        return
    end
    -- Track, sized and coloured exactly like the slider's. No ClipsDescendants: the fill is
    -- kept inside the track by its own geometry instead, so its rounded ends stay round -
    -- a rectangular clip would square them off against the track's rounded corner.
    self.track = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -16),
        Size = UDim2.new(1, -inset * 2, 0, trackHeight),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    }, { BackgroundColor3 = "SliderBackground" })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.track,
    })
    self.fill = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromScale(if self.indeterminate then 0 else self:_ratio(), 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.track,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.fill,
    })
    self.window:Create("UIGradient", {
        Offset = Vector2.new(0, 0.5),
        Rotation = 2,
        Transparency = fillTransparency,
        Parent = self.fill,
    }, { Color = { "SliderProgress", functions.toColorSequence } })
    self.fillGlow = self.window:CreateGlow(self.fill, "AccentColor", 20, 1)
    if self.indeterminate then
        self:_startSweep()
    end
end
-- A row of segments in place of the track. Each fills whole, so the bar reads as a count of
-- stages rather than a distance travelled.
function Progress:_buildSteps()
    local count = self.steps :: number
    self.track = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -17),
        Size = UDim2.new(1, -inset * 2, 0, stepHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, stepGap),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.track,
    })
    self.stepFrames = {}
    for index = 1, count do
        -- the scale share, less this segment's cut of the gaps, so the row lands exactly full
        local segment = self.window:Create("Frame", {
            Size = UDim2.new(1 / count, -(stepGap * (count - 1)) / count, 1, 0),
            BorderSizePixel = 0,
            LayoutOrder = index,
            -- no literal colour: Create applies the theme first and plain properties second, so
            -- a white here would paint straight over SliderBackground and the empty segments
            -- would read white in every theme
            BackgroundTransparency = 1, -- In = 0
            Parent = self.track,
        }, { BackgroundColor3 = "SliderBackground" })
        self.window:Create("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = segment,
        })
        -- the filled face, laid over the empty one and faded in once its stage is reached
        local fill = self.window:Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            ZIndex = 2,
            BackgroundTransparency = 1, -- In = 0 once this stage is reached
            Parent = segment,
        })
        self.window:Create("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = fill,
        })
        -- no transparency ramp here: the slider fades its fill in over a long track, but across
        -- a segment this short the same ramp just washes it out to white
        self.window:Create("UIGradient", {
            Rotation = 90,
            Parent = fill,
        }, { Color = { "SliderProgress", functions.toColorSequence } })
        table.insert(self.stepFrames, { segment = segment, fill = fill })
    end
end
-- With no value to show, the fill grows from the left edge and empties back into it.
function Progress:_startSweep()
    if self._sweep or self.steps then
        return -- already sweeping, and a row of stages has nothing to sweep
    end
    self.fill.AnchorPoint = Vector2.new(0, 0.5)
    self.fill.Position = UDim2.fromScale(0, 0.5)
    self.fill.Size = UDim2.fromScale(0, 1)
    self._sweep = variables.tweenService:Create(self.fill, sweepInfo, { Size = UDim2.fromScale(1, 1) })
    self._sweep:Play()
end
function Progress:_stopSweep()
    if not self._sweep then
        return
    end
    self._sweep:Cancel()
    self._sweep = nil
    self.fill.AnchorPoint = Vector2.new(0, 0.5)
    self.fill.Position = UDim2.fromScale(0, 0.5)
end
function Progress:_render(animate: boolean?)
    self.readout.Text = self:_readout()
    if self.steps then
        -- while hidden every face is transparent; _setShown paints the right ones on the way in
        if not self._shown then
            return
        end
        local filled = self:_filledSteps()
        for index, step in self.stepFrames do
            local target = if index <= filled then 0 else 1
            if animate == false then
                step.fill.BackgroundTransparency = target
            else
                variables.tweenService:Create(step.fill, fillInfo, { BackgroundTransparency = target }):Play()
            end
        end
        return
    end
    local size = UDim2.fromScale(self:_ratio(), 1)
    if animate == false then
        self.fill.Size = size
    else
        variables.tweenService:Create(self.fill, fillInfo, { Size = size }):Play()
    end
end
-- Set the value. Outside the range it's clamped; anything that isn't a number reads as the floor.
function Progress:Set(value)
    self.value = self:_clamp(value)
    if self.indeterminate then
        self.indeterminate = false
        self:_stopSweep()
    end
    self:_render()
end
function Progress:Get(): number
    return self.value
end
-- Where the value sits in its range, 0 to 1.
function Progress:GetPercentage(): number
    return self:_ratio()
end
-- Move the range. The value comes with it, clamped into whatever the new range allows.
function Progress:SetRange(min, max)
    min = finite(min) or self.min
    max = finite(max) or self.max
    if min > max then
        min, max = max, min
    end
    self.min, self.max = min, max
    self.value = self:_clamp(self.value)
    self:_render()
end
-- Replace the readout with your own line, or pass nil to go back to the formatter/percentage.
function Progress:SetText(text)
    self.text = text
    self.readout.Text = self:_readout()
end
-- Swap between a real value and the waiting sweep.
function Progress:SetIndeterminate(state)
    state = state == true
    if state == self.indeterminate then
        return
    end
    self.indeterminate = state
    if state then
        self:_startSweep()
    else
        self:_stopSweep()
        self:_render(false)
    end
end
function Progress:_setShown(shown, animate)
    local w = self.window
    self._shown = shown
    w:_reveal(self.readout, { TextTransparency = if shown then readoutTransparency else 1 }, animate)
    if shown then
        w:_revealCommon(self, animate)
    else
        w:_hideCommon(self, animate)
    end
    if self.steps then
        local filled = self:_filledSteps()
        for index, step in self.stepFrames do
            w:_reveal(step.segment, { BackgroundTransparency = if shown then 0 else 1 }, animate)
            w:_reveal(step.fill, { BackgroundTransparency = if shown and index <= filled then 0 else 1 }, animate)
        end
        return
    end
    w:_reveal(self.track, { BackgroundTransparency = if shown then 0 else 1 }, animate)
    w:_reveal(self.fill, { BackgroundTransparency = if shown then 0 else 1 }, animate)
    w:_reveal(self.fillGlow, { Transparency = if shown then w.theme.AccentGlow else 1 }, animate)
end
function Progress:Remove()
    if self.Destroy then
        self:Destroy()
        return
    end
    self:_stopSweep()
    if self.descriptor then
        self.descriptor:Remove()
    end
    self.main:Destroy()
end
moveable(Progress)
return Progress
end
__ensureNode("Rayfield/components/search")
__factories["Rayfield/components/search"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Search: a pill that takes over the tab strip and searches every page at once. The Search
-- action toggles it; while open the tab selector hides and every content tab's elements are
-- gathered into one results page, filtered as you type. Closing puts everything back exactly
-- where it was. Values ported from the RF2 design (Window.Search).
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local constants = require(utility.constants)
local locale = require(utility.locale)
local action = require(script.Parent.action)
local search = {}
-- crossfade between the tab strip and the search pill, and the search parts fading in/out
local swapInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- resting/lit brightness for the Search action icon, matching the other topbar actions
local iconRest = 0.6
local iconLit = 0.2
-- Cache fields when search opens or the metadata changes. Keep them separate so
-- a fuzzy match can't start in one control's name and finish in another's.
local function unitFields(unit)
    local fields = {}
    local function add(text)
        if type(text) == "string" and text ~= "" then
            table.insert(fields, string.lower(text))
        end
    end
    local function localized(source)
        add(source)
        local translated = locale.resolve(source)
        if translated ~= source then
            add(translated)
        end
    end
    local function walk(element)
        if element._effectiveVisible == false then
            return
        end
        localized(element.name)
        localized(element.description)
        if type(element.aliases) == "table" then
            for _, alias in element.aliases do
                add(alias)
            end
        end
        if element.__type == "Group" then
            for _, child in element.elements do
                walk(child)
            end
        end
    end
    localized(unit.tab.name)
    walk(unit)
    return fields
end
-- For longer words, allow one missed, extra, replaced or transposed letter.
-- The first mismatch determines the only possible edit.
local function oneEdit(word, query)
    local delta = #word - #query
    if math.abs(delta) > 1 then
        return false
    end
    for i = 1, #query do
        if string.byte(word, i) ~= string.byte(query, i) then
            if delta == 1 then
                return string.sub(word, i + 1) == string.sub(query, i)
            elseif delta == -1 then
                return string.sub(word, i) == string.sub(query, i + 1)
            end
            return string.sub(word, i + 1) == string.sub(query, i + 1)
                or (
                    string.byte(word, i) == string.byte(query, i + 1)
                    and string.byte(word, i + 1) == string.byte(query, i)
                    and string.sub(word, i + 2) == string.sub(query, i + 2)
                )
        end
    end
    return true
end
-- Match characters in order, e.g. "wlkspd" in "Walk Speed".
local function matches(fields, query, characters, checkTypos)
    for _, field in fields do
        if string.find(field, query, 1, true) then
            return true
        end
        if checkTypos then
            for word in string.gmatch(field, "%a+") do
                if oneEdit(word, query) then
                    return true
                end
            end
        end
        local start = 1
        for index, character in characters do
            local _, last = string.find(field, character, start, true)
            if not last then
                break
            end
            if index == #characters then
                return true
            end
            start = last + 1
        end
    end
    return false
end
-- Every top-level element across the real content pages (the settings page and other
-- neglected tabs aren't pages you search). Sections are headers, so skip them.
local function collectUnits(window)
    local units = {}
    for _, tab in window.tabs do
        if tab.neglectSelector or tab.locked then
            continue
        end
        for _, element in tab.elements do
            if element.__type ~= "Section" then
                table.insert(units, element)
            end
        end
    end
    return units
end
-- Fade the pill's fill, stroke, shadow, icon and field in or out together.
local function setPillShown(window, shown, info)
    variables.tweenService
        :Create(window.searchPill, info, {
            BackgroundTransparency = if shown then 0.9 else 1,
        })
        :Play()
    variables.tweenService:Create(window.searchStroke, info, { Transparency = if shown then 0.85 else 1 }):Play()
    variables.tweenService:Create(window.searchShadow, info, { Transparency = if shown then 0.92 else 1 }):Play()
    variables.tweenService:Create(window.searchIcon, info, { ImageTransparency = if shown then 0.65 else 1 }):Play()
    variables.tweenService:Create(window.searchInput, info, { TextTransparency = if shown then 0.2 else 1 }):Play()
end
-- Show/hide the content tab pills as the strip swaps with the search field. The sidebar rail
-- isn't in the field's way, so it stays put and keeps showing where you were.
local function setTabsShown(window, shown, info)
    if window.layout.mode == "sidebar" then
        return
    end
    for _, tab in window.tabs do
        if not tab.neglectSelector and tab.topbarItem then
            tab:_applyVisual(
                if shown then (if window.selectedTab == tab then "selected" else "unselected") else "hidden",
                info
            )
        end
    end
end
-- Toggle each unit's visibility against the query. Empty query shows everything, so the
-- open field doubles as a browse-all-pages view.
local function applyFilter(window, query)
    query = string.lower(query or "")
    local characters = {}
    for character in string.gmatch(query, utf8.charpattern) do
        table.insert(characters, character)
    end
    local checkTypos = #query >= 5 and string.match(query, "^%a+$") ~= nil
    local anyVisible = false
    for _, entry in window._searchUnits do
        local match = entry.unit._effectiveVisible ~= false
            and (query == "" or matches(entry.fields, query, characters, checkTypos))
        entry.unit.main.Visible = match
        if entry.unit.descriptor then
            entry.unit.descriptor.main.Visible = match
        end
        anyVisible = anyVisible or match
    end
    window.searchEmpty.Visible = not anyVisible and query ~= ""
end
-- Pull every unit into the results page, remembering where each came from, and lay them out
-- grouped by page in creation order.
local function gatherUnits(window)
    window._searchUnits = {}
    local order = 0
    for _, unit in collectUnits(window) do
        order += 1
        local main = unit.main
        table.insert(window._searchUnits, {
            unit = unit,
            fields = unitFields(unit),
            homeParent = main.Parent,
            homeOrder = main.LayoutOrder,
        })
        main.LayoutOrder = order * 10
        main.Parent = window.searchPage
        main.Visible = true
        if unit.descriptor then
            unit.descriptor.main.LayoutOrder = order * 10 + 1
            unit.descriptor.main.Parent = window.searchPage
            unit.descriptor.main.Visible = unit._effectiveVisible ~= false
        end
    end
end
-- Put every unit back in the tab it came from, at its original order. Guards a unit whose
-- element was removed mid-search (its frame is gone).
local function restoreUnits(window)
    for _, entry in window._searchUnits do
        local unit = entry.unit
        if unit.main and unit.main.Parent then
            unit.main.LayoutOrder = entry.homeOrder
            unit.main.Parent = entry.homeParent
            unit.main.Visible = unit._effectiveVisible ~= false
        end
        if unit.descriptor and unit.descriptor.main and unit.descriptor.main.Parent then
            unit.descriptor.main.LayoutOrder = entry.homeOrder + 1
            unit.descriptor.main.Parent = entry.homeParent
            unit.descriptor.main.Visible = unit._effectiveVisible ~= false
        end
    end
    window._searchUnits = {}
end
-- A tab lock changes which controls belong in the results, including whole groups.
function search.regroup(window)
    if window._searching then
        restoreUnits(window)
        gatherUnits(window)
        applyFilter(window, window.searchInput.Text)
    end
end
function search.refresh(window)
    if not window._searching then
        return
    end
    for _, entry in window._searchUnits do
        entry.fields = unitFields(entry.unit)
    end
    applyFilter(window, window.searchInput.Text)
end
function search.open(window)
    -- minimised: the results page would render outside the collapsed bar and steal focus
    if window._searching or window.minimised or not window:_interactive() then
        return
    end
    for _, tab in window.tabs do
        if tab._folding then
            tab._folding:_finishFold()
        end
    end
    window._searching = true
    gatherUnits(window)
    applyFilter(window, "")
    window:_jumpTo(window.searchPage)
    -- strip swaps for the field
    setTabsShown(window, false, swapInfo)
    task.delay(swapInfo.Time, function()
        if window._searching and window.layout.mode ~= "sidebar" then
            window.tabList.Visible = false
        end
    end)
    window.searchPill.Visible = true
    setPillShown(window, true, swapInfo)
    window.searchInput:CaptureFocus()
    variables.tweenService:Create(window.searchAction.iconLabel, swapInfo, { ImageTransparency = iconLit }):Play()
end
-- config.showTabs: fade the tab strip back in (false when the caller hides the window).
-- config.jumpTo: the page to slide back to, or false to leave navigation to the caller.
function search.close(window, config)
    if not window._searching then
        return
    end
    config = config or {}
    window._searching = false
    window.searchInput.Text = ""
    window.searchInput:ReleaseFocus()
    window.searchEmpty.Visible = false
    restoreUnits(window)
    local target = if config.jumpTo == nil then window.selectedTab and window.selectedTab.tabPage else config.jumpTo
    if target then
        window:_jumpTo(target)
    end
    setPillShown(window, false, swapInfo)
    task.delay(swapInfo.Time, function()
        if not window._searching then
            window.searchPill.Visible = false
        end
    end)
    if config.showTabs then
        window.tabList.Visible = true
        setTabsShown(window, true, swapInfo)
    end
    variables.tweenService:Create(window.searchAction.iconLabel, swapInfo, { ImageTransparency = iconRest }):Play()
end
function search.toggle(window)
    if window._searching then
        search.close(window, { showTabs = true })
    else
        search.open(window)
    end
end
-- Keep the field in step with the rail: it sits over the card, so it's as wide as the card is.
function search.railWidth(window, width)
    if window.searchPill then
        window.searchPill.Size = UDim2.new(1, -(width + 30), 0, 35)
    end
end
function search.build(window)
    window._searching = false
    -- Results page: a page like a tab's, holding whatever the search gathers.
    window.searchPage = window:Create("ScrollingFrame", {
        Name = "Search",
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 68),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = 2000, -- sits after every tab page
        Parent = window.elements,
    })
    window:Create("UIListLayout", {
        Padding = UDim.new(0, 7),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = window.searchPage,
    })
    -- under a sidebar the field floats over the top of the card rather than replacing a strip,
    -- so the results start below where it lands instead of under it
    window:Create("UIPadding", {
        PaddingTop = UDim.new(0, if window.layout.mode == "sidebar" then 53 else 10),
        PaddingBottom = UDim.new(0, 33),
        Parent = window.searchPage,
    })
    -- Empty state, floated over the content area rather than in the results list so it centres
    -- cleanly. Only shown when a query matches nothing.
    window.searchEmpty = window:Create("TextLabel", {
        Name = "NoResults",
        Text = locale.t("No results"),
        FontFace = variables.brandFont(Enum.FontWeight.Medium),
        TextSize = 15,
        TextTransparency = 0.6,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.55, 0),
        Size = UDim2.fromOffset(200, 20),
        Visible = false,
        ZIndex = 3,
        Parent = window.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- Search pill: takes the tab strip's row, or the head of the content card when the tabs
    -- are down the side. Ported from Window.Search.
    local sidebarLayout = window.layout.mode == "sidebar"
    -- the strip's own row in the top layout; a hair inside the card's top edge in the sidebar,
    -- where search.railWidth keeps the width in step with the rail as it collapses
    local top = if sidebarLayout then window.layout.chromeHeight + 8 else window.layout.tabStripTop + 1
    window.searchPill = window:Create("Frame", {
        Name = "SearchBar",
        AnchorPoint = Vector2.new(if sidebarLayout then 1 else 0.5, 0),
        Position = UDim2.new(if sidebarLayout then 1 else 0.5, if sidebarLayout then -15 else 0, 0, top),
        Size = UDim2.new(1, if sidebarLayout then -(window.layout.railWidth + 30) else -35, 0, 35),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 10,
        BackgroundTransparency = 1, -- shown = 0.9
        Visible = false,
        Parent = window.main,
    })
    window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = window.searchPill,
    })
    window.searchStroke = window:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1,
        Transparency = 1, -- shown = 0.85
        Parent = window.searchPill,
    })
    window.searchShadow = window:Create("UIShadow", {
        BlurRadius = UDim.new(0, 20),
        Color = Color3.fromRGB(255, 255, 255),
        ZIndex = -1,
        Transparency = 1, -- shown = 0.92
        Parent = window.searchPill,
    })
    window.searchIcon = window:Create("ImageLabel", {
        Image = "rbxassetid://" .. tostring(constants.icons.search),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 15, 0.5, 1),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        ZIndex = 10,
        ImageTransparency = 1, -- shown = 0.65
        Parent = window.searchPill,
    }, { ImageColor3 = "ContentColor" })
    window.searchInput = window:Create("TextBox", {
        Text = "",
        PlaceholderText = locale.t("Search all pages"),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 40, 0.5, 0),
        Size = UDim2.new(1, -110, 0, 18),
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        ZIndex = 10,
        TextTransparency = 1, -- shown = 0.2
        Parent = window.searchPill,
    }, { TextColor3 = "ContentColor", FontFace = "Font", PlaceholderColor3 = "PlaceholderColor" })
    window:Connect(window.searchInput:GetPropertyChangedSignal("Text"), function()
        if window._searching then
            applyFilter(window, window.searchInput.Text)
        end
    end)
    -- Search action: last in the row (leftmost), toggles the field.
    window.searchAction = action.new(window, {
        name = "Search",
        icon = constants.icons.search,
        order = 4,
        callback = function()
            search.toggle(window)
        end,
    })
    -- keep the icon lit while the field is open, the way the settings cog stays lit on its page
    window.searchAction.isLit = function()
        return window._searching
    end
end
return search
end
__ensureNode("Rayfield/components/section")
__factories["Rayfield/components/section"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Section = {}
Section.__index = Section
Section.__type = "Section"
local variables = require(script.Parent.Parent.utility.variables)
local motion = TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local constants = require(script.Parent.Parent.utility.constants)
local flagNames = require(script.Parent.Parent.utility.flagNames)
local moveable = require(script.Parent.Parent.utility.moveable)
local locale = require(script.Parent.Parent.utility.locale)
function Section.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local collapsed = (properties.collapsed or properties.Collapsed) == true
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        collapsed = collapsed,
        collapsible = collapsed or (properties.collapsible or properties.Collapsible) == true,
        name = properties.name or properties.Name or "Section",
        icon = properties.icon or properties.Icon,
    }, Section)
    -- first element in a tab shouldn't get extra space above it, only sections that
    -- follow something. this section isn't registered yet so an empty list means first.
    local topSpace = if #self.tab.elements == 0 then 0 else 13
    self.main = self.window:Create(if self.collapsible then "TextButton" else "Frame", {
        Size = UDim2.new(1, -40, 0, 20 + topSpace),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    })
    if self.collapsible then
        self.main.Text = ""
        self.main.AutoButtonColor = false
        self._defaultCollapsed = self.collapsed
        self.value = self.collapsed
        self.forgetState = properties.forgetState or properties.ForgetState or tab.forgetState
        self.flag = properties.flag or properties.Flag or ("section_" .. flagNames.deriveFlagFromName(self.name))
        self.window:_registerControl(self)
        -- The list positions a fixed slot. Only the image inside it rotates.
        local slot = self.window:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(16, 16),
            LayoutOrder = 2,
            Parent = self.main,
        })
        self.chevron = self.window:Create("ImageLabel", {
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            Image = "rbxassetid://" .. tostring(constants.icons.chevron),
            ImageTransparency = 1,
            Rotation = if self.collapsed then 0 else 180,
            Parent = slot,
        }, { ImageColor3 = "ContentColor" })
        self.window:ConnectFor(self, self.main.MouseButton1Click, function()
            self:Toggle()
        end)
    end
    if topSpace > 0 then
        self.window:Create("UIPadding", {
            PaddingTop = UDim.new(0, topSpace),
            Parent = self.main,
        })
    end
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = self.main,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animation
            ImageTransparency = 1, -- In = 0.65
            Parent = self.main,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        -- Configurables
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(0, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 15,
        AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0.6
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    return self
end
-- Temporarily give the header and its rows one clipped layout slot. Keeping the
-- header in the slot accounts for the last list gap, even at zero body height.
function Section:_beginFold()
    local host = self.tab
    local padding = (host.tabPageLayout or host.layout).Padding
    local rows = { self.main }
    local closed = self.main.Size.Y.Offset
    local height = closed
    local function include(frame)
        if frame.Visible then
            table.insert(rows, frame)
            height += padding.Offset + frame.AbsoluteSize.Y
        end
    end
    local first = assert(table.find(host.elements, self), "Section is no longer in its container")
    for index = first + 1, #host.elements do
        local child = host.elements[index]
        if child.__type == "Section" then
            break
        end
        include(child.main)
        if child.descriptor then
            include(child.descriptor.main)
        end
    end
    local clip = Instance.new("Frame")
    clip.Name = "SectionFold"
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true
    clip.LayoutOrder = self.main.LayoutOrder
    clip.Size = UDim2.new(1, 0, 0, if self.collapsed then height else closed)
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = padding
    layout.Parent = clip
    clip.Parent = host.tabPage
    for _, row in rows do
        row.Parent = clip
    end
    self._fold = { clip = clip, rows = rows, closed = closed, height = height }
    host._folding = self
end
function Section:_finishFold()
    local fold = self._fold
    if not fold then
        return
    end
    self._fold = nil
    self.tab._folding = nil
    fold.connection:Disconnect()
    fold.tween:Cancel()
    fold.arrow:Cancel()
    self.chevron.Rotation = if self.collapsed then 0 else 180
    for _, row in fold.rows do
        if row.Parent == fold.clip then
            row.Parent = self.tab.tabPage
        end
    end
    fold.clip:Destroy()
    self.tab:_refreshVisibility()
end
function Section:_animateFold()
    local host = self.tab
    if not self._fold then
        -- Expansion needs real rows for measurement. Collapse keeps the current
        -- rows visible until the clip has covered them.
        if not self.collapsed then
            host:_refreshVisibility()
        end
        self:_beginFold()
    else
        self._fold.connection:Disconnect()
        self._fold.tween:Cancel()
        self._fold.arrow:Cancel()
    end
    local fold = self._fold
    local target = if self.collapsed then fold.closed else fold.height
    local tween = variables.tweenService:Create(fold.clip, motion, { Size = UDim2.new(1, 0, 0, target) })
    fold.tween = tween
    fold.arrow = variables.tweenService:Create(self.chevron, motion, { Rotation = if self.collapsed then 0 else 180 })
    fold.connection = tween.Completed:Connect(function()
        if self._fold == fold and fold.tween == tween then
            self:_finishFold()
        end
    end)
    fold.arrow:Play()
    tween:Play()
end
function Section:SetCollapsed(collapsed)
    if self._destroyed or not self.collapsible or typeof(collapsed) ~= "boolean" or self.collapsed == collapsed then
        return
    end
    local active = self.tab._folding
    if active and active ~= self then
        active:_finishFold()
    end
    self.collapsed = collapsed
    self.value = collapsed
    if
        self.window.settings.reducedMotion
        or self.window.hidden
        or self.window._loading
        or self.window._searching
        or not self.main.Visible
    then
        self:_finishFold()
        self.chevron.Rotation = if collapsed then 0 else 180
        self.tab:_refreshVisibility()
    else
        self:_animateFold()
    end
    self.window:_persist(self)
end
Section.Set = Section.SetCollapsed
function Section:IsCollapsed()
    return self.collapsed
end
function Section:Collapse()
    self:SetCollapsed(true)
end
function Section:Expand()
    self:SetCollapsed(false)
end
function Section:Toggle()
    self:SetCollapsed(not self.collapsed)
end
function Section:_setShown(shown, animate)
    local w = self.window
    w:_reveal(self.title, { TextTransparency = if shown then 0.6 else 1 }, animate)
    if self.chevron then
        w:_reveal(self.chevron, { ImageTransparency = if shown then 0.6 else 1 }, animate)
    end
    if self.iconLabel then
        w:_reveal(self.iconLabel, { ImageTransparency = if shown then 0.65 else 1 }, animate)
    end
end
moveable(Section)
return Section
end
__ensureNode("Rayfield/components/sidebar")
__factories["Rayfield/components/sidebar"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- The sidebar layout's rail: a scrolling column of tab rows down the left, with the signed-in
-- player at its base. The rail owns its own width, so it also sizes what that width displaces -
-- the content card and the fade over it. Values ported from RF2-Sidebar.Window.Sidebar.
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local image = require(utility.image)
local locale = require(utility.locale)
local tabSelector = require(script.Parent.tabSelector)
local search = require(script.Parent.search)
local sidebar = {}
-- The profile line's resting brightness, matching the topbar's title over subtitle.
local nameTransparency = 0
local subtitleTransparency = 0.7
local avatarPlateTransparency = 0.95
-- Settling the profile in or out from the settings switch. Quint Out, like every other
-- settle in the window.
local settleInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- Whether this window has a profile block to show at all: sidebar layout, a real player, and
-- the user hasn't turned it off.
local function profileVisible(window)
    return window.layout.mode == "sidebar"
        and window.profile ~= nil
        and window.settings.showProfile
        and variables.localPlayer ~= nil
end
local function buildProfile(window, layout)
    local player = variables.localPlayer
    if not player then
        return -- no player to show (Studio server view, or a headless run)
    end
    window.profile = window:Create("Frame", {
        Name = "Profile",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.fromScale(0.5, 1),
        Size = UDim2.new(1, 0, 0, layout.footerHeight),
        BackgroundTransparency = 1,
        Parent = window.sidebar,
    })
    window.profileContainer = window:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, layout.rowInset, 0.5, 0),
        Size = UDim2.new(1, -layout.rowInset, 1, 0),
        BackgroundTransparency = 1,
        Parent = window.profile,
    })
    window.profileLayout = window:Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = window.profileContainer,
    })
    -- headshots resolve to a local getcustomasset file in secure mode, fetched async, so it can
    -- land after this builds - hence the onReady that fills it in once it's there
    window.profileAvatar = window:Create("ImageLabel", {
        Name = "Avatar",
        Image = image.avatar(player.UserId, function(uri)
            if window.profileAvatar and not window.unloaded then
                image.assign(window.profileAvatar, "Image", uri)
            end
        end),
        Size = UDim2.fromOffset(layout.avatarSize, layout.avatarSize),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        -- Animation
        BackgroundTransparency = 1, -- In = 0.95
        ImageTransparency = 1, -- In = 0
        Parent = window.profileContainer,
    })
    window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = window.profileAvatar,
    })
    window.profileLabels = window:Create("Frame", {
        Size = UDim2.fromOffset(50, layout.avatarSize),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = window.profileContainer,
    })
    window:Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = window.profileLabels,
    })
    window.profileName = window:Create("TextLabel", {
        Text = player.DisplayName,
        Size = UDim2.fromOffset(50, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = window.profileLabels,
    }, { TextColor3 = "TitlingColor", FontFace = "Font" })
    -- The dev's line under the name. Nothing set means the name stands on its own rather than
    -- inventing a second line to fill the space.
    window.profileSubtitle = window:Create("TextLabel", {
        Text = "",
        Size = UDim2.fromOffset(50, 14),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        Visible = false,
        -- Animation
        TextTransparency = 1, -- In = 0.7
        Parent = window.profileLabels,
    }, { TextColor3 = "TitlingColor", FontFace = "Font" })
end
-- Build the rail and hand back the scrolling frame the tab rows live in. The window keeps it
-- as `tabList`, the same name the top strip uses, so everything downstream is layout-blind.
function sidebar.build(window, layout)
    window.sidebar = window:Create("Frame", {
        Name = "Sidebar",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(0, layout.railWidth, 1, -layout.chromeHeight),
        BackgroundTransparency = 1,
        Visible = false, -- In = true
        Parent = window.main,
    })
    window.tabList = window:Create("ScrollingFrame", {
        Name = "Tabs",
        Active = true,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 0,
        ScrollBarImageTransparency = 1,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
        Parent = window.sidebar,
    })
    -- the scroller clips, and the selected row's stroke and glow reach past its own box, so
    -- the column is inset the way a tab page insets its elements
    window:Create("UIPadding", {
        PaddingTop = UDim.new(0, layout.railPadding),
        PaddingBottom = UDim.new(0, layout.railPadding),
        Parent = window.tabList,
    })
    window.tabListLayout = window:Create("UIListLayout", {
        Padding = UDim.new(0, layout.rowSpacing),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = window.tabList,
    })
    buildProfile(window, layout)
    sidebar.reflowProfile(window)
end
-- Give the rows back the height the profile isn't using (and vice versa), so a hidden profile
-- leaves no dead strip at the base of the rail.
function sidebar.reflowProfile(window)
    local layout = window.layout
    local shown = profileVisible(window)
    if window.profile then
        window.profile.Visible = shown
    end
    window.tabList.Size = UDim2.new(1, 0, 1, if shown then -layout.footerHeight else 0)
end
-- Take the rail's width, and size what it displaces with it. The card and its fade start where
-- the rail ends, so all three move together or the seam shows.
function sidebar.applyWidth(window, width)
    local layout = window.layout
    window.sidebar.Size = UDim2.new(0, width, 1, -layout.chromeHeight)
    window.elements.Size = UDim2.new(1, -width, 1, -layout.chromeHeight)
    window.bottomFade.Size = UDim2.new(1, -width, layout.fadeSize.Y.Scale, layout.fadeSize.Y.Offset)
    search.railWidth(window, width)
    local collapsed = width < (layout.railWidth :: number)
    for _, tab in window.tabs do
        if not tab.neglectSelector then
            tabSelector.setRowCollapsed(tab, collapsed, layout)
        end
    end
    if window.profileContainer then
        window.profileContainer.Position = UDim2.new(0, if collapsed then 0 else layout.rowInset, 0.5, 0)
        window.profileContainer.Size = UDim2.new(1, if collapsed then 0 else -layout.rowInset, 1, 0)
        window.profileLayout.HorizontalAlignment = if collapsed
            then Enum.HorizontalAlignment.Center
            else Enum.HorizontalAlignment.Left
        window.profileLabels.Visible = not collapsed
    end
end
-- Fade the profile with the rest of the window's chrome. Nil tweenInfo snaps.
function sidebar.setProfileShown(window, shown, tweenInfo)
    if not window.profile or not window.profile.Visible then
        return
    end
    local targets = {
        [window.profileAvatar] = {
            ImageTransparency = if shown then 0 else 1,
            BackgroundTransparency = if shown then avatarPlateTransparency else 1,
        },
        [window.profileName] = { TextTransparency = if shown then nameTransparency else 1 },
        [window.profileSubtitle] = { TextTransparency = if shown then subtitleTransparency else 1 },
    }
    for instance, properties in targets do
        if tweenInfo then
            variables.tweenService:Create(instance, tweenInfo, properties):Play()
        else
            for property, value in properties do
                instance[property] = value
            end
        end
    end
end
-- Flip the profile on or off from settings. It fades out before it goes, and the rows only take
-- its height once it's actually gone, so neither end of the switch snaps.
function sidebar.setProfileEnabled(window, enabled)
    if not window.profile then
        window.settings.showProfile = enabled
        return
    end
    if enabled then
        window.settings.showProfile = true
        sidebar.reflowProfile(window)
        sidebar.setProfileShown(window, true, settleInfo)
        return
    end
    -- still on for the length of the fade, so setProfileShown has something to animate
    sidebar.setProfileShown(window, false, settleInfo)
    task.delay(settleInfo.Time, function()
        if window.unloaded or window.settings.showProfile then
            return -- turned back on mid-fade
        end
        sidebar.reflowProfile(window)
    end)
    window.settings.showProfile = false
end
-- Set the line under the player's name. Empty (or nil) drops the line entirely.
function sidebar.setSubtitle(window, text)
    if not window.profileSubtitle then
        return
    end
    local resolved = if type(text) == "string" and text ~= "" then locale.resolve(text) else nil
    window.profileSubtitle.Text = resolved or ""
    window.profileSubtitle.Visible = resolved ~= nil
end
return sidebar
end
__ensureNode("Rayfield/components/slider")
__factories["Rayfield/components/slider"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Slider = {}
Slider.__index = Slider
Slider.__type = "Slider"
-- Utility
local utility = script.Parent.Parent.utility
local valueEvents = require(utility.valueEvents)
-- Variables
local variables = require(utility.variables)
local pointerDrag = require(utility.pointerDrag)
local functions = require(utility.functions)
local odometer = require(utility.odometer)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
-- Decimal places implied by an increment (0.1 -> 1, 0.25 -> 2, 1 -> 0). Used so
-- the readout formats mid-roll floats to the same precision as landed values.
-- Checks against the nearest whole number at each scale so float error can't
-- inflate the count (0.07 * 10 is 0.7000000000000001, still 2 decimals).
local function decimalsOf(step)
    local decimals = 0
    while decimals < 6 do
        local scaled = step * 10 ^ decimals
        if math.abs(scaled - math.round(scaled)) < 1e-9 then
            break
        end
        decimals += 1
    end
    return decimals
end
-- snap onto the increment grid anchored at range[1], so both endpoints stay reachable
-- (a zero-anchored grid cant express range = {0.5, 2.5} with increment 1)
local function snapTo(range, increment, value)
    local snapped = range[1] + math.round((value - range[1]) / increment) * increment
    return math.clamp(snapped, range[1], range[2])
end
local tweenInfo = TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local heldInfo = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
local followInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- Below this element width we reflow to the stacked layout (title/value on top, full-width
-- track under it) so the slider stays usable in a narrow column or small window instead of
-- overlapping. Sits well below a full-width slider (~435) - including the slightly narrower
-- width it has before the window's intro grow finishes - and well above a grid column (~180),
-- so those two cases land cleanly on either side and open/close transients never straddle it.
local narrowWidth = 300
-- The pill's two sizes: at rest, and while it's held. Where the pill sits depends on how wide it
-- currently is, so the sizes live next to the geometry that reads them.
local handleRest = Vector2.new(35, 20)
local handleHeld = Vector2.new(41, 22)
-- Where the fill ends, and where the pill sits on the end of it.
--
-- The fill used to run to a plain fraction of the track with the pill hanging off its edge by a
-- fixed amount. That puts the pill outside the track at both ends: past the end at the top of the
-- range, and before the start at the bottom, where the fill has no width at all. A full-width
-- slider has enough margin either side to hide it. A grid column does not, and the pill draws over
-- the card beside it.
--
-- Both are inset by the pill instead, and by half of it where the fill is concerned. At the top of
-- the range the fill is the whole track, so the bar reads as full with the pill on the end of it.
-- At the bottom the fill reaches the middle of the pill, so the pill has green behind its left half
-- and nothing pokes out beside it. The pill lands inside the track at both ends, which is the point.
--
-- How far the two of them reach past the fill's fraction of the track: the whole pill at the bottom
-- of the range, none of it at the top. Whole pixels, because a UDim offset is, and they split this
-- one number between them rather than each halving the pill on its own - rounded apart they'd land
-- a pixel out and hang the pill over the end after all.
-- The pill's centre rides the fill's edge and maps straight onto the track, so at either end
-- half of it hangs past the track the way the design has it. Scale rather than pixels: the fill
-- and the pill read the same ratio, so they can't round apart and drift by a pixel.
local function fillSize(ratio: number): UDim2
    return UDim2.new(ratio, 0, 1, 0)
end
-- The pill sits centred on the fill's leading edge, and it lives inside the fill, so it tracks
-- the value without a position of its own: the fill resizes and carries it. Centred means half
-- of it is past the fill, which at either end of the range is half a pill past the track.
local function handleOffset(): UDim2
    return UDim2.new(1, 0, 0.5, 0)
end
-- The pointer maps over the whole track, because the pill's centre does too. Clamping covers
-- the ends, where half the pill sits past the track.
local function ratioFromPointer(x: number, left: number, travel: number): number
    return math.clamp((x - left) / travel, 0, 1)
end
function Slider.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Slider",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState,
        range = properties.range or properties.Range or { 0, 100 },
        increment = properties.increment or properties.Increment or 1,
        suffix = properties.suffix or properties.Suffix or "",
        callback = properties.callback or properties.Callback or function() end,
        dragging = false,
        minimal = properties.minimal or properties.Minimal or false, -- track only, no name/value
        -- Where the pill is headed, which is where it already sits outside a drag
        _handleWidth = handleRest.X,
    }, Slider)
    -- catch a malformed range up front, before the clamp/snap math throws something cryptic
    assert(
        typeof(self.range) == "table" and typeof(self.range[1]) == "number" and typeof(self.range[2]) == "number",
        "A slider range needs two numbers, like { 0, 100 }."
    )
    -- keep range ascending and increment positive so the clamp/snap math stays sane
    if self.range[1] > self.range[2] then
        self.range = { self.range[2], self.range[1] }
    end
    if self.increment <= 0 then
        self.increment = 1
    end
    self.value = if (properties.value or properties.Value) ~= nil
        then (properties.value or properties.Value)
        elseif (properties.currentValue or properties.CurrentValue) ~= nil then (
            properties.currentValue or properties.CurrentValue
        )
        else self.range[1]
    -- snap + clamp the starting value the same way Set does, so the stored value
    -- and the bar never disagree (and a bad initial value can't be saved)
    self.value = snapTo(self.range, self.increment, self.value)
    self._decimals = decimalsOf(self.increment)
    self.flag = properties.flag
        or properties.Flag
        or (not self.forgetState and functions.deriveFlagFromName(self.name) or nil)
    self.window:_registerControl(self)
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 65),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self._lastValue = self.value
    -- minimal is just the track (built below); skip the whole title/value block
    if not self.minimal then
        self:_buildLabel()
    end
    -- Right: the track
    self.track = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(222, 14),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    }, { BackgroundColor3 = "SliderBackground" })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 13),
        Parent = self.track,
    })
    self.progress = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.track,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(0, 13),
        Parent = self.progress,
    })
    self.window:Create("UIGradient", {
        Offset = Vector2.new(0, 0.5),
        Rotation = 2,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Parent = self.progress,
    }, { Color = { "SliderProgress", functions.toColorSequence } })
    -- Green glow behind the filled progress (revealed on show)
    self.progressGlow = self.window:CreateGlow(self.progress, "AccentColor", 20, 1)
    -- Handle blob: solid white at rest, ghosts + grows a stroke while held
    self.handle = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = handleOffset(), -- rides the fill's edge, see fillSize
        Size = UDim2.fromOffset(handleRest.X, handleRest.Y),
        BorderSizePixel = 0,
        ZIndex = 50,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.progress,
    }, { BackgroundColor3 = "SliderHandle" })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.handle,
    })
    -- White glow behind the drag handle (revealed on show)
    self.handleGlow = self.window:CreateGlow(self.handle, Color3.fromRGB(255, 255, 255), 10, 1)
    self.handleStroke = self.window:Create("UIStroke", {
        Transparency = 1, -- 0.6 while held
        Parent = self.handle,
    }, { Color = "SliderStroke" })
    self.interact = self.window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextTransparency = 1,
        ZIndex = 10,
        Parent = self.track,
    })
    -- Subtle hover on the slider track itself, not the whole element row
    self.window:ConnectFor(self, self.main.MouseEnter, function()
        if not self.window:_interactive() then
            return -- window still revealing/hiding: dont light up mid-animation
        end
        variables.tweenService
            :Create(self.track, tweenInfo, { BackgroundColor3 = self.window.theme.SliderBackgroundHover })
            :Play()
    end)
    self.window:ConnectFor(self, self.main.MouseLeave, function()
        variables.tweenService
            :Create(self.track, tweenInfo, { BackgroundColor3 = self.window.theme.SliderBackground })
            :Play()
    end)
    self.window:ConnectFor(self, self.interact.InputBegan, function(input)
        if self.dragging then
            return
        end
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            hapticEngine.click()
            self.dragging = true
            self:_setHeld(true)
            pointerDrag(self, input, Slider._updateFromPointer)
        end
    end)
    if self.description and not self.minimal then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    -- pick wide vs stacked from the real width, and keep it in sync if that width changes
    -- (column resolves its size a frame after we build, and windows can be small)
    self.window:ConnectFor(self, self.main:GetPropertyChangedSignal("AbsoluteSize"), function()
        -- Ignore the transient widths the window sweeps through as it collapses/grows on
        -- hide/show/minimise, so the slider just keeps the mode it settled on while visible.
        -- The one time we DO want a hidden-window reflow is the initial layout pass before the
        -- first open (the element sizes to its real/column width while the window's still
        -- hidden) - so only block hidden reflows once the window has been shown at least once.
        if self.window.animating or (self.window.hidden and self.window.hasShownOnce) then
            return
        end
        self:_applyLayout()
    end)
    self:_applyLayout()
    if self.minimal then
        -- bare: no title/value, keep the compact 41px height so it lines up with
        -- buttons/toggles/stats, and let the track fill the bar
        self.main.Size = UDim2.new(1, -20, 0, 41)
        self.track.AnchorPoint = Vector2.new(0.5, 0.5)
        self.track.Position = UDim2.new(0.5, 0, 0.5, 0)
        self.track.Size = UDim2.new(1, -30, 0, 14)
    end
    self:_renderProgress()
    return self
end
-- The title + value block: the left column in the wide layout, the top row in the narrow
-- one. A minimal slider skips this entirely and shows only the track.
function Slider:_buildLabel()
    -- Left: title (+ icon) stacked over the value
    self.container = self.window:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 20, 0.5, 0),
        Size = UDim2.fromOffset(170, 33),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.main,
    })
    self.containerLayout = self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.container,
    })
    self.titleContainer = self.window:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = self.container,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.titleContainer,
    })
    -- narrow layout puts title + value on one row; this fills the title so the value
    -- gets pushed to the right. wide layout sets it back to None (title over value).
    self.titleFlex = self.window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.None,
        Parent = self.titleContainer,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 5,
            -- Animation
            ImageTransparency = 1, -- In = 0
            Parent = self.titleContainer,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.new(1, 0, 0, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, -- ellipsize instead of wrapping when the column's tight
        RichText = true,
        LayoutOrder = 1,
        ZIndex = 5,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = self.titleContainer,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- shrink to share the title row with the icon when space is tight
    self.window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.title,
    })
    -- Odometer readout: host frame in place of the old label; the odometer lays
    -- its per-digit reels out inside it, left-aligned under the title.
    self.valueHost = self.window:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 6,
        LayoutOrder = 1, -- sits under the title (wide) / right of it (narrow)
        Parent = self.container,
    })
    self.valueOdo = odometer.new(self.window, self.valueHost, {
        textSize = 15,
        alignment = Enum.HorizontalAlignment.Left,
        transparency = 1, -- revealed to 0.3 on show
        duration = 0.28, -- snappy roll on :Set; drag snaps instead (stays glued to the handle)
    })
    self.valueOdo:snap(self:_format(self.value))
end
-- Set the element height, keeping the width alone when a horizontal group owns it
-- (_widthManaged): there the stack freezes us to _minWidth and wraps, so we must not
-- stomp the X it set. Standalone we take the usual full width.
function Slider:_setMainHeight(height)
    if self._widthManaged then
        self.main.Size = UDim2.new(self.main.Size.X.Scale, self.main.Size.X.Offset, 0, height)
    else
        self.main.Size = UDim2.new(1, -20, 0, height)
    end
end
-- wide: title over value on the left, fixed track on the right.
-- narrow: title + value share the top row (value pushed right), full-width track below.
-- Chosen from the slider's real width, so a slider in a narrow column (a grid) stacks while a
-- full-width one stays wide. The AbsoluteSize handler that calls this ignores the transient
-- widths the window sweeps through as it opens/closes, so this only ever runs on a settled
-- width (see the guard where it's connected).
function Slider:_applyLayout()
    if self.minimal then
        return -- bare mode has a fixed slim layout, nothing to reflow
    end
    local width = self.main.AbsoluteSize.X
    local mode = if width > 0 and width < narrowWidth then "narrow" else "wide"
    if self._layoutMode == mode then
        return
    end
    self._layoutMode = mode
    if mode == "narrow" then
        self:_setMainHeight(70)
        self.container.AnchorPoint = Vector2.new(0, 0)
        self.container.Position = UDim2.new(0, 20, 0, 14)
        self.container.Size = UDim2.new(1, -40, 0, 16)
        self.containerLayout.FillDirection = Enum.FillDirection.Horizontal
        self.titleFlex.FlexMode = Enum.UIFlexMode.Fill -- title grows, value hugs the right
        self.valueHost.AutomaticSize = Enum.AutomaticSize.X
        self.valueHost.Size = UDim2.new(0, 0, 0, 16)
        self.track.AnchorPoint = Vector2.new(0.5, 1)
        self.track.Position = UDim2.new(0.5, 0, 1, -14)
        self.track.Size = UDim2.new(1, -30, 0, 14)
    else
        self:_setMainHeight(65)
        self.container.AnchorPoint = Vector2.new(0, 0.5)
        self.container.Position = UDim2.new(0, 20, 0.5, 0)
        self.container.Size = UDim2.new(0, 170, 0, 33)
        self.containerLayout.FillDirection = Enum.FillDirection.Vertical
        self.titleFlex.FlexMode = Enum.UIFlexMode.None
        self.valueHost.AutomaticSize = Enum.AutomaticSize.None
        self.valueHost.Size = UDim2.new(1, 0, 0, 16)
        self.track.AnchorPoint = Vector2.new(1, 0.5)
        self.track.Position = UDim2.new(1, -15, 0.5, 0)
        self.track.Size = UDim2.new(0, 222, 0, 14)
    end
end
function Slider:_format(value)
    local text = string.format("%." .. self._decimals .. "f", value)
    if self.suffix ~= "" then
        return text .. " " .. self.suffix
    end
    return text
end
-- The one place the track's width and the pill's are read together: how far the pill insets the
-- fill and the pointer, and the room its centre has left to travel. The fill, the pill and the
-- pointer mapping all take these, so they can't come to different answers about the same two
-- numbers. A track too narrow to hold the pill has no travel to give, and neither has one that
-- hasn't been laid out yet - _updateFromPointer turns both away below rather than map onto nothing,
-- which is why neither the fill, the pill nor the pointer needs a guard of its own.
--
-- Travel is the whole track: the pill's centre reaches both ends and half of it hangs past.
function Slider:_pillTravel()
    return math.max(self.track.AbsoluteSize.X, 0)
end
function Slider:_renderProgress(info)
    local span = self.range[2] - self.range[1]
    local ratio = if span ~= 0 then math.clamp((self.value - self.range[1]) / span, 0, 1) else 0
    local size = fillSize(ratio)
    if info then
        variables.tweenService:Create(self.progress, info, { Size = size }):Play()
    else
        self.progress.Size = size
    end
end
function Slider:_updateFromPointer(touchPosition)
    local travel = self:_pillTravel()
    if travel <= 0 then
        return
    end
    local position = touchPosition or variables.userInputService:GetMouseLocation()
    local ratio = ratioFromPointer(position.X, self.track.AbsolutePosition.X, travel)
    local value = snapTo(self.range, self.increment, self.range[1] + ratio * (self.range[2] - self.range[1]))
    if value ~= self.value then
        self.value = value
        if self.valueOdo then
            self.valueOdo:snap(self:_format(value)) -- glued to the handle: no roll mid-drag
        end
        self._lastValue = value
        self:_renderProgress(followInfo)
        valueEvents.changed(self)
        self:_fireCallback(value)
    end
end
-- shared release path: InputEnded and window focus loss both land here
function Slider:_endDrag()
    if not self.dragging then
        return
    end
    self.dragging = false
    self:_setHeld(false)
    if self._dragConnection then
        self._dragConnection:Disconnect()
        self._dragConnection = nil
    end
    local span = self.range[2] - self.range[1]
    self.window:_siaUsed(self, "set", if span > 0 then (self.value - self.range[1]) / span else 0)
    self.window:_persist(self)
end
-- Two tweens run over the pill during a drag: this one growing it, and the one _renderProgress
-- starts to follow the value. Roblox cancels an earlier tween when a later one takes the same
-- property, so if both wrote Position the first drag update would kill the grow halfway and leave
-- the pill at an in-between size. They're split by property instead: the held state owns Size and
-- the transparencies, _renderProgress owns Position and the fill. Handing the move over here keeps
-- that true while still putting the pill where its new width wants it.
function Slider:_setHeld(held)
    -- the press already fires with dragging true (the flag is set before the value lands), so
    -- only the release needs a call of its own: it's the one that says the gesture is over.
    -- _endDrag guards on self.dragging, so this can only follow a real drag.
    if not held then
        self:_fireCallback(self.value)
    end
    local target = if held then handleHeld else handleRest
    self._handleWidth = target.X
    variables.tweenService
        :Create(self.handle, heldInfo, {
            Size = UDim2.fromOffset(target.X, target.Y),
            BackgroundTransparency = if held then 0.7 else 0,
        })
        :Play()
    variables.tweenService:Create(self.handleStroke, heldInfo, { Transparency = if held then 0.6 else 1 }):Play()
    self:_renderProgress(heldInfo)
end
-- pcall + debounced error-flash via Window:_runGuarded (fires every drag frame). The second
-- argument says whether the handle is still down, so a callback can show a preview while the
-- value is moving and commit once it settles.
function Slider:_fireCallback(value)
    self.window:_runGuarded(self, self.callback, value, self.dragging == true)
end
function Slider:Set(value, skipCallback)
    value = snapTo(self.range, self.increment, value)
    self.value = value
    if self.valueOdo then
        self.valueOdo:to(self:_format(value), value >= (self._lastValue or value))
    end
    self._lastValue = value
    self:_renderProgress(tweenInfo)
    valueEvents.changed(self, skipCallback)
    if not skipCallback then
        self:_fireCallback(value)
        self.window:_persist(self)
    end
end
-- glows delayed so they don't float in before the bar during the window-open fade
local sliderGlowReveal = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, 0.35)
function Slider:_setShown(shown, animate)
    local w = self.window
    if shown then
        w:_revealCommon(self, animate)
        w:_reveal(self.track, { BackgroundTransparency = 0 }, animate)
        w:_reveal(self.progress, { BackgroundTransparency = 0 }, animate)
        w:_reveal(self.handle, { BackgroundTransparency = 0 }, animate)
        if self.valueOdo then
            self.valueOdo:reveal(0.3, animate)
        end
        -- soften the accent bloom on light themes (AccentGlow) but never below the default 0.55
        w:_reveal(self.progressGlow, { Transparency = math.max(0.55, w.theme.AccentGlow) }, animate, sliderGlowReveal)
        w:_reveal(self.handleGlow, { Transparency = 0.8 }, animate, sliderGlowReveal)
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.track, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.progress, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.handle, { BackgroundTransparency = 1 }, animate)
        if self.valueOdo then
            self.valueOdo:reveal(1, animate)
        end
        w:_reveal(self.progressGlow, { Transparency = 1 }, animate, sliderGlowReveal)
        w:_reveal(self.handleGlow, { Transparency = 1 }, animate, sliderGlowReveal)
    end
end
-- Re-apply the accent glow strength on a runtime ChangeTheme (fill/handle/track ride
-- themeProperties). Called on the visible tab only.
function Slider:_refreshTheme()
    variables.tweenService
        :Create(
            self.progressGlow,
            TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Transparency = math.max(0.55, self.window.theme.AccentGlow) }
        )
        :Play()
end
-- Room the slider needs in a row: its narrow layout puts title + value on the top row,
-- so that has to fit, and we floor it so the track underneath stays draggable.
function Slider:_minWidth()
    if self.minimal then
        return 100 -- a slim bar: side padding + a usable minimum track
    end
    local w = 40 -- container inset, 20 each side
    if self.icon then
        w += 22 -- 16 icon + 6 gap
    end
    -- measure what actually renders: the title shows the translated string
    w += functions.textWidth(self.window.theme.Font, 16, locale.resolve(self.name))
    w += 12 -- gap before the value
    w += functions.textWidth(self.window.theme.Font, 15, self:_format(self.value))
    return math.max(w, 160)
end
moveable(Slider)
lockable(Slider)
return Slider
end
__ensureNode("Rayfield/components/stat")
__factories["Rayfield/components/stat"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Statistic = {}
Statistic.__index = Statistic
Statistic.__type = "Statistic"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local odometer = require(utility.odometer)
local moveable = require(utility.moveable)
local constants = require(utility.constants)
local locale = require(utility.locale)
local log = require(utility.log)
-- Accent gradients per direction (fill drives the card + glow, stroke is the brighter edge)
local accents = constants.statAccents
local accentTransparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(1, 0),
})
local compactHeight = 41
local accentTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential)
-- UIShadow glows take one colour, so the halo uses the brightest stop of the direction's fill.
local function glowColor(accent)
    return accent.fill.Keypoints[1].Value
end
local function formatPct(pct)
    if pct > 0 then
        return string.format("+%.1f%%", pct)
    elseif pct < 0 then
        return string.format("%.1f%%", pct)
    else
        return "0%"
    end
end
local function formatValue(value)
    if typeof(value) ~= "number" then
        return tostring(value)
    end
    -- round (matching formatChange) and format without exponent notation so huge
    -- values don't render as "1e+20"
    local rounded = math.round(math.abs(value))
    local s = string.format("%.0f", rounded)
    local result = s:reverse():gsub("%d%d%d", "%0,"):reverse()
    if result:sub(1, 1) == "," then
        result = result:sub(2)
    end
    -- no "-0": a negative that rounds to zero shows plain 0
    return if value < 0 and rounded ~= 0 then "-" .. result else result
end
local function formatChange(delta)
    -- sign follows the rounded value, so a delta that rounds to zero shows plain 0
    local rounded = math.round(delta)
    if rounded > 0 then
        return "+" .. formatValue(rounded)
    elseif rounded < 0 then
        return formatValue(rounded)
    else
        return "0"
    end
end
function Statistic.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Statistic",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        value = if (properties.value or properties.Value) ~= nil then (properties.value or properties.Value) else 0,
        -- did we start with a real value, or is the displayed number just a placeholder?
        -- the first Set on a placeholder establishes the baseline instead of showing a change
        _hasValue = (properties.value or properties.Value) ~= nil,
        numberEasing = if (properties.numberEasing ~= nil)
            then properties.numberEasing
            elseif properties.NumberEasing ~= nil then properties.NumberEasing
            else true,
        changeMode = properties.changeMode or properties.ChangeMode or "percentage", -- "percentage" | "absolute"
        changeBaseline = properties.changeBaseline or properties.ChangeBaseline or "previous",
        prefix = properties.prefix or properties.Prefix or "",
        suffix = properties.suffix or properties.Suffix or "",
        -- 41px single-readout card. config opt-in, forced on in a row. only room for
        -- one number, so `display` picks value or % change.
        compact = properties.compact or properties.Compact or tab.compact or false,
        display = (properties.display or properties.Display or "value"), -- "value" | "change"
        _initialValue = if (properties.value or properties.Value) ~= nil
            then (properties.value or properties.Value)
            else nil,
        _lastChange = 0,
    }, Statistic)
    if self.compact then
        self:_buildCompact()
    else
        self:_buildFull()
    end
    if self.description then
        if self.compact then
            log.warn(`Rayfield: a compact stat has no room for a description, ignoring it on '{self.name}'.`)
        else
            self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
        end
    end
    return self
end
-- full 90px card: title, value bottom-left, % change bottom-right
function Statistic:_buildFull()
    local window = self.window
    self.main = window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 90),
        BorderSizePixel = 0,
        Name = self.name,
        ZIndex = 5,
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    }, { BackgroundColor3 = "StatBackground", BackgroundTransparency = "ElementTransparency" })
    window:Create("UICorner", {
        Parent = self.main,
    }, { CornerRadius = "ElementCornerRadius" })
    self.stroke = window:Create("UIStroke", {
        Transparency = 1, -- Animation In = 0
        Color = Color3.fromRGB(255, 255, 255),
        Parent = self.main,
    }, { Transparency = "ElementStrokeTransparency" })
    self.strokeGradient = window:Create("UIGradient", {
        Rotation = 2,
        Offset = Vector2.new(0, 0.5),
        Color = accents.neutral.stroke,
        Transparency = accentTransparency,
        Parent = self.stroke,
    })
    self.titleContainer = window:Create("Frame", {
        Size = UDim2.new(1, -40, 0, 32),
        Position = UDim2.fromOffset(20, 15),
        BorderSizePixel = 0,
        LayoutOrder = -1,
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = self.main,
    })
    self.gradientContainer = window:Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromOffset(0, 0),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In 0
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 5,
        Parent = self.main,
    })
    -- Soft accent halo behind the card. UIShadow (no image) is our glow standard; its colour
    -- follows the stat direction and it reveals from hidden to 0.7 like the rest of the card.
    self.glow = window:CreateGlow(self.main, glowColor(accents.neutral), 13, 1)
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(300, 19),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        ZIndex = 10,
        TextTransparency = 1, -- In = 0
        Parent = self.titleContainer,
    }, { TextColor3 = "ContentColor", FontFace = "TitleFont" })
    self.mainGradient = window:Create("UIGradient", {
        Rotation = 2,
        Offset = Vector2.new(0, 0.5),
        Color = accents.neutral.fill,
        Transparency = accentTransparency,
        Parent = self.gradientContainer,
    })
    window:Create("UICorner", {
        Parent = self.gradientContainer,
    }, { CornerRadius = "ElementCornerRadius" })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(32, 32),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 10,
            ImageTransparency = 1, -- In = 0
            Parent = self.titleContainer,
        }, { ImageColor3 = "ContentColor" })
    end
    self.containerLayout = window:Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.titleContainer,
    })
    -- Value (bottom-left) + change (bottom-right) odometer readouts.
    self.valueHost = window:Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 20, 1, -15),
        Size = UDim2.fromOffset(200, 20),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = self.main,
    })
    self.changeHost = window:Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -15),
        Size = UDim2.fromOffset(200, 15),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = self.main,
    })
    self.valueOdo = odometer.new(window, self.valueHost, {
        textSize = 20,
        alignment = Enum.HorizontalAlignment.Left,
        transparency = 1, -- revealed to 0 on show
    })
    self.valueOdo:snap(self:_formatValue(self.value))
    self.changeOdo = odometer.new(window, self.changeHost, {
        textSize = 15,
        alignment = Enum.HorizontalAlignment.Right,
        transparency = 1,
    })
    self.changeOdo:snap(self:_formatChange(0))
    self._accentGradients = { self.strokeGradient, self.mainGradient }
end
-- compact 41px card: icon+title left, one readout right. accent gradient sits on
-- the card (the flexed child), not a separate overlay
function Statistic:_buildCompact()
    local window = self.window
    -- in a row it's content-sized and flexes; standalone it's full-width, no flex item
    local inRow = self.tab.compact or false
    self.main = window:Create("Frame", {
        Name = self.name,
        Size = if inRow then UDim2.fromOffset(0, compactHeight) else UDim2.new(1, -20, 0, compactHeight),
        AutomaticSize = if inRow then Enum.AutomaticSize.X else Enum.AutomaticSize.None,
        ClipsDescendants = true,
        BorderSizePixel = 0,
        ZIndex = 5,
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = self.tab.tabPage,
    }, { BackgroundColor3 = "StatBackground", BackgroundTransparency = "ElementTransparency" })
    window:Create("UICorner", {
        Parent = self.main,
    }, { CornerRadius = "ElementCornerRadius" })
    self.stroke = window:Create("UIStroke", {
        Transparency = 1, -- In = ElementStrokeTransparency
        Color = Color3.fromRGB(255, 255, 255),
        Parent = self.main,
    }, { Transparency = "ElementStrokeTransparency" })
    self.strokeGradient = window:Create("UIGradient", {
        Rotation = 2,
        Offset = Vector2.new(0, 0.5),
        Color = accents.neutral.stroke,
        Transparency = accentTransparency,
        Parent = self.stroke,
    })
    if inRow then
        window:Create("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Fill,
            Parent = self.main,
        })
    end
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalFlex = Enum.UIFlexAlignment.Fill,
        Parent = self.main,
    })
    -- accent surface + content: white base + accent gradient, title left, readout right
    self.card = window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, compactHeight),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 5,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    })
    window:Create("UICorner", {
        Parent = self.card,
    }, { CornerRadius = "ElementCornerRadius" })
    self.mainGradient = window:Create("UIGradient", {
        Rotation = 2,
        Offset = Vector2.new(0, 0.5),
        Color = accents.neutral.fill,
        Transparency = accentTransparency,
        Parent = self.card,
    })
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = self.card,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
        Padding = UDim.new(0, 10),
        Parent = self.card,
    })
    -- icon + title (left)
    self.titleContainer = window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 0,
        ZIndex = 6,
        Parent = self.card,
    })
    -- title gives up room to the readout when tight
    window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.titleContainer,
    })
    window:Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.titleContainer,
    })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(20, 20), -- smaller than the full 32
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            ZIndex = 6,
            ImageTransparency = 1, -- In = 0
            Parent = self.titleContainer,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 1,
        ZIndex = 6,
        TextTransparency = 1, -- In = 0
        Parent = self.titleContainer,
    }, { TextColor3 = "ContentColor", FontFace = "Font" }) -- Medium, like the other row elements
    -- grows to its text, shrinks + ellipsizes when tight
    window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.title,
    })
    -- single readout (right)
    self.readoutHost = window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1,
        ZIndex = 6,
        Parent = self.card,
    })
    self.readoutOdo = odometer.new(window, self.readoutHost, {
        textSize = 17,
        alignment = Enum.HorizontalAlignment.Right,
        transparency = 1,
    })
    self.readoutOdo:snap(self.display == "change" and self:_formatChange(0) or self:_formatValue(self.value))
    self._accentGradients = { self.strokeGradient, self.mainGradient }
end
function Statistic:_setAccent(key, direction)
    local accent = accents[key]
    self.strokeGradient.Color = accent.stroke
    self.mainGradient.Color = accent.fill
    if self.glow then
        self.glow.Color = glowColor(accent)
    end
    -- Subtle rotation + offset shift to give the gradient a bit of life
    local rotation = if direction == 1 then 14 elseif direction == -1 then -10 else 2
    local offset = if direction == 1
        then Vector2.new(0.04, 0.5)
        elseif direction == -1 then Vector2.new(-0.04, 0.5)
        else Vector2.new(0, 0.5)
    for _, gradient in self._accentGradients do
        variables.tweenService:Create(gradient, accentTweenInfo, { Rotation = rotation, Offset = offset }):Play()
    end
end
function Statistic:_formatValue(value)
    return self.prefix .. formatValue(value) .. self.suffix
end
function Statistic:_formatChange(delta)
    if self.changeMode == "absolute" then
        return formatChange(delta)
    else
        return formatPct(delta)
    end
end
-- Put a value on a readout: rolls when number easing is on and there's a previous number to
-- roll from, snaps otherwise. Both card shapes and ResetBaseline go through here.
function Statistic:_showValue(odo, value, previousValue, hasNoHistory)
    if self.numberEasing and not hasNoHistory then
        odo:to(self:_formatValue(value), value >= previousValue)
    else
        odo:snap(self:_formatValue(value))
    end
end
-- full: roll value + change independently
function Statistic:_updateFullReadouts(value, previousValue, targetChange, noChange, infinityText, hasNoHistory)
    self:_showValue(self.valueOdo, value, previousValue, hasNoHistory)
    if infinityText then
        self.changeOdo:snap(infinityText)
        self._lastChange = 0
    elseif self.numberEasing and not noChange then
        self.changeOdo:to(self:_formatChange(targetChange), targetChange >= self._lastChange)
        self._lastChange = targetChange
    else
        self.changeOdo:snap(self:_formatChange(targetChange or 0))
        self._lastChange = targetChange or 0
    end
end
-- compact: roll the one readout
function Statistic:_updateCompactReadout(value, previousValue, targetChange, noChange, infinityText, hasNoHistory)
    if self.display == "change" then
        if infinityText then
            self.readoutOdo:snap(infinityText)
            self._lastChange = 0
        elseif self.numberEasing and not noChange then
            self.readoutOdo:to(self:_formatChange(targetChange), targetChange >= self._lastChange)
            self._lastChange = targetChange
        else
            self.readoutOdo:snap(self:_formatChange(targetChange or 0))
            self._lastChange = targetChange or 0
        end
    else -- "value"
        self:_showValue(self.readoutOdo, value, previousValue, hasNoHistory)
    end
end
function Statistic:Set(value)
    assert(typeof(value) == "number", "Statistic:Set() - value must be a number, got " .. typeof(value))
    local previousValue = self.value
    local hasNoHistory = not self._hasValue
    self.value = value
    self._hasValue = true
    if hasNoHistory then
        self._initialValue = value
    end
    local refValue = if self.changeBaseline == "initial" then self._initialValue else previousValue
    local noChange = hasNoHistory or refValue == value
    -- Determine target change, accent, and direction
    local targetChange, infinityText, accentKey, direction
    if noChange then
        targetChange = 0
        accentKey = "neutral"
        direction = 0
    elseif refValue == 0 then
        local sign = if value > 0 then "+" else "-"
        local suffix = if self.changeMode == "percentage" then "∞%" else "∞"
        infinityText = sign .. suffix
        accentKey = if value > 0 then "positive" else "negative"
        direction = if value > 0 then 1 else -1
    elseif self.changeMode == "percentage" then
        targetChange = ((value - refValue) / math.abs(refValue)) * 100
        direction = if targetChange > 0 then 1 elseif targetChange < 0 then -1 else 0
        accentKey = if direction == 1 then "positive" elseif direction == -1 then "negative" else "neutral"
    else
        targetChange = value - refValue
        direction = if targetChange > 0 then 1 elseif targetChange < 0 then -1 else 0
        accentKey = if direction == 1 then "positive" elseif direction == -1 then "negative" else "neutral"
    end
    self:_setAccent(accentKey, direction)
    if self.compact then
        self:_updateCompactReadout(value, previousValue, targetChange, noChange, infinityText, hasNoHistory)
    else
        self:_updateFullReadouts(value, previousValue, targetChange, noChange, infinityText, hasNoHistory)
    end
end
function Statistic:ResetBaseline(newBaseline)
    local previousValue = self.value
    local hasNoHistory = not self._hasValue
    local baseline = if typeof(newBaseline) == "number" then newBaseline else self.value
    self._initialValue = baseline
    self.value = baseline
    self._hasValue = true
    self._lastChange = 0
    -- change readout drops back to 0; the value readout follows the new baseline
    if self.compact then
        if self.display == "change" then
            self.readoutOdo:snap(self:_formatChange(0))
        else
            self:_showValue(self.readoutOdo, baseline, previousValue, hasNoHistory)
        end
    else
        self.changeOdo:snap(self:_formatChange(0))
        self:_showValue(self.valueOdo, baseline, previousValue, hasNoHistory)
    end
    self:_setAccent("neutral", 0)
end
function Statistic:_setShown(shown, animate)
    local w = self.window
    if self.compact then
        w:_reveal(
            self.main,
            { BackgroundTransparency = if shown then (self.window.theme.ElementTransparency or 0) else 1 },
            animate
        )
        w:_reveal(
            self.stroke,
            { Transparency = if shown then self.window.theme.ElementStrokeTransparency else 1 },
            animate
        )
        w:_reveal(self.card, { BackgroundTransparency = if shown then 0 else 1 }, animate)
        w:_reveal(self.title, { TextTransparency = if shown then 0 else 1 }, animate)
        if self.iconLabel then
            w:_reveal(self.iconLabel, { ImageTransparency = if shown then 0 else 1 }, animate)
        end
        self.readoutOdo:reveal(if shown then 0 else 1, animate)
        return
    end
    if shown then
        w:_revealCommon(self, animate)
        w:_reveal(self.gradientContainer, { BackgroundTransparency = 0 }, animate)
        w:_reveal(self.glow, { Transparency = 0.82 }, animate)
        self.valueOdo:reveal(0, animate)
        self.changeOdo:reveal(0, animate)
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.gradientContainer, { BackgroundTransparency = 1 }, animate)
        w:_reveal(self.glow, { Transparency = 1 }, animate)
        self.valueOdo:reveal(1, animate)
        self.changeOdo:reveal(1, animate)
    end
end
-- Room the compact card needs: padding + icon (and gap) if shown + title text + the gap
-- to the readout + the readout number itself. Lets a horizontal group wrap sensibly.
function Statistic:_minWidth()
    local w = 30 + 10 -- 15+15 card padding, 10 gap between title and readout
    if self.icon then
        w += 26 -- 20 icon + 6 gap
    end
    -- measure what actually renders: the title shows the translated string
    w += functions.textWidth(self.window.theme.Font, 16, locale.resolve(self.name))
    local readout = if self.display == "change" then self:_formatChange(0) else self:_formatValue(self.value)
    w += functions.textWidth(self.window.theme.Font, 17, readout)
    return w
end
moveable(Statistic)
return Statistic
end
__ensureNode("Rayfield/components/tab")
__factories["Rayfield/components/tab"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Tab = {}
Tab.__index = Tab
Tab.__type = "Tab"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local assignOrder = require(utility.ordering)
local hapticEngine = require(utility.HapticEngine)
local search = require(script.Parent.search)
local tabSelector = require(script.Parent.tabSelector)
local lifecycle = require(script.Parent.element)
Tab._refreshVisibility = lifecycle.refreshVisibility
local selectTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local hoverTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
function Tab.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local locked = properties.locked or properties.Locked
    local self = setmetatable({
        locked = not not locked,
        _manualLock = not not locked,
        _lockReason = if type(locked) == "string" then locked else nil,
        window = assert(window, "Missing argument #1 (Window expected)"),
        name = properties.name or properties.Name,
        icon = properties.icon or properties.Icon,
        badge = properties.badge or properties.Badge,
        badgeColor = properties.badgeColor or properties.BadgeColor,
        neglectSelector = properties.neglectSelector or properties.NeglectSelector or false,
        customOrder = properties.customOrder or properties.CustomOrder or 0,
        -- when true, controls on this tab default to not persisting to config (the settings tab)
        forgetState = properties.forgetState or properties.ForgetState or false,
        elements = {},
        connections = {}, -- tracked so Remove can drop them without waiting for Unload
    }, Tab)
    -- a tab needs at least one of a name or an icon to show in the selector
    assert(self.name or self.icon, "A tab needs a name or an icon.")
    -- Allow for tabs to be hidden from the tab selector, for Rayfield Settings.
    if not self.neglectSelector then
        tabSelector.build(self, self.window.layout)
    end
    -- Tab Page
    self.tabPage = self.window:Create("ScrollingFrame", {
        Name = self.name,
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 68),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = self.customOrder or 0,
        Visible = not self.locked and self.window.elementsLayout ~= nil,
        Parent = self.window.elements,
    })
    self.tabPageLayout = self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 7),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.tabPage,
    })
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 33),
        Parent = self.tabPage,
    })
    if not self.neglectSelector then
        table.insert(
            self.connections,
            self.window:Connect(self.topbarItemInteract.MouseButton1Click, function()
                if self.locked then
                    if self._lockReason then
                        self.window:Toast({ title = self._lockReason })
                    end
                    return
                end
                hapticEngine.click()
                self:Select()
            end)
        )
        table.insert(
            self.connections,
            self.window:Connect(self.topbarItemInteract.MouseEnter, function()
                if not self.window:_interactive() then
                    return -- window still revealing/hiding: dont light up mid-animation
                end
                if self.window.selectedTab ~= self then
                    self:_applyVisual("hover", hoverTweenInfo)
                    self:_spinGradients() -- little gradient sweep, same as the intro flourish
                end
            end)
        )
        table.insert(
            self.connections,
            self.window:Connect(self.topbarItemInteract.MouseLeave, function()
                if self.window.selectedTab ~= self then
                    self:_applyVisual("unselected", hoverTweenInfo)
                end
            end)
        )
    end
    -- Auto-select is handled by Window:CreateTab after insertion
    return self
end
function Tab:_applyVisual(stateName, tweenInfo)
    if self.neglectSelector or not self.topbarItem then
        return
    end
    if self.locked and stateName ~= "hidden" then
        stateName = "locked"
    end
    local state = tabSelector.states[self.window.layout.mode][stateName]
    if not state then
        return
    end
    tabSelector.applyVisual(self, state, if self.window.settings.reducedMotion then nil else tweenInfo)
end
-- Flourish: spin the pill's fill + stroke gradients one full turn back to their resting 90deg.
-- Used staggered per tab on the first reveal, and again when hovering an unselected tab.
function Tab:_spinGradients()
    if self.neglectSelector or self.locked or self.window.settings.reducedMotion then
        return
    end
    local spinInfo = TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    for _, gradient in { self.topbarItemGradient, self.topbarItemStrokeGradient } do
        gradient.Rotation = 90 - 360 -- one full turn shy of rest, so the tween lands clockwise on 90
        variables.tweenService:Create(gradient, spinInfo, { Rotation = 90 }):Play()
    end
end
local function selectReplacement(window)
    window.selectedTab = nil
    for _, tab in window.tabs do
        if not tab.neglectSelector and not tab.locked then
            tab:Select()
            return
        end
    end
    -- With no selectable pages the empty search page keeps UIPageLayout off Settings.
    window:_jumpTo(window.searchPage)
end
function Tab:_refreshLock()
    local locked = self._manualLock or self._enabled == false
    if self.locked == locked or not self.tabPage then
        return
    end
    self.locked = locked
    local window = self.window
    self.tabPage.Visible = not locked and window.elementsLayout ~= nil
    local recording = window._recordingKeybind
    if locked and recording and recording.tab == self then
        recording:_stopRecording()
    end
    if locked and window.selectedTab == self then
        selectReplacement(window)
    elseif not locked and not window.selectedTab and not self.neglectSelector then
        self:Select()
    end
    search.regroup(window)
    if window:_interactive() and not (window._searching and window.layout.mode == "top") then
        self:_applyVisual(if window.selectedTab == self then "selected" else "unselected", selectTweenInfo)
    end
end
function Tab:Lock(reason)
    self._manualLock = true
    self._lockReason = reason
    self:_refreshLock()
end
function Tab:Unlock()
    self._manualLock = false
    self._lockReason = nil
    self:_refreshLock()
end
function Tab:SetEnabled(enabled)
    self._enabled = enabled
    self:_refreshLock()
end
function Tab:IsLocked()
    return self.locked
end
-- Update the optional right-aligned pill badge on this sidebar tab row.
function Tab:SetBadge(text, color)
    tabSelector.setBadge(self, text, color)
end
function Tab:Select(noAnimation)
    if self.locked or not self.tabPage then
        return
    end
    if self.window._sia then
        self.window._sia:tab(table.find(self.window.tabs, self) or 0)
    end
    -- selecting a tab (e.g. via the settings action) leaves search: bring the strip back,
    -- but let the navigation below pick the page.
    if self.window._searching then
        search.close(self.window, { showTabs = true, jumpTo = false })
    end
    self.window.selectedTab = self
    self.window:_jumpTo(self.tabPage)
    -- noAnimation = initial selection, the pill is still hidden and the window reveal shows it.
    -- a dev calling Navigate/Select before the first Show() hits the same case even without
    -- passing it explicitly - a tween played now would resolve while main is invisible, so the
    -- icon it targets would just pop straight to its end state the moment the window appears
    local skipAnimation = noAnimation or not self.window:_interactive()
    if not self.neglectSelector and not skipAnimation then
        self:_applyVisual("selected", selectTweenInfo)
    end
    for _, tab in self.window.tabs do
        if tab ~= self.window.selectedTab then
            tab:Deselect(skipAnimation)
        end
    end
    if self ~= self.window.rfSettings and self.window.settingsAction and not skipAnimation then
        variables.tweenService
            :Create(
                self.window.settingsAction.iconLabel,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { ImageTransparency = 0.6 }
            )
            :Play()
    end
end
function Tab:Deselect(noAnimation)
    if not self.neglectSelector and not noAnimation then
        self:_applyVisual("unselected", selectTweenInfo)
    end
end
-- shared tail for every CreateX: track it, order it, and reveal it if the window is
-- already open. without this, elements added after Window:Show stay fully transparent.
function Tab:_register(element, properties, kind)
    table.insert(self.elements, element)
    if kind then
        self.window:_siaElement(element, kind)
    end
    assignOrder(element, #self.elements * 10)
    lifecycle.attach(element, properties)
    self.window:_restoreLate(element)
    if not self.window.hidden then
        element:_setShown(true, not self.window.settings.reducedMotion)
    end
    return element
end
-- Button
function Tab:CreateButton(properties)
    return self:_register(require(script.Parent.button).new(self, properties), properties, "button")
end
-- Switch/Toggle
function Tab:CreateToggle(properties)
    return self:_register(require(script.Parent.toggle).new(self, properties), properties, "toggle")
end
function Tab:CreateSwitch(properties)
    return self:CreateToggle(properties)
end
-- Section
function Tab:CreateSection(properties)
    local section = self:_register(require(script.Parent.section).new(self, properties), properties)
    if self.window._sia then
        self.window._sia:section(self.window:_siaTab(self), properties and (properties.name or properties.Name))
    end
    return section
end
-- Text (a title, a body, or both)
function Tab:CreateText(properties)
    return self:_register(require(script.Parent.text).new(self, properties), properties)
end
-- Divider
function Tab:CreateDivider(properties)
    return self:_register(require(script.Parent.divider).new(self, properties), properties)
end
-- Stat
-- Progress bar
function Tab:CreateProgress(properties)
    return self:_register(require(script.Parent.progress).new(self, properties), properties)
end
-- Console / code block
function Tab:CreateConsole(properties)
    return self:_register(require(script.Parent.console).new(self, properties), properties)
end
function Tab:CreateStat(properties)
    return self:_register(require(script.Parent.stat).new(self, properties), properties)
end
-- Slider
function Tab:CreateSlider(properties)
    return self:_register(require(script.Parent.slider).new(self, properties), properties, "slider")
end
-- Dropdown
function Tab:CreateDropdown(properties)
    return self:_register(require(script.Parent.dropdown).new(self, properties), properties, "dropdown")
end
-- Input
function Tab:CreateInput(properties)
    return self:_register(require(script.Parent.input).new(self, properties), properties, "input")
end
-- Keybind
function Tab:CreateKeybind(properties)
    return self:_register(require(script.Parent.keybind).new(self, properties), properties, "keybind")
end
-- Color picker
function Tab:CreateColorPicker(properties)
    return self:_register(require(script.Parent.colorpicker).new(self, properties), properties, "colorpicker")
end
-- Group (layout container). A row that wraps by default; pass direction="column" for a
-- column. Nest a row of columns for a grid. Add elements via group:CreateX.
function Tab:CreateGroup(properties)
    return self:_register(require(script.Parent.group).new(self, properties), properties)
end
function Tab:CreateCustom(properties)
    return self:_register(require(script.Parent.custom).new(self, properties), properties)
end
function Tab:_moveElement(element, targetIndex)
    if self.window._searching then
        search.close(self.window)
    end
    local idx = table.find(self.elements, element)
    if not idx then
        return
    end
    table.remove(self.elements, idx)
    targetIndex = math.clamp(targetIndex, 1, #self.elements + 1)
    table.insert(self.elements, targetIndex, element)
    for i, el in self.elements do
        assignOrder(el, i * 10)
    end
    self:_refreshVisibility()
end
function Tab:Remove()
    local window = self.window
    -- search reparents elements into its results page; close it first so this tabs
    -- units go home before their page is destroyed under them
    if window._searching then
        search.close(window, { showTabs = true, jumpTo = window.selectedTab and window.selectedTab.tabPage })
    end
    local idx = table.find(window.tabs, self)
    if idx then
        table.remove(window.tabs, idx)
    end
    -- If this was the active tab, hand selection to the next visible tab
    if window.selectedTab == self then
        selectReplacement(window)
    end
    -- Tear every element down (flags + connections) so nothing points at, or fires on, what
    -- we're about to destroy. Groups nest, so walk their children too.
    lifecycle.teardown(window, self.elements)
    -- Tear down the UI; nil the refs so _applyVisual (which guards on self.topbarItem)
    -- no-ops instead of touching a destroyed instance.
    for _, connection in self.connections do
        window:Disconnect(connection)
    end
    self.connections = {}
    if self.topbarItem then
        window:DestroySubtree(self.topbarItem)
    end
    if self.tabPage then
        window:DestroySubtree(self.tabPage)
    end
    self.topbarItem = nil
    self.tabPage = nil
    self.elements = {}
end
return Tab
end
__ensureNode("Rayfield/components/tabSection")
__factories["Rayfield/components/tabSection"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- A heading in the sidebar rail, grouping the tab rows under it. Same shape and props as the
-- section in a tab's element list, so a dev who has used one already knows this one.
--
-- The rail only exists in the sidebar layout, so this builds nothing under the top strip.
local TabSection = {}
TabSection.__index = TabSection
TabSection.__type = "TabSection"
local locale = require(script.Parent.Parent.utility.locale)
local log = require(script.Parent.Parent.utility.log)
-- Sections sit further in than the rows they label, so the heading reads as a heading rather
-- than a row that lost its pill. Rows inset by layout.rowInset a side, these by this.
local sectionInset = 20
-- Clearance above a section that follows something. The rail's own list spacing already
-- separates it from the row above; this is the extra that makes it read as a new group.
local spacingAbove = 6
-- And under every section, so the first row beneath it isn't sat tight against the heading.
local spacingBelow = 3
-- Whether anything is already sitting above this one in the rail. The settings tab never gets
-- a row, so it doesn't count, and a section that follows only another section still does.
local function anythingAbove(window)
    for _, tab in window.tabs do
        if not tab.neglectSelector then
            return true
        end
    end
    return #window.tabSections > 0
end
function TabSection.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        name = properties.name or properties.Name or "Section",
        icon = properties.icon or properties.Icon,
    }, TabSection)
    -- the top strip has no rail to head, so there's nowhere to put this. say so once and hand
    -- back a handle that does nothing, rather than half-building something invisible.
    if window.layout.mode ~= "sidebar" then
        if not window._warnedTabSection then
            window._warnedTabSection = true
            log.warn("Rayfield: Window:CreateSection needs the sidebar layout; it does nothing on the top strip.")
        end
        self.inert = true
        return self
    end
    -- height comes from the content and the padding, not a number picked to match them
    self.main = window:Create("Frame", {
        Name = self.name,
        Size = UDim2.new(1, -sectionInset * 2, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false, -- In = true
        Parent = window.tabList,
    })
    self.padding = window:Create("UIPadding", {
        PaddingTop = UDim.new(0, if anythingAbove(window) then spacingAbove else 0),
        PaddingBottom = UDim.new(0, spacingBelow),
        Parent = self.main,
    })
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = self.main,
    })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 0,
            -- Animation
            ImageTransparency = 1, -- In = 0.65
            Parent = self.main,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(0, 15),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Bottom,
        TextWrapped = true,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0.6
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    return self
end
-- Fade with the rows around it. Visible is left alone here, the same way a row's is, so a
-- collapse can fade the rail out before it stops drawing it.
function TabSection:_setShown(shown, animate)
    if not self.main then
        return -- never built (top strip), or already removed
    end
    local w = self.window
    w:_reveal(self.title, { TextTransparency = if shown then 0.6 else 1 }, animate)
    if self.iconLabel then
        w:_reveal(self.iconLabel, { ImageTransparency = if shown then 0.65 else 1 }, animate)
    end
end
function TabSection:_setVisible(visible)
    if self.main then
        self.main.Visible = visible
    end
end
function TabSection:Remove()
    local index = table.find(self.window.tabSections, self)
    if index then
        table.remove(self.window.tabSections, index)
    end
    self.window:DestroySubtree(self.main)
    self.main = nil
end
return TabSection
end
__ensureNode("Rayfield/components/tabSelector")
__factories["Rayfield/components/tabSelector"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- The thing you click to change tab. A pill in the top strip, a row in the sidebar rail -
-- different shapes, same parts under the same names, so Tab drives either one without knowing
-- which it built. Both read TabBackground/TabStroke/TabColor, so a theme written for one
-- layout already fits the other.
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local functions = require(utility.functions)
local locale = require(utility.locale)
local tabSelector = {}
-- A tab needs a name or an icon, not both, so an icon rail has to have something to show for a
-- tab that only has a name. Its first letter stands in - the same thing an avatar or a
-- workspace switcher falls back to. utf8, not string.sub: a name can start with a multi-byte
-- character and half of one renders as nothing.
local function initialOf(name: string?): string
    if type(name) ~= "string" or name == "" then
        return "?"
    end
    local afterFirst = utf8.offset(name, 2)
    local first = if afterFirst then string.sub(name, 1, afterFirst - 1) else name
    return string.upper(first)
end
-- Transparencies per state. The gradients stay put; selection is only ever transparency. A
-- state with no shadow entry leaves the shadow alone, which is how the pill (which has none)
-- and the rail row (which does) share one apply path.
tabSelector.states = {
    top = {
        selected = { background = 0, stroke = 0, content = 0 },
        hover = { background = 0.4, stroke = 0.3, content = 0.3 },
        unselected = { background = 0.8, stroke = 0.65, content = 0.5 },
        locked = { background = 0.92, stroke = 0.85, content = 0.75 },
        hidden = { background = 1, stroke = 1, content = 1 },
    },
    -- the rail row sits on the window rather than on a strip, so its selected fill is lighter
    -- and an unselected row is bare text. Ported from RF2-Sidebar.Window.Sidebar.Options.
    sidebar = {
        selected = { background = 0.4, stroke = 0.5, content = 0, shadow = 0.8, accent = 0 },
        hover = { background = 0.7, stroke = 0.8, content = 0.3, shadow = 1, accent = 0.6 },
        unselected = { background = 1, stroke = 1, content = 0.5, shadow = 1, accent = 1 },
        locked = { background = 1, stroke = 1, content = 0.75, shadow = 1, accent = 1 },
        hidden = { background = 1, stroke = 1, content = 1, shadow = 1, accent = 1 },
    },
}
-- Fill + stroke gradients, identical on both shapes. Split out so neither builder restates it.
local function addGradients(tab, host, stroke)
    tab.topbarItemGradient = tab.window:Create("UIGradient", {
        Rotation = 90,
        Parent = host,
    }, { Color = { "TabBackground", functions.toColorSequence } })
    tab.topbarItemStrokeGradient = tab.window:Create("UIGradient", {
        Rotation = 90,
        Parent = stroke,
    }, { Color = { "TabStroke", functions.toColorSequence } })
end
local function addContent(tab, iconSize, withInitial)
    -- stands in for the icon while the rail is collapsed; hidden the rest of the time. Only the
    -- rail ever collapses, so the pill has no use for one.
    if withInitial and not tab.icon then
        tab.topbarItemInitial = tab.window:Create("TextLabel", {
            Text = initialOf(tab.name),
            Size = UDim2.fromOffset(iconSize, iconSize),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextSize = iconSize - 4,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = false,
            -- Animation
            TextTransparency = 1, -- In = 0 / 0.5
            Parent = tab.topbarItemContainer,
        }, { TextColor3 = "TabColor", FontFace = "Font" })
    end
    if tab.icon then
        tab.topbarItemIcon = tab.window:Create("ImageLabel", {
            -- Configurables
            -- raw value: Create routes Image through image.resolve, which already handles
            -- numbers and rbxassetid strings (concat here would double the prefix)
            Image = tab.icon,
            Size = UDim2.fromOffset(iconSize, iconSize),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animation
            ImageTransparency = 1, -- In = 0 / 0.5
            Parent = tab.topbarItemContainer,
        }, { ImageColor3 = "TabColor" })
    end
    if tab.name then
        tab.topbarItemTitle = tab.window:Create("TextLabel", {
            -- Configurables
            Text = locale.t(tab.name), -- tab name
            Size = UDim2.fromOffset(0, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextSize = 16,
            AutomaticSize = Enum.AutomaticSize.XY,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            -- Animation
            TextTransparency = 1, -- In = 0 / 0.5
            Parent = tab.topbarItemContainer,
        }, { TextColor3 = "TabColor", FontFace = "Font" })
    end
end
-- A pill in the horizontal strip: hugs its own content and grows with the label.
local function buildPill(tab)
    tab.topbarItem = tab.window:Create("Frame", {
        Name = tab.name,
        Size = UDim2.fromOffset(0, 34), -- min size, grows with content
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        -- Animation
        BackgroundTransparency = 1, -- In = 0 / 0.8
        Visible = false, -- In = true
        LayoutOrder = tab.customOrder or 0,
        Parent = tab.window.tabList,
    })
    tab.topbarItemInteract = tab.window:Create("TextButton", {
        Active = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Text = "",
        TextTransparency = 1,
        Parent = tab.topbarItem,
    })
    tab.window:Create("UICorner", {
        Parent = tab.topbarItem,
    }, { CornerRadius = "PillCornerRadius" })
    tab.topbarItemStroke = tab.window:Create("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(255, 255, 255),
        -- Animation
        Transparency = 1, -- In = 0 / 0.5
        Parent = tab.topbarItem,
    })
    addGradients(tab, tab.topbarItem, tab.topbarItemStroke)
    tab.topbarItemContainer = tab.window:Create("Frame", {
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = tab.topbarItem,
    })
    tab.window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 13),
        PaddingRight = UDim.new(0, 14),
        Parent = tab.topbarItemContainer,
    })
    tab.topbarItemLayout = tab.window:Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tab.topbarItemContainer,
    })
    addContent(tab, 16, false)
end
-- A row in the sidebar rail: the width of the rail, icon then label, left aligned.
local function buildRow(tab, layout)
    tab.topbarItem = tab.window:Create("Frame", {
        Name = tab.name,
        Size = UDim2.new(1, -layout.rowInset * 2, 0, layout.rowHeight),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        -- Animation
        BackgroundTransparency = 1, -- In = 0.4 / 1
        Visible = false, -- In = true
        LayoutOrder = tab.customOrder or 0,
        Parent = tab.window.tabList,
    })
    tab.topbarItemInteract = tab.window:Create("TextButton", {
        Active = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Text = "",
        TextTransparency = 1,
        Parent = tab.topbarItem,
    })
    tab.window:Create("UICorner", {
        CornerRadius = UDim.new(0, layout.rowCornerRadius),
        Parent = tab.topbarItem,
    })
    tab.topbarItemStroke = tab.window:Create("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(255, 255, 255),
        -- Animation
        Transparency = 1, -- In = 0.5
        Parent = tab.topbarItem,
    })
    addGradients(tab, tab.topbarItem, tab.topbarItemStroke)
    -- lifts the selected row off the rail. Offset upward so the light reads as coming from
    -- above, the same direction the window's own shadow falls, and the spread pulls the glow
    -- wide and shallow so it hugs the row rather than pooling under it.
    tab.topbarItemShadow = tab.window:Create("UIShadow", {
        BlurRadius = UDim.new(0, 20),
        Color = Color3.fromRGB(255, 255, 255),
        Offset = UDim2.new(0, 0, 0, -15),
        Spread = UDim2.new(0, 10, 0, -30),
        ZIndex = -1,
        -- Animation
        Transparency = 1, -- In = 0.8
        Parent = tab.topbarItem,
    })
    tab.topbarItemContainer = tab.window:Create("Frame", {
        Size = UDim2.new(1, -layout.rowPadding, 0, 24),
        Position = UDim2.new(0, layout.rowPadding, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = tab.topbarItem,
    })
    tab.topbarItemLayout = tab.window:Create("UIListLayout", {
        Padding = UDim.new(0, layout.rowContentSpacing),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tab.topbarItemContainer,
    })
    addContent(tab, layout.rowIconSize, true)
    -- Active left-edge accent bar (fades in smoothly when tab is selected)
    tab.topbarItemAccent = tab.window:Create("Frame", {
        Name = "ActiveAccent",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 18),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = 0 on selected
        ZIndex = 2,
        Parent = tab.topbarItem,
    }, { BackgroundColor3 = "AccentColor" })
    tab.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = tab.topbarItemAccent,
    })
    -- Right-aligned live pill badge (driven by tab:SetBadge(text, color))
    tab.topbarItemBadge = tab.window:Create("Frame", {
        Name = "Badge",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(56, 189, 248),
        BackgroundTransparency = 0.78,
        Visible = false,
        ZIndex = 2,
        Parent = tab.topbarItem,
    })
    tab.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = tab.topbarItemBadge,
    })
    tab.window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
        Parent = tab.topbarItemBadge,
    })
    tab.topbarItemBadgeLabel = tab.window:Create("TextLabel", {
        Name = "Label",
        Text = "",
        Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(224, 242, 254),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = tab.topbarItemBadge,
    }, { FontFace = "TitleFont" })
    if tab.badge and tab.badge ~= "" then
        tabSelector.setBadge(tab, tab.badge, tab.badgeColor)
    end
end
function tabSelector.setBadge(tab, text, color)
    if not tab.topbarItemBadge or not tab.topbarItemBadgeLabel then
        return
    end
    local clean = if text ~= nil then tostring(text) else ""
    if clean == "" then
        tab.badge = nil
        tab.topbarItemBadge.Visible = false
        return
    end
    tab.badge = clean
    tab.badgeColor = color
    tab.topbarItemBadgeLabel.Text = clean
    local base = if typeof(color) == "Color3" then color else Color3.fromRGB(56, 189, 248)
    tab.topbarItemBadge.BackgroundColor3 = base
    tab.topbarItemBadge.BackgroundTransparency = 0.76
    tab.topbarItemBadgeLabel.TextColor3 = base:Lerp(Color3.new(1, 1, 1), 0.72)
    tab.topbarItemBadge.Visible = not tab._rowCollapsed
end
function tabSelector.build(tab, layout)
    if layout.mode == "sidebar" then
        buildRow(tab, layout)
    else
        buildPill(tab)
    end
end
-- Drop the row's label so the rail reads as icons only, or put it back. Snaps rather than
-- tweens: this follows a window resize, which snaps too, so animating it would only ever
-- trail the edge it is meant to sit inside.
function tabSelector.setRowCollapsed(tab, collapsed, layout)
    if layout.mode ~= "sidebar" or not tab.topbarItem then
        return
    end
    tab._rowCollapsed = collapsed
    if tab.topbarItemTitle then
        tab.topbarItemTitle.Visible = not collapsed
    end
    if tab.topbarItemBadge then
        tab.topbarItemBadge.Visible = (not collapsed) and (tab.badge ~= nil and tab.badge ~= "")
    end
    -- a tab with no icon shows its initial in the icon's place, so the row is never blank
    if tab.topbarItemInitial then
        tab.topbarItemInitial.Visible = collapsed
    end
    local inset = if collapsed then 0 else layout.rowPadding
    tab.topbarItemContainer.Size = UDim2.new(1, -inset, 0, 24)
    tab.topbarItemContainer.Position = UDim2.new(0, inset, 0.5, 0)
    tab.topbarItemLayout.HorizontalAlignment = if collapsed
        then Enum.HorizontalAlignment.Center
        else Enum.HorizontalAlignment.Left
end
-- Apply one state's transparencies to whatever parts this selector actually has.
function tabSelector.applyVisual(tab, state, tweenInfo)
    local targets = {
        [tab.topbarItem] = { BackgroundTransparency = state.background },
        [tab.topbarItemStroke] = { Transparency = state.stroke },
    }
    if tab.topbarItemIcon then
        targets[tab.topbarItemIcon] = { ImageTransparency = state.content }
    end
    if tab.topbarItemTitle then
        targets[tab.topbarItemTitle] = { TextTransparency = state.content }
    end
    if tab.topbarItemInitial then
        targets[tab.topbarItemInitial] = { TextTransparency = state.content }
    end
    if tab.topbarItemShadow and state.shadow then
        targets[tab.topbarItemShadow] = { Transparency = state.shadow }
    end
    if tab.topbarItemAccent and state.accent then
        targets[tab.topbarItemAccent] = { BackgroundTransparency = state.accent }
    end
    for instance, properties in targets do
        if tweenInfo then
            variables.tweenService:Create(instance, tweenInfo, properties):Play()
        else
            for property, value in properties do
                instance[property] = value
            end
        end
    end
end
return tabSelector
end
__ensureNode("Rayfield/components/tag")
__factories["Rayfield/components/tag"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Tag = {}
Tag.__index = Tag
Tag.__type = "Tag"
-- Utility
local utility = script.Parent.Parent.utility
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local image = require(utility.image)
local defaultColor = Color3.fromRGB(255, 175, 15)
local setTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
function Tag.new(window, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        text = properties.text or properties.Text or properties.title or properties.Title,
        icon = properties.icon or properties.Icon,
        color = properties.color or properties.Color or defaultColor,
    }, Tag)
    assert(self.icon or (self.text and self.text ~= ""), "A Tag requires an icon, text, or both.")
    self.main = self.window:Create("Frame", {
        Name = "Tag",
        Size = UDim2.fromOffset(10, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = self.color,
        BorderSizePixel = 0,
        LayoutOrder = properties.order or properties.Order or 0,
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.window.tagContainer,
    })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.main,
    })
    self.window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.main,
    })
    local contrast = functions.contrastColor(self.color)
    self.iconLabel = self.window:Create("ImageLabel", {
        Name = "Icon",
        Image = self.icon or "",
        ImageColor3 = contrast,
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1,
        Visible = self.icon ~= nil,
        ZIndex = 5,
        -- Animation
        ImageTransparency = 1, -- In = 0
        Parent = self.main,
    })
    self.title = self.window:Create("TextLabel", {
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(10, 15),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = self.text or "",
        TextColor3 = contrast,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        RichText = true,
        Visible = self.text ~= nil and self.text ~= "",
        LayoutOrder = 1,
        ZIndex = 5,
        -- Animation
        TextTransparency = 1, -- In = 0
        Parent = self.main,
    }, { FontFace = "Font" })
    self.window.tagContainer.Visible = true
    -- if the window's already up, fade in now; otherwise its show handles it
    if not self.window.hidden then
        self:_setShown(true, setTweenInfo)
    end
    return self
end
-- animate is a boolean like every other element's _setShown, or a TweenInfo when a caller
-- (the window's show/hide) wants its own timing. true uses the tag's default fade.
function Tag:_setShown(shown, animate)
    local target = if shown then 0 else 1
    local info = if typeof(animate) == "TweenInfo" then animate elseif animate then setTweenInfo else nil
    if info then
        variables.tweenService:Create(self.main, info, { BackgroundTransparency = target }):Play()
        variables.tweenService:Create(self.iconLabel, info, { ImageTransparency = target }):Play()
        variables.tweenService:Create(self.title, info, { TextTransparency = target }):Play()
    else
        self.main.BackgroundTransparency = target
        self.iconLabel.ImageTransparency = target
        self.title.TextTransparency = target
    end
end
function Tag:SetColor(color)
    self.color = color
    local contrast = functions.contrastColor(color)
    variables.tweenService:Create(self.main, setTweenInfo, { BackgroundColor3 = color }):Play()
    variables.tweenService:Create(self.iconLabel, setTweenInfo, { ImageColor3 = contrast }):Play()
    variables.tweenService:Create(self.title, setTweenInfo, { TextColor3 = contrast }):Play()
end
function Tag:SetText(text)
    self.text = text
    self.title.Text = text or ""
    self.title.Visible = text ~= nil and text ~= ""
end
function Tag:SetIcon(icon)
    self.icon = icon
    image.assign(self.iconLabel, "Image", icon)
    self.iconLabel.Visible = icon ~= nil
end
function Tag:Set(properties)
    if properties.color or properties.Color then
        self:SetColor(properties.color or properties.Color)
    end
    if properties.text or properties.Text or properties.title or properties.Title then
        self:SetText(properties.text or properties.Text or properties.title or properties.Title)
    end
    if properties.icon ~= nil or properties.Icon ~= nil then
        self:SetIcon(properties.icon or properties.Icon)
    end
end
function Tag:Remove()
    -- through the window so the tracked instances and theme entries go with it
    self.window:DestroySubtree(self.main)
    local idx = table.find(self.window.tags, self)
    if idx then
        table.remove(self.window.tags, idx)
    end
    if #self.window.tags == 0 then
        self.window.tagContainer.Visible = false
    end
end
return Tag
end
__ensureNode("Rayfield/components/text")
__factories["Rayfield/components/text"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Copy on a page: a title, a body, or both, on a card of its own. A Section names what follows
-- it and a description belongs to the element above it, so anything that simply needs to say
-- something had nowhere to go.
local Text = {}
Text.__index = Text
Text.__type = "Text"
local moveable = require(script.Parent.Parent.utility.moveable)
local locale = require(script.Parent.Parent.utility.locale)
local titleSize = 16
local bodySize = 14
-- the body sits back from the title, the way a description does under an element name
local bodyShown = 0.45
function Text.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = tostring(properties.name or properties.Name or ""),
        text = tostring(properties.text or properties.Text or ""),
        icon = properties.icon or properties.Icon,
    }, Text)
    -- the card grows with its copy rather than being given a height, since the whole point of
    -- it is text of a length nobody knows in advance
    self.main = self.window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        Name = if self.name ~= "" then self.name else "Text",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        -- Animation
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = self.window:StyleElementBody(self.main)
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, 14),
        PaddingBottom = UDim.new(0, 14),
        PaddingLeft = UDim.new(0, 20),
        PaddingRight = UDim.new(0, 20),
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.main,
    })
    -- the title and its icon share a row so they sit on one line above the body
    self.titleRow = self.window:Create("Frame", {
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = self.main,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = self.titleRow,
    })
    if self.icon then
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            -- Animation
            ImageTransparency = 1, -- In = 0, with the rest of the shared set
            Parent = self.titleRow,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = self.window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.new(1, if self.icon then -22 else 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        RichText = true,
        TextSize = titleSize,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        -- Animation
        TextTransparency = 1, -- In = 0, with the rest of the shared set
        Parent = self.titleRow,
    }, { TextColor3 = "TitlingColor", FontFace = "Font" })
    self.body = self.window:Create("TextLabel", {
        Text = locale.t(self.text),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        RichText = true,
        TextSize = bodySize,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 2,
        -- Animation
        TextTransparency = 1, -- In = bodyShown
        Parent = self.main,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self:_applyPresence()
    return self
end
-- Hide what isn't there, row and all. A hidden child costs the layout nothing, but a visible
-- row holding an empty label still spends its 6px of padding, which is what left a body on its
-- own sitting 20 from the top of the card and 14 from the bottom.
function Text:_applyPresence()
    self.titleRow.Visible = self.name ~= "" or self.icon ~= nil
    self.body.Visible = self.text ~= ""
end
-- Swap the body. It rebinds rather than writing the label directly: the window remembers the
-- source each localised property was built from and re-resolves them all on SetLocale, so a
-- direct write would be undone by the next language change, replaced by a translation of the
-- copy this element no longer shows.
function Text:Set(text)
    self.text = tostring(text)
    self.window:_bindLocale(self.body, "Text", self.text)
    self:_applyPresence()
end
-- Swap the title, on the same terms.
function Text:SetTitle(title)
    self.name = tostring(title)
    self.window:_bindLocale(self.title, "Text", self.name)
    self:_applyPresence()
end
function Text:_setShown(shown, animate)
    -- the card, its stroke, the title and the icon are the shared set every element has
    if shown then
        self.window:_revealCommon(self, animate)
    else
        self.window:_hideCommon(self, animate)
    end
    self.window:_reveal(self.body, { TextTransparency = if shown then bodyShown else 1 }, animate)
end
moveable(Text)
return Text
end
__ensureNode("Rayfield/components/toast")
__factories["Rayfield/components/toast"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Toast = {}
Toast.__index = Toast
Toast.__type = "Toast"
-- Utility
local utility = script.Parent.Parent.utility
local variables = require(utility.variables)
local functions = require(utility.functions)
local constants = require(utility.constants)
local image = require(utility.image)
local hapticEngine = require(utility.HapticEngine)
-- Timings (Exponential Out, matching the notification feel).
local slideInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- entry travel
local growInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- slot open/close
local fadeLong = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- fill + stroke
local fadeShort = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- content + shadow
local shrinkInfo = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- exit scale
local iconSize = 24 -- a glyph icon
local avatarSize = 32 -- a user headshot (matches the old "signed in as" card)
local leftPadding = 18 -- inside the pill, before the icon/text
local rightPadding = 18 -- trailing room after the text
-- the avatar (profile-chip) variant sits its headshot closer to the edge like the old card
-- and gives the text extra trailing room
local avatarLeftPadding = 10
local avatarRightPadding = 28
local iconGap = 12 -- icon to text
local stackPadding = 8 -- gap between stacked toasts (lives inside each, so it collapses on exit)
local MIN_WIDTH, MAX_WIDTH = 140, 320
-- Roughly what a stack can show. Past this the oldest is retired early rather than left to
-- march offscreen still running its own dwell loop.
local maxLive = 6
-- how far above its slot the pill starts, so it flies in from off the top of the screen
local offscreenAbove = UDim2.new(0.5, 0, 0.5, -180)
local offscreenBelow = UDim2.new(0.5, 0, 0.5, 180)
local centred = UDim2.new(0.5, 0, 0.5, 0)
-- Auto duration from the text length, clamped to a sensible window (matches notifications).
local function autoDuration(text)
    return math.clamp(#text * 0.06 + 3, 3, 9)
end
-- Accept a bare asset id (number) or any ready image string (rbxassetid/rbxthumb/http).
local function resolveImage(icon)
    if type(icon) == "number" then
        return "rbxassetid://" .. tostring(icon)
    end
    return icon
end
function Toast.new(window, properties, container)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        window = assert(window, "Missing argument #1 (Window expected)"),
        title = properties.title or properties.Title or "",
        subtitle = properties.subtitle or properties.Subtitle,
        icon = properties.icon or properties.Icon,
        -- a user id: shows that user's headshot as a larger, edge-hugging avatar (the profile
        -- chip look). takes precedence over icon.
        avatar = properties.avatar or properties.Avatar,
        -- floor the pill width (content is left-aligned, so the slack becomes right-hand room);
        -- the welcome toast uses this to match the old license card, others just hug
        minWidth = properties.minWidth or properties.MinWidth,
        -- put the subtitle line above the title (for label-over-value toasts like "Signed in
        -- as" / name); default is the usual title-on-top
        subtitleAbove = properties.subtitleAbove or properties.SubtitleAbove or false,
        position = properties.position or "Top",
        _hovered = false,
        _dismissed = false,
    }, Toast)
    self.duration = properties.duration or properties.Duration or autoDuration(self.title .. (self.subtitle or ""))
    -- an avatar is a bigger, edge-hugging headshot with roomier trailing padding; a plain icon
    -- is the compact glyph. these drive both the build below and _measure.
    local hasAvatar = self.avatar ~= nil and self.avatar ~= 0
    local hasIcon = hasAvatar or (self.icon ~= nil and self.icon ~= 0 and self.icon ~= "")
    -- headshots resolve to a local getcustomasset file in secure mode, fetched async - so it may
    -- land after the toast builds, hence the onReady that fills the icon in once it's ready
    self._iconImage = if hasAvatar
        then image.avatar(self.avatar, function(uri)
            -- a slow fetch can land after the toast is gone; dont write to a dead label
            if self.iconLabel and not self._dismissed and self.main.Parent then
                image.assign(self.iconLabel, "Image", uri)
            end
        end)
        elseif hasIcon then resolveImage(self.icon)
        else nil
    self._iconSize = if hasAvatar then avatarSize else iconSize
    self._leftPad = if hasAvatar then avatarLeftPadding else leftPadding
    self._rightPad = if hasAvatar then avatarRightPadding else rightPadding
    self._minWidth = math.clamp(self.minWidth or 0, MIN_WIDTH, MAX_WIDTH)
    local hasSubtitle = self.subtitle ~= nil and self.subtitle ~= ""
    -- Outer frame: the stack item. Invisible; only its height animates (open the slot on
    -- entry, collapse it on exit so neighbours slide up into the gap).
    self.main = self.window:Create("Frame", {
        Name = "Toast",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = constants.zIndex.toast,
        Parent = container or self.window.toasts,
    })
    -- inter-toast gap lives here (not on the stack layout) so it collapses with the card
    self.window:Create("UIPadding", {
        PaddingTop = UDim.new(0, stackPadding),
        Parent = self.main,
    })
    -- Inner body: the visible pill. Centred so the exit width-shrink pulls in symmetrically.
    self.body = self.window:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Size = UDim2.new(1, 0, 1, 0),
        Position = if self.position == "Bottom" then offscreenBelow else offscreenAbove,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Active = true, -- takes clicks for click-to-dismiss
        BorderSizePixel = 0,
        ZIndex = constants.zIndex.toast,
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    })
    self.window:Create("UIGradient", {
        Rotation = 270,
        Offset = Vector2.new(0, -0.1),
        Parent = self.body,
    }, { Color = { "WindowColor", functions.toColorSequence } })
    self.window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.body,
    })
    self.stroke = self.window:Create("UIStroke", {
        Transparency = 1, -- In = 0.9
        Parent = self.body,
    }, { Color = "SurfaceStroke" })
    self.shadow = self.window:CreateGlow(self.body, "ShadowColor", 20, 1) -- In = 0.6
    self.window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, self._leftPad),
        PaddingRight = UDim.new(0, self._rightPad),
        Parent = self.body,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, iconGap),
        Parent = self.body,
    })
    if hasIcon then
        -- glyph icons follow the theme's content colour; an avatar headshot stays untinted so the
        -- photo isn't recoloured. circular to suit both
        self.iconLabel = self.window:Create("ImageLabel", {
            Image = self._iconImage,
            Size = UDim2.fromOffset(self._iconSize, self._iconSize),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            LayoutOrder = 1,
            ZIndex = constants.zIndex.toastContent,
            BackgroundTransparency = 1, -- In = 0.95 (a faint plate behind avatars)
            ImageTransparency = 1, -- In = 0
            Parent = self.body,
        }, if hasAvatar then nil else { ImageColor3 = "ContentColor" })
        self.window:Create("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = self.iconLabel,
        })
    end
    -- text column hugs its content; the body's AutomaticSize is off (we tween its width) so
    -- this fixed height keeps the row centred
    self.container = self.window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, hasSubtitle and 32 or 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 2,
        ZIndex = constants.zIndex.toastContent,
        Parent = self.body,
    })
    self.window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 1),
        Parent = self.container,
    })
    -- the semibold title rides the theme so it tracks secure mode's brand swap and a dev's
    -- fallbackFont; the measure below reads the same key so the hug-width always matches
    self.titleLabel = self.window:Create("TextLabel", {
        Text = self.title,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = if self.subtitleAbove then 2 else 1,
        ZIndex = constants.zIndex.toastContent,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "TitleFont" })
    if hasSubtitle then
        self.subtitleLabel = self.window:Create("TextLabel", {
            Text = self.subtitle,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 14),
            BackgroundTransparency = 1,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = if self.subtitleAbove then 1 else 2,
            ZIndex = constants.zIndex.toastContent,
            TextTransparency = 1, -- In = 0.5
            Parent = self.container,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
    end
    -- Newest on top: the container is top-anchored, so a smaller LayoutOrder sorts higher.
    self.window._toastCount = (self.window._toastCount or 0) + 1
    self.main.LayoutOrder = -self.window._toastCount
    -- a callback that toasts in a loop would stack pills forever, so retire the oldest once
    -- theres more than the stack can show. top and bottom stacks count separately
    local stacks = self.window._liveToasts
    if not stacks then
        stacks = {}
        self.window._liveToasts = stacks
    end
    local live = stacks[self.main.Parent]
    if not live then
        live = {}
        stacks[self.main.Parent] = live
    end
    self._live = live
    table.insert(live, self)
    while #live > maxLive do
        local oldest = table.remove(live, 1)
        if oldest and oldest ~= self then
            task.spawn(oldest._dismiss, oldest)
        end
    end
    self._connections = {
        self.window:Connect(self.body.MouseEnter, function()
            self._hovered = true
        end),
        self.window:Connect(self.body.MouseLeave, function()
            self._hovered = false
        end),
        self.window:Connect(self.body.InputBegan, function(input)
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                self:_dismiss()
            end
        end),
    }
    task.spawn(function()
        self:_show()
    end)
    return self
end
-- Width the pill needs to hug its content, measured without rendering so it grows into place
-- rather than snapping wide first. Height is fixed by line count (icon dictates the minimum).
function Toast:_measure()
    local titleWidth = functions.textWidth(self.window.theme.TitleFont, 16, self.title)
    local subtitleWidth = if self.subtitleLabel
        then functions.textWidth(self.window.theme.Font, 14, self.subtitle)
        else 0
    local textWidth = math.max(titleWidth, subtitleWidth)
    local left = if self.iconLabel then self._leftPad + self._iconSize + iconGap else self._leftPad
    local width = math.clamp(left + textWidth + self._rightPad, self._minWidth, MAX_WIDTH)
    -- past the cap the labels stop hugging: pin them to the text column and truncate, so long
    -- text ends in an ellipsis instead of spilling past the pill edge
    if left + textWidth + self._rightPad > MAX_WIDTH then
        local column = MAX_WIDTH - left - self._rightPad
        for _, label in { self.titleLabel, self.subtitleLabel } do
            if label then
                label.AutomaticSize = Enum.AutomaticSize.None
                label.TextTruncate = Enum.TextTruncate.AtEnd
                label.Size = UDim2.fromOffset(column, label.Size.Y.Offset)
            end
        end
    end
    local textHeight = if self.subtitleLabel then 16 + 1 + 14 else 16
    local height = math.max(textHeight, if self.iconLabel then self._iconSize else 0) + 18
    return width, height
end
-- Enter: open the slot to full height while the pill drops in from above and fades, staggering
-- the content the way a notification does.
function Toast:_show()
    if not self.main.Parent then
        return
    end
    hapticEngine.notify()
    local width, height = self:_measure()
    if self._dismissed or not self.main.Parent then
        return -- evicted mid-measure; dont replay the entrance over the exit
    end
    self.main.Size = UDim2.new(0, width, 0, 0)
    -- +stackPadding because the outer's top padding holds the inter-toast gap
    variables.tweenService:Create(self.main, growInfo, { Size = UDim2.new(0, width, 0, height + stackPadding) }):Play()
    variables.tweenService:Create(self.body, slideInfo, { Position = centred }):Play()
    variables.tweenService:Create(self.body, fadeLong, { BackgroundTransparency = 0 }):Play()
    variables.tweenService:Create(self.stroke, fadeLong, { Transparency = 0.9 }):Play()
    variables.tweenService:Create(self.shadow, fadeShort, { Transparency = 0.6 }):Play()
    variables.tweenService:Create(self.titleLabel, fadeShort, { TextTransparency = 0 }):Play()
    task.wait(0.05)
    if self._dismissed or not self.main.Parent then
        return -- dismissed mid-stagger; dont fight the exit fade
    end
    if self.iconLabel then
        variables.tweenService:Create(self.iconLabel, fadeShort, { BackgroundTransparency = 0.95 }):Play()
        variables.tweenService:Create(self.iconLabel, fadeShort, { ImageTransparency = 0 }):Play()
    end
    task.wait(0.05)
    if self._dismissed or not self.main.Parent then
        return
    end
    if self.subtitleLabel then
        variables.tweenService:Create(self.subtitleLabel, fadeShort, { TextTransparency = 0.5 }):Play()
    end
    -- Dwell, pausing while hovered.
    local elapsed = 0
    while elapsed < self.duration and not self._dismissed and self.main.Parent do
        local dt = task.wait()
        if not self._hovered then
            elapsed += dt
        end
    end
    self:_dismiss()
end
-- Exit: fade out while the pill shrinks (width + height collapse) - the notification exit.
function Toast:_dismiss()
    if self._dismissed then
        return
    end
    self._dismissed = true
    local live = self._live
    local index = live and table.find(live, self)
    if live and index then
        table.remove(live, index)
    end
    if not self.main.Parent then
        return
    end
    variables.tweenService:Create(self.body, fadeLong, { BackgroundTransparency = 1 }):Play()
    variables.tweenService:Create(self.stroke, fadeLong, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.shadow, fadeShort, { Transparency = 1 }):Play()
    variables.tweenService:Create(self.titleLabel, fadeShort, { TextTransparency = 1 }):Play()
    if self.subtitleLabel then
        variables.tweenService:Create(self.subtitleLabel, fadeShort, { TextTransparency = 1 }):Play()
    end
    if self.iconLabel then
        variables.tweenService
            :Create(self.iconLabel, fadeShort, { ImageTransparency = 1, BackgroundTransparency = 1 })
            :Play()
    end
    variables.tweenService:Create(self.body, shrinkInfo, { Size = UDim2.new(1, -60, 1, 0) }):Play()
    local collapse =
        variables.tweenService:Create(self.main, shrinkInfo, { Size = UDim2.new(0, self.main.Size.X.Offset, 0, 0) })
    collapse:Play()
    collapse.Completed:Wait()
    if not self.main.Parent then
        return
    end
    for _, connection in self._connections do
        self.window:Disconnect(connection)
    end
    self.window:DestroySubtree(self.main)
end
return Toast
end
__ensureNode("Rayfield/components/toggle")
__factories["Rayfield/components/toggle"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local Toggle = {}
Toggle.__index = Toggle
Toggle.__type = "Toggle"
-- Utility
local utility = script.Parent.Parent.utility
local valueEvents = require(utility.valueEvents)
-- Variables
local variables = require(utility.variables)
local functions = require(utility.functions)
local moveable = require(utility.moveable)
local lockable = require(utility.lockable)
local locale = require(utility.locale)
local hapticEngine = require(utility.HapticEngine)
function Toggle.new(tab, properties)
    properties = if typeof(properties) == "table" then properties else {}
    local self = setmetatable({
        tab = assert(tab, "Missing argument #1 (Tab expected)"),
        window = tab.window,
        name = properties.name or properties.Name or "Switch",
        icon = properties.icon or properties.Icon,
        description = properties.description or properties.Description,
        forgetState = properties.forgetState or properties.ForgetState or tab.forgetState, -- dont save config for this element if true.
        compact = tab.compact or false, -- true when the host is a Row
        flag = properties.flag
            or properties.Flag
            or (
                not (properties.forgetState or properties.ForgetState or tab.forgetState)
                    and functions.deriveFlagFromName(properties.name or properties.Name or "Switch")
                or nil
            ),
        callback = properties.callback or properties.Callback or function() end,
        value = if (properties.value or properties.Value) ~= nil then (properties.value or properties.Value) else false,
    }, Toggle)
    -- register as a saveable control if flagged (works in a row too)
    self.window:_registerControl(self)
    if self.compact then
        self:_buildCompact()
    else
        self:_buildFull()
    end
    if self.description and not self.compact then
        self.descriptor = require(script.Parent.descriptor).new(self.tab, { description = self.description })
    end
    return self
end
-- the pill switch. same in both layouts; caller places it (pinned right / flex item)
function Toggle:_buildSwitch(parent)
    local window = self.window
    self.functionContainer = window:Create("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(50, 21),
        BackgroundTransparency = 1, -- In = ToggleTrackTransparency
        Parent = parent,
    }, { BackgroundColor3 = "ToggleTrack" })
    window:Create("UICorner", {
        CornerRadius = UDim.new(0, 15),
        Parent = self.functionContainer,
    })
    self.containerStroke = window:Create("UIStroke", {
        Transparency = 1, -- In = 0.85
        Parent = self.functionContainer,
    }, { Color = "SurfaceStroke" })
    self.indicator = window:Create("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(25, 17),
        Position = self.value and UDim2.new(1, -28, 0.5, 0) or UDim2.new(1, -47, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = self.value and self.window.theme.AccentColor or self.window.theme.ToggleKnobOff,
        BackgroundTransparency = 1, -- In = 0.8
        Parent = self.functionContainer,
    })
    window:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.indicator,
    })
    self.indicatorStroke = window:Create("UIStroke", {
        Color = self.value and self.window.theme.AccentStroke or Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- In = 0.7
        Parent = self.indicator,
    })
    -- Accent glow behind the selector; hidden until on (gated by Transparency: 1 hidden, AccentGlow shown)
    self.indicatorGlow = window:CreateGlow(self.indicator, "AccentColor", 20, 1)
    -- Dark wash over the switch for light themes (hidden on dark themes via DarkToggleOverlay).
    self.overlay = window:Create("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(0, 0),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- In = 0
        Parent = self.functionContainer,
    }, { Visible = "DarkToggleOverlay" })
    window:Create("UICorner", {
        CornerRadius = UDim.new(0, 15),
        Parent = self.overlay,
    })
    self.overlayGradient = window:Create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 30, 30)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0.35),
        }),
        Parent = self.overlay,
    })
    return self.functionContainer
end
-- flip, animate, run callback (error-flash on fail), autosave. press anim is per-layout
function Toggle:_performToggle()
    hapticEngine.click()
    self.value = not self.value
    self:_animateIndicator()
    self.window:_siaUsed(self, if self.value then "on" else "off", self.value)
    valueEvents.changed(self)
    self.window:_runGuarded(self, self.callback, self.value)
    self.window:_persist(self)
end
-- full-width: title/icon left, pill pinned right, width-bounce
function Toggle:_buildFull()
    local window = self.window
    self.main = window:Create("Frame", {
        Size = UDim2.new(1, -20, 0, 41),
        BorderSizePixel = 0,
        Name = self.name,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        Parent = self.tab.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    self.stroke = window:StyleElementBody(self.main)
    self.hoverOverlay = window:CreateHoverOverlay(self.main)
    self.container = window:Create("Frame", {
        BorderSizePixel = 0,
        Parent = self.main,
        Size = UDim2.new(0, 170, 0, 16),
        Position = UDim2.new(0, 20, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
    })
    self.containerLayout = window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(250, 16),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        LayoutOrder = 1,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    self.interact = window:Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(1, 0.5),
        AnchorPoint = Vector2.new(1, 0.5),
        TextTransparency = 1,
        ZIndex = 10,
        Parent = self.main,
    })
    -- pill pinned to the right edge
    self:_buildSwitch(self.main)
    self.functionContainer.Position = UDim2.new(1, -15, 0, 20)
    self.functionContainer.AnchorPoint = Vector2.new(1, 0.5)
    self.window:_wireElementHover(self)
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = 1 }
            )
            :Play()
        variables.tweenService
            :Create(
                self.main,
                TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { Size = UDim2.new(1, -26, 0, 41) }
            )
            :Play()
        self:_performToggle()
        task.wait(0.11)
        variables.tweenService
            :Create(
                self.main,
                TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { Size = UDim2.new(1, -20, 0, 41) }
            )
            :Play()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = self.window.theme.ElementStrokeTransparency }
            )
            :Play()
    end)
end
-- compact (row): title left, pill right (SpaceBetween)
function Toggle:_buildCompact()
    local window = self.window
    -- interact sits at ZIndex 10 so the switch pill layers cleanly over the row (see button.luau)
    self.main, self.stroke, self.interact = window:_buildCompactRow(self.tab, self.name, 10)
    self.hoverOverlay = self.interact
    window:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = self.interact,
    })
    -- title left, pill right
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
        Padding = UDim.new(0, 10),
        Parent = self.interact,
    })
    self.container = window:Create("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 0,
        Parent = self.interact,
    })
    -- text gives up room to the pill when tight
    window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.container,
    })
    window:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Parent = self.container,
    })
    if self.icon then
        self.iconLabel = window:Create("ImageLabel", {
            Image = self.icon,
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            LayoutOrder = 0,
            ImageTransparency = 1, -- In = 0
            Parent = self.container,
        }, { ImageColor3 = "ContentColor" })
    end
    self.title = window:Create("TextLabel", {
        Text = locale.t(self.name),
        Size = UDim2.fromOffset(0, 16),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 1,
        TextTransparency = 1, -- In = 0
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    -- grows to its text, shrinks + ellipsizes when tight
    window:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Shrink,
        Parent = self.title,
    })
    -- pill as the right-hand flex item
    self:_buildSwitch(self.interact)
    self.functionContainer.LayoutOrder = 1
    self.window:_wireElementHover(self)
    self.window:ConnectFor(self, self.interact.MouseButton1Click, function()
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = 1 }
            )
            :Play()
        self:_performToggle()
        task.wait(0.11)
        variables.tweenService
            :Create(
                self.stroke,
                TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Transparency = self.window.theme.ElementStrokeTransparency }
            )
            :Play()
    end)
end
function Toggle:_animateIndicator()
    local info = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    if self.indicatorGlow then
        variables.tweenService
            :Create(self.indicatorGlow, info, { Transparency = self.value and self.window.theme.AccentGlow or 1 })
            :Play()
    end
    if self.value then
        variables.tweenService
            :Create(self.indicator, info, {
                Position = UDim2.new(1, -28, 0.5, 0),
                BackgroundColor3 = self.window.theme.AccentColor,
                BackgroundTransparency = 0,
            })
            :Play()
        variables.tweenService
            :Create(self.indicatorStroke, info, { Color = self.window.theme.AccentStroke, Transparency = 0 })
            :Play()
    else
        variables.tweenService
            :Create(self.indicator, info, {
                Position = UDim2.new(1, -47, 0.5, 0),
                BackgroundColor3 = self.window.theme.ToggleKnobOff,
                BackgroundTransparency = self.window.theme.ToggleKnobOffTransparency,
            })
            :Play()
        variables.tweenService
            :Create(self.indicatorStroke, info, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.7 })
            :Play()
    end
end
local toggleReveal = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
-- glow delayed so it doesn't bleed through the fill fade-in on window open
local toggleGlowReveal = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, 0.35)
function Toggle:_setShown(shown, animate)
    local w = self.window
    if shown then
        w:_revealCommon(self, animate)
        -- carry the state colours here too, so revealing on a tab switch also picks up the theme
        w:_reveal(self.indicator, {
            BackgroundColor3 = self.value and w.theme.AccentColor or w.theme.ToggleKnobOff,
            BackgroundTransparency = self.value and 0 or w.theme.ToggleKnobOffTransparency,
        }, animate, toggleReveal)
        w:_reveal(self.indicatorStroke, {
            Color = self.value and w.theme.AccentStroke or Color3.fromRGB(255, 255, 255),
            Transparency = self.value and 0 or 0.7,
        }, animate, toggleReveal)
        w:_reveal(
            self.indicatorGlow,
            { Transparency = self.value and w.theme.AccentGlow or 1 },
            animate,
            toggleGlowReveal
        )
        w:_reveal(self.overlay, { BackgroundTransparency = 0 }, animate, toggleReveal)
        w:_reveal(self.containerStroke, { Transparency = 0.85 }, animate, toggleReveal)
        w:_reveal(
            self.functionContainer,
            { BackgroundTransparency = w.theme.ToggleTrackTransparency },
            animate,
            toggleReveal
        )
    else
        w:_hideCommon(self, animate)
        w:_reveal(self.indicator, { BackgroundTransparency = 1 }, animate, toggleReveal)
        w:_reveal(self.indicatorStroke, { Transparency = 1 }, animate, toggleReveal)
        w:_reveal(self.indicatorGlow, { Transparency = 1 }, animate, toggleGlowReveal)
        w:_reveal(self.overlay, { BackgroundTransparency = 1 }, animate, toggleReveal)
        w:_reveal(self.containerStroke, { Transparency = 1 }, animate, toggleReveal)
        w:_reveal(self.functionContainer, { BackgroundTransparency = 1 }, animate, toggleReveal)
    end
end
-- Re-apply the visuals that aren't plain themeProperties (the knob's state colour + the reveal
-- transparencies) so a runtime ChangeTheme reaches the switch. Called on the visible tab only.
function Toggle:_refreshTheme()
    local t = self.window.theme
    local info = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local ts = variables.tweenService
    ts:Create(self.functionContainer, info, { BackgroundTransparency = t.ToggleTrackTransparency }):Play()
    ts:Create(self.indicator, info, {
        BackgroundColor3 = self.value and t.AccentColor or t.ToggleKnobOff,
        BackgroundTransparency = self.value and 0 or t.ToggleKnobOffTransparency,
    }):Play()
    ts:Create(self.indicatorStroke, info, {
        Color = self.value and t.AccentStroke or Color3.fromRGB(255, 255, 255),
    }):Play()
    if self.indicatorGlow then
        ts:Create(self.indicatorGlow, info, { Transparency = self.value and t.AccentGlow or 1 }):Play()
    end
end
-- Room the compact toggle needs: side padding + icon (and gap) if shown + title text
-- + the gap to the pill + the pill itself. Lets a horizontal group wrap sensibly.
function Toggle:_minWidth()
    local w = 30 + 10 + 50 -- 15+15 padding, 10 gap to pill, 50 pill
    if self.icon then
        w += 21 -- 16 icon + 5 gap
    end
    -- measure what actually renders: the title shows the translated string
    w += functions.textWidth(self.window.theme.Font, 16, locale.resolve(self.name))
    return w
end
moveable(Toggle)
lockable(Toggle)
function Toggle:Set(value, skipCallback)
    local changed = self.value ~= value
    self.value = value
    if changed then
        self:_animateIndicator()
    end
    -- fire even when unchanged: config load calls Set and relies on the callback to apply
    valueEvents.changed(self, skipCallback)
    if not skipCallback then
        self.window:_runGuarded(self, self.callback, self.value)
        self.window:_persist(self) -- skipCallback means apply quietly, so dont autosave either
    end
end
return Toggle
end
__ensureNode("Rayfield/components/window")
__factories["Rayfield/components/window"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Utility
local utility = script.Parent.Parent.utility
local image = require(utility.image)
local functions = require(utility.functions)
local persistence = require(utility.persistence)
local path = require(utility.path)
local valueEvents = require(utility.valueEvents)
local constants = require(utility.constants)
local locale = require(utility.locale)
local log = require(utility.log)
local hapticEngine = require(utility.HapticEngine)
local windowSizing = require(utility.windowSizing)
local layouts = require(utility.layouts)
local chrome = require(script.Parent.chrome)
local search = require(script.Parent.search)
local sidebar = require(script.Parent.sidebar)
-- Variables
local variables = require(utility.variables)
-- Themes
local themes = script.Parent.Parent.themes
-- Module
local Window = {}
Window.__index = Window
-- Default entrance-reveal tween (elements override with their own where needed)
local revealInfo = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
-- The collapsed "pill" main morphs into on Hide, top-anchored the way the old standalone
-- restore button used to sit. showIconOnly trades the label for a round badge.
local collapsedSize = UDim2.fromOffset(185, 50)
local collapsedIconSize = UDim2.fromOffset(50, 50)
local collapsedTop = UDim2.new(0.5, 0, 0, 20)
local topToastOpenPosition = UDim2.new(0.5, 0, 0, 12)
local topToastClosedPosition = UDim2.new(0.5, 0, 0, collapsedTop.Y.Offset + collapsedSize.Y.Offset + 12)
local topToastMoveInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- Width of the top-centre toast stack container. Toasts hug their own content and centre
-- within it, so this just needs to be at least the toast's own max width.
local maxToastWidth = 320
-- Standard element row height, shared by the compact button/toggle scaffold.
local compactRowHeight = 41
-- A locked element just dims: light enough that you can still read what it was, heavy enough
-- that it reads as out of reach. Nothing is laid over the top - a panel covering the row hides
-- the very thing you are being told is locked. The reason goes in the description underneath,
-- where there is nothing to compete with it.
local lockScrimTransparency = 0.55
local lockedDescriptionTransparency = 0.55
-- How the tab selector arrives on first reveal: a quick ripple, capped so a long tab list
-- doesn't turn the entrance into a queue.
local tabStagger = 0.04
local maxStaggeredTabs = 8
-- How often the backstop re-checks the fit, for anything the viewport signal misses.
local viewportReconcileInterval = 2
-- The size the current screen calls for, for this window's layout. Everything downstream (the
-- reveal target, drag clamp, collapse) reads self.size, so it all inherits whatever this returns.
local function fitWindowSize(mode, customSize): UDim2
    local camera = variables.workspace.CurrentCamera
    local vp = camera and camera.ViewportSize
    if customSize and typeof(customSize) == "Vector2" then
        local profile = windowSizing.profile(mode)
        local maxX = if vp and vp.X > 200 then math.floor(vp.X * 0.96) else 1600
        local maxY = if vp and vp.Y > 200 then math.floor(vp.Y * 0.92) else 1000
        local w = math.clamp(math.floor(customSize.X), profile.minSize.X, math.max(profile.minSize.X, maxX))
        local h = math.clamp(math.floor(customSize.Y), profile.minSize.Y, math.max(profile.minSize.Y, maxY))
        return UDim2.fromOffset(w, h)
    end
    return windowSizing.fit(vp, mode)
end
-- Per-corner radii are newer than the oldest clients Rayfield runs on, so a shape that only
-- rounds some of its corners has to check before it asks. Everything still gets a radius on a
-- client without them, just the same one on all four.
local cornerNames = { "TopLeftRadius", "TopRightRadius", "BottomLeftRadius", "BottomRightRadius" }
local perCornerSupported = (function()
    return (
        pcall(function()
            local probe = Instance.new("UICorner")
            probe.TopLeftRadius = UDim.new(0, 1)
            probe:Destroy()
        end)
    )
end)()
-- Resolve the sidebarLayout property: tabs down the left instead of across the top.
local function resolveLayout(value)
    return if value then layouts.sidebar else layouts.top
end
-- Keys that drive a UIGradient and so want a ColorSequence. A dev may pass a plain Color3 for
-- any of these and we widen it to a flat sequence, so a theme reads the same either way.
local gradientKeys = {
    WindowColor = true,
    ElementGradient = true,
    ElementStrokeGradient = true,
    TabBackground = true,
    TabStroke = true,
    SliderProgress = true,
}
local function coerceThemeValue(key, value)
    if gradientKeys[key] and typeof(value) == "Color3" then
        return ColorSequence.new(value)
    end
    return value
end
local function firstColor(value)
    return if typeof(value) == "ColorSequence" then value.Keypoints[1].Value else value
end
local function setTopToastPosition(window, animate)
    local container = window._toastsTop
    if not container then
        return
    end
    local target = if window._collapsedShown then topToastClosedPosition else topToastOpenPosition
    if not animate or window.settings.reducedMotion or container.Position == target then
        container.Position = target
        return
    end
    variables.tweenService:Create(container, topToastMoveInfo, { Position = target }):Play()
end
-- A subtle raised edge for a fill: lighten a dark fill, darken a light one.
local function edgeShade(color, amount)
    local luminance = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
    local target = if luminance > 0.5 then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
    return color:Lerp(target, amount)
end
-- Give a custom theme sensible strokes for free: when it recolours a surface but leaves the
-- matching stroke unset, derive one from the fill so a colours-only theme still reads coherently.
local function deriveStrokes(resolved, overrides)
    if overrides.ElementGradient then
        local fill = firstColor(resolved.ElementGradient)
        if overrides.ElementStroke == nil then
            resolved.ElementStroke = edgeShade(fill, 0.28)
        end
        if overrides.ElementStrokeGradient == nil then
            resolved.ElementStrokeGradient = ColorSequence.new(edgeShade(fill, 0.4))
        end
        if overrides.ElementStrokeHover == nil then
            resolved.ElementStrokeHover = edgeShade(fill, 0.52)
        end
    end
    if overrides.TabBackground and overrides.TabStroke == nil then
        resolved.TabStroke = ColorSequence.new(edgeShade(firstColor(resolved.TabBackground), 0.4))
    end
end
-- Resolve a theme arg to its raw key set: a table is taken as-is (partial is fine), a known
-- name is required, anything else falls back to default. Read-only - callers never mutate it,
-- so the require()-cached module stays clean for other windows.
local function themeOverrides(value)
    if typeof(value) == "table" then
        return value
    elseif typeof(value) == "string" then
        local named = themes:FindFirstChild(string.lower(value))
        if named then
            return require(named)
        end
        -- a typo'd name shouldnt crash the menu; warn and fall back so the UI still builds
        log.warn("Rayfield: unknown theme '" .. value .. "', using default")
    elseif value ~= nil then
        log.warn("Rayfield: invalid theme (expected a built-in name or a theme table), using default")
    end
    return require(themes["default"])
end
-- A complete theme for first paint: default filled in with the given overrides, so a partial
-- custom theme only needs the keys it wants to change and the rest fall back to default.
local function resolveTheme(value)
    local resolved = table.clone(require(themes["default"]))
    local overrides = themeOverrides(value)
    for key, override in overrides do
        resolved[key] = coerceThemeValue(key, override)
    end
    -- only a hand-written table gets derived strokes; a named built-in ships its own.
    if typeof(value) == "table" then
        deriveStrokes(resolved, overrides)
    end
    -- theme modules call brandFont at first require and are cached from then on, so a
    -- fallbackFont set afterwards would never reach them. recompute against the current
    -- stand-in, unless the dev named a font themselves.
    local userTable = if typeof(value) == "table" then value else nil
    if not (userTable and (userTable.Font or userTable.font)) then
        resolved.Font = variables.brandFont(Enum.FontWeight.Medium)
    end
    if not (userTable and (userTable.TitleFont or userTable.titleFont)) then
        resolved.TitleFont = variables.brandFont(Enum.FontWeight.SemiBold)
    end
    return resolved
end
function Window.new(properties)
    properties = if typeof(properties) == "table" then properties else {}
    -- Localization is global to the running UI: a dev translator (if any) and the active locale
    -- live on the locale module. Default the locale to the player's language unless the dev pins
    -- one. Set before any label is built so the first render is already in the right language.
    if properties.translations or properties.Translations then
        locale.register(properties.translations or properties.Translations)
    end
    if properties.translator or properties.Translator then
        locale.translator = properties.translator or properties.Translator
    end
    locale.setActive(properties.locale or properties.Locale or locale.detect())
    -- a dev can pick the stand-in font shown while the brand font downloads in secure mode; set it
    -- before resolveTheme below so the theme's brandFont picks it up
    local fallbackFont = properties.fallbackFont or properties.FallbackFont
    if fallbackFont then
        variables.setFallbackFont(fallbackFont)
    end
    -- the layout decides the window's whole shape, so it has to settle before the first fit
    local layout = resolveLayout(properties.sidebarLayout or properties.SidebarLayout)
    local rawCustomSize = properties.windowSize or properties.WindowSize
    local customSize = if typeof(rawCustomSize) == "Vector2"
        then rawCustomSize
        elseif typeof(rawCustomSize) == "UDim2" then Vector2.new(rawCustomSize.X.Offset, rawCustomSize.Y.Offset)
        else nil
    local bgTransparency = math.clamp(tonumber(properties.opacity or properties.Opacity) or 0, 0, 0.5)
    local self = setmetatable({
        name = properties.name or properties.Name or "Rayfield Window",
        subheading = properties.subtitle or properties.Subtitle,
        layout = layout,
        _customSize = customSize,
        _bgTransparency = bgTransparency,
        size = fitWindowSize(layout.mode, customSize),
        instances = {},
        connections = {},
        icon = properties.icon or properties.Icon,
        showName = properties.showName or properties.ShowName or "Rayfield",
        showIcon = properties.showIcon or properties.ShowIcon or constants.icons.rayfield,
        -- collapse to a round badge rather than an icon-and-label pill
        showIconOnly = properties.showIconOnly or properties.ShowIconOnly or false,
        -- the line under the player's name in the sidebar's profile block
        profileText = properties.profile or properties.Profile,
        themeProperties = {},
        localeProperties = {},
        tabs = {},
        tabSections = {},
        tags = {},
        selectedTab = nil,
        theme = resolveTheme(properties.theme or properties.Theme),
        controls = {},
        configuration = (function()
            local cfg = properties.configuration or properties.Configuration
            if not cfg then
                return {}
            end
            return {
                autoSave = cfg.autoSave or cfg.AutoSave,
                autoLoad = cfg.autoLoad or cfg.AutoLoad,
                fileName = cfg.fileName or cfg.FileName,
                customFolder = cfg.customFolder or cfg.CustomFolder,
            }
        end)(),
    }, Window)
    -- Public, always-live view of every saved control, keyed by flag. Reading returns the
    -- control's current value; assigning routes through its Set so the UI and callback fire.
    self.Flags = setmetatable({}, {
        __index = function(_, flag)
            local control = self.controls[flag]
            return control and control.value
        end,
        __newindex = function(_, flag, value)
            local control = self.controls[flag]
            if not control then
                log.warn("Rayfield: no flag '" .. tostring(flag) .. "' to set")
                return
            end
            control:Set(value)
        end,
        __iter = function()
            local flag
            return function()
                local control
                flag, control = next(self.controls, flag)
                if flag then
                    return flag, control.value
                end
                return nil
            end
        end,
    })
    -- Defaults before anything is built: the sidebar rail reads showProfile as it lays out, and
    -- LoadSettings lands on top of these once the UI exists.
    self.settings = {
        toggleKeybind = Enum.KeyCode.K,
        mouseOverride = true, -- free the cursor while the menu is open (for FPS games that lock it)
        reducedMotion = false,
        keepOnScreen = true, -- clamp the drag so the window cant be pulled off screen
        welcomeToast = true, -- the "signed in as" toast on first open for a new/changed account
        haptics = true, -- buzzes on presses and notifications; silent where the device has none
        showProfile = true, -- the player chip at the base of the sidebar rail
        usageAnalytics = false, -- SIA (utility/sia). Slopix build: off unless the player turns it on
    }
    -- Rayfield Gen2 Screen
    self.screenGui = self:Create("ScreenGui", {
        Name = variables.httpService:GenerateGUID(false),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        Enabled = true,
        DisplayOrder = constants.displayOrder.window,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        Parent = variables.guiContainer,
    })
    -- Window
    self.main = self:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Name = self.name,
        ZIndex = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        -- Animations
        Size = UDim2.fromOffset((self.size.X.Offset - 50), 0),
        BackgroundTransparency = 1, -- In = 0
        Visible = false, -- In == true
        Parent = self.screenGui,
    })
    self.drag = require(script.Parent.drag).new(self)
    self:_buildResizeGrip()
    self.windowCorner = self:Create("UICorner", {
        Parent = self.main,
    }, { CornerRadius = "CornerRoundness" })
    self.windowStroke = self:Create("UIStroke", {
        -- Animations
        Transparency = 1, -- In = 0.95
        Parent = self.main,
    }, { Color = "SurfaceStroke" })
    self.windowGradient = self:Create("UIGradient", {
        Rotation = 270,
        Offset = Vector2.new(0, -0.1),
        Parent = self.main,
    }, { Color = { "WindowColor", functions.toColorSequence } })
    -- Bottom fade - gradient overlay so elements scroll out softly at the base of the content.
    -- Sized and anchored to whatever the layout gives the content: the full window under top
    -- tabs, the card alone beside a sidebar.
    self.bottomFade = self:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1),
        Size = self.layout.fadeSize,
        ZIndex = constants.zIndex.bottomFade,
        -- Animation
        BackgroundTransparency = 1, -- In = 0
        Parent = self.main,
    })
    self.bottomFadeCorner = self:_roundCorners(self.bottomFade, self.layout.fadeCorners)
    self.bottomFadeGradient = self:Create("UIGradient", {
        Rotation = 270,
        Offset = Vector2.new(0, 0.2),
        Transparency = self.layout.fadeTransparency,
        Parent = self.bottomFade,
    }, {
        -- Track the window's colour at its base (keypoint 0 sits at the bottom under Rotation 270)
        -- so elements dissolve into the window instead of a fixed dark smudge on light themes.
        Color = {
            "WindowColor",
            function(color)
                return ColorSequence.new(functions.toColorSequence(color).Keypoints[1].Value)
            end,
        },
    })
    -- Topbar
    self.topbar = self:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, self.layout.topbarHeight),
        -- Active so empty topbar space can catch input directly - tabs/actions/search sit on
        -- top and still get first pick, this is just the backdrop becoming a drag handle
        Active = true,
        Parent = self.main,
    })
    self.topContainer = self:Create("Frame", {
        Size = UDim2.new(0, 300, 0, 24),
        Position = UDim2.new(0, 25, 0.5, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Parent = self.topbar,
    })
    self.topContainerLayout = self:Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.topContainer,
    })
    self.titleContainer = self:Create("Frame", {
        Size = UDim2.fromOffset(50, 24),
        Position = UDim2.new(0, 25, 0.5, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = self.topContainer,
    })
    self.titleContainerLayout = self:Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        FillDirection = Enum.FillDirection.Vertical,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.titleContainer,
    })
    if self.name then
        self.title = self:Create("TextLabel", {
            -- Configurables
            Text = locale.t(self.name), -- window name
            FontFace = variables.brandFont(Enum.FontWeight.Medium),
            Size = UDim2.fromOffset(50, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            TextSize = 20,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            -- Animations
            TextTransparency = 1, -- In = 0
            Parent = self.titleContainer,
        }, { FontFace = "Font", TextColor3 = "TitlingColor" })
    end
    if self.icon then
        self.topbarIcon = self:Create("ImageLabel", {
            Image = self.icon,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(32, 32),
            -- Animation
            ImageTransparency = 1, -- In = 0
            Parent = self.topContainer,
        }, { ImageColor3 = "TitlingColor" })
    end
    if self.subheading then
        self.subtitle = self:Create("TextLabel", {
            -- Configurables
            Text = locale.t(self.subheading), -- window name
            Size = UDim2.fromOffset(50, 12),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            -- Animations
            TextTransparency = 1, -- In = 0.7
            Parent = self.titleContainer,
        }, { TextColor3 = "TitlingColor", FontFace = "Font" })
    end
    local tagsLeft = string.lower(properties.tagAlignment or properties.TagAlignment or "right") == "left"
    self.tagContainer = self:Create("Frame", {
        AnchorPoint = Vector2.new(if tagsLeft then 0 else 1, 0.5),
        Position = UDim2.new(0, 25, 0.5, 0),
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Visible = false,
        Parent = if tagsLeft then self.topContainer else self.topbar,
    })
    self.tagContainerLayout = self:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.tagContainer,
    })
    -- Shadow (Transparency 1 here, tweened to 0.6 on show)
    self.windowShadow = self:CreateGlow(self.main, "ShadowColor", 20, 1)
    -- Elements Preparation
    -- Anchored bottom-right in both layouts: under top tabs it fills the width, beside a
    -- sidebar it gives the rail its slice off the left and becomes a card in the corner.
    self.elements = self:Create("Frame", {
        Size = UDim2.new(1, 0, 1, -self.layout.chromeHeight),
        Position = UDim2.fromScale(1, 1),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = self.main,
    })
    if self.layout.mode == "sidebar" then
        self.elementsCorner = self:_roundCorners(self.elements, self.layout.cardCorners)
        self.elementsStroke = self:Create("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            -- Animation
            Transparency = 1, -- In = 0
            Parent = self.elements,
        }, { Color = "SurfaceStroke" })
        -- the rim is the gradient's job: a diagonal sweep that's brightest at the top-left
        -- corner and gone by the bottom-right, where the window's own stroke already runs
        self:Create("UIGradient", {
            Rotation = self.layout.cardStrokeRotation,
            Transparency = self.layout.cardStrokeTransparency,
            Parent = self.elementsStroke,
        })
    end
    self.elementsLayout = self:Create("UIPageLayout", {
        Animated = true,
        Padding = UDim.new(0, 0),
        FillDirection = self.layout.pageDirection,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        -- Tabs switch via the topbar only. Kill the built-in input so scrolling a long page
        -- (or a nudge on a controller) never flips to another tab under you.
        ScrollWheelInputEnabled = false,
        GamepadInputEnabled = false,
        TouchInputEnabled = false,
        EasingStyle = Enum.EasingStyle.Exponential,
        TweenTime = 0.4,
        Parent = self.elements,
    })
    -- Tabs Preparation. Either shape is `tabList` from here on, so nothing downstream has to
    -- know which one it got.
    if self.layout.mode == "sidebar" then
        sidebar.build(self, self.layout)
        sidebar.applyWidth(self, layouts.railWidthFor(self.layout, self.size.X.Offset))
    else
        self.tabList = self:Create("ScrollingFrame", {
            Name = "Tabs",
            Active = true,
            Size = UDim2.new(1, 0, 0, self.layout.tabStripHeight),
            Position = UDim2.new(0.5, 0, 0, self.layout.tabStripTop),
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 0,
            ScrollBarImageTransparency = 1,
            ScrollingDirection = Enum.ScrollingDirection.X,
            Parent = self.main,
        })
        self.tabListLayout = self:Create("UIListLayout", {
            Padding = UDim.new(0, 7),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = self.tabList,
        })
        self:Create("UIPadding", {
            PaddingLeft = UDim.new(0, 22),
            PaddingRight = UDim.new(0, 10),
            Parent = self.tabList,
        })
    end
    -- Actions
    self.actionContainer = self:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        Position = UDim2.new(1, -20, 0.5, 0),
        BackgroundTransparency = 1,
        Parent = self.topbar,
    })
    self.actionsListLayout = self:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.actionContainer,
    })
    if not tagsLeft then
        -- Follow the actual action strip, including custom actions and changes of layout.
        local function placeTags()
            self.tagContainer.Position = UDim2.new(1, -32 - self.actionContainer.AbsoluteSize.X, 0.5, 0)
        end
        self:Connect(self.actionContainer:GetPropertyChangedSignal("AbsoluteSize"), placeTags)
        placeTags()
    end
    self.rfSettings = self:CreateTab({
        name = "Rayfield Settings",
        customOrder = 1000,
        neglectSelector = true,
        -- everything here is ephemeral: these controls persist to rayfield.rfld via SaveSettings,
        -- never the user's config. children inherit this, so none of them opt out individually.
        forgetState = true,
    })
    require(script.Parent.action).new(self, {
        name = "Close",
        icon = constants.icons.close,
        order = 1,
        callback = function()
            self:ToggleHide()
        end,
    })
    self.minimiseAction = require(script.Parent.action).new(self, {
        name = "Minimise",
        icon = constants.icons.minimise,
        order = 2,
        callback = function()
            self:ToggleMinimise()
        end,
    })
    self.settingsAction = require(script.Parent.action).new(self, {
        name = "Settings",
        icon = constants.icons.settings,
        order = 3,
        linkedTab = self.rfSettings,
        callback = function()
            self.rfSettings:Select()
        end,
    })
    search.build(self)
    -- the field is built after the rail, so hand it the width the rail actually settled on
    self:_applyRailWidth()
    self.unloaded = false
    self.minimised = false
    self.hidden = true
    self.animating = false
    self._revealing = false
    self.hasShownOnce = false
    self._collapsedShown = false
    -- saved settings land after the rail was built against the defaults, so let it settle again
    self:LoadSettings()
    if self.layout.mode == "sidebar" then
        sidebar.reflowProfile(self)
        sidebar.setSubtitle(self, self.profileText)
    end
    hapticEngine.setContainer(self.screenGui) -- effects live with the interface, not the workspace
    hapticEngine.setEnabled(self.settings.haptics) -- honour a saved off before any interaction
    self:_siaStart(properties)
    chrome.buildCollapsedFace(self)
    self:_bindKeybind()
    self:_bindMouseOverride()
    self:_bindTopbarDrag()
    self:_watchViewport()
    self:_buildSettingsUI()
    return self
end
-- start or stop the gradient drift to match the current theme. called on build and on every
-- ChangeTheme, so switching into or out of an animated theme takes effect either way.
function Window:_syncLiveAnimation()
    if self.settings.reducedMotion or not self.theme.LiveAnimation then
        self._liveAnimating = false
        if self._liveTween then
            self._liveTween:Cancel()
        end
        return
    end
    if self._liveAnimating then
        return -- already drifting
    end
    self._liveAnimating = true
    -- generation stamp: an old loop parked in Completed:Wait() through a static->animated
    -- swap wakes up stale and exits, instead of drifting alongside the new loop
    self._liveGeneration = (self._liveGeneration or 0) + 1
    local generation = self._liveGeneration
    task.spawn(function()
        local out = true
        local tweenInfo = TweenInfo.new(10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        while self._liveGeneration == generation and self._liveAnimating and not self.unloaded do
            local tweenW = variables.tweenService:Create(self.windowGradient, tweenInfo, {
                Offset = Vector2.new(if out then 0.4 else -0.2, 0),
                Rotation = (if out then 220 else 280),
            })
            self._liveTween = tweenW
            tweenW:Play()
            tweenW.Completed:Wait()
            out = not out
        end
        if self._liveGeneration == generation then
            self._liveAnimating = false
            self._liveTween = nil
        end
    end)
end
function Window:ChangeTheme(theme)
    -- A named theme fully switches: resolve against default so keys it omits reset rather than
    -- lingering from the previous theme. A partial table just overrides the keys it names.
    local overrides = if typeof(theme) == "table" then theme else resolveTheme(theme)
    for name, value in overrides do
        self.theme[name] = coerceThemeValue(name, value)
    end
    -- match the constructor: a hand-written table gets derived strokes for the keys it changes
    if typeof(theme) == "table" then
        deriveStrokes(self.theme, overrides)
    end
    for instance, properties in self.themeProperties do
        for property, value in properties do
            local targetValue = if typeof(value) == "table" then value[2](self.theme[value[1]]) else self.theme[value]
            if typeof(targetValue) == "Color3" or typeof(targetValue) == "number" then
                variables.tweenService
                    :Create(
                        instance,
                        TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { [property] = targetValue }
                    )
                    :Play()
            else
                instance[property] = targetValue
            end
        end
    end
    -- themeProperties above only carry plain colours; reveal-driven transparencies and state
    -- colours (the toggle knob, field fills, glows) aren't, so refresh the elements to reach
    -- them on a live swap. Every tab's elements stay shown (just page-clipped), settings
    -- included, so refresh them all; groups forward the call to their children.
    if self.hidden then
        -- a hidden window has nothing to animate into, so defer the refresh to the next Show
        -- rather than dropping it and reopening with the old themes state colours
        self._themeRefreshPending = true
    else
        self:_refreshElementThemes()
    end
    self:_syncLiveAnimation()
end
function Window:_refreshElementThemes()
    for _, tab in self.tabs do
        for _, element in tab.elements do
            if element._refreshTheme then
                element:_refreshTheme()
            end
        end
    end
end
function Window:CreateTab(properties)
    assert(not self.unloaded, "Cannot create a tab on an unloaded window.")
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        pcall(function()
            if getthreadidentity() < 8 then
                setthreadidentity(8)
            end
        end)
    end
    local newTab = require(script.Parent.tab).new(self, properties)
    table.insert(self.tabs, newTab)
    if self._sia then
        self._sia:tabName(#self.tabs, newTab.name)
    end
    if not newTab.neglectSelector then
        local isFirstVisible = true
        for _, tab in self.tabs do
            if tab ~= newTab and not tab.neglectSelector and not tab.locked then
                isFirstVisible = false
                break
            end
        end
        if isFirstVisible and not newTab.locked then
            newTab:Select(true)
        end
        -- a tab built after the window is already open reveals its pill right away, the
        -- same way _register shows late elements. hidden/minimised windows reveal on restore.
        if not self.hidden and not self.minimised then
            newTab.topbarItem.Visible = true
            newTab:_applyVisual(
                if self.selectedTab == newTab then "selected" else "unselected",
                TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            )
        end
    end
    return newTab
end
-- A heading in the sidebar rail. Same props as a tab's CreateSection, and it groups the tab
-- rows created after it the way that one groups elements. Sidebar layout only.
function Window:CreateSection(properties)
    assert(not self.unloaded, "Cannot create a section on an unloaded window.")
    local section = require(script.Parent.tabSection).new(self, properties)
    table.insert(self.tabSections, section)
    -- built after the window is already open: reveal it now, the same way a late tab reveals
    -- its row rather than waiting for the next open
    if not section.inert and not self.hidden and not self.minimised then
        section:_setVisible(true)
        section:_setShown(true, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
    end
    return section
end
-- Sections ride with the rows they label, so every path that fades or hides the rail's rows
-- says the same thing to them.
function Window:_setTabSectionsShown(shown, tweenInfo)
    for _, section in self.tabSections do
        section:_setShown(shown, tweenInfo)
    end
end
function Window:_setTabSectionsVisible(visible)
    for _, section in self.tabSections do
        section:_setVisible(visible)
    end
end
function Window:CreateTag(properties)
    assert(not self.unloaded, "Cannot create a tag on an unloaded window.")
    local newTag = require(script.Parent.tag).new(self, properties)
    table.insert(self.tags, newTag)
    return newTag
end
-- SIA (utility/sia): anonymous counts of what players use. Off when the player
-- turned it off here, set getgenv().RAYFIELD_ANALYTICS = false, or in Studio. Every call is
-- a no-op without it, and none of them can slow or break the window.
function Window:_siaStart(properties)
    if not self.settings.usageAnalytics or variables.runService:IsStudio() then
        return
    end
    local optedOut = false
    pcall(function()
        optedOut = getgenv().RAYFIELD_ANALYTICS == false
    end)
    if optedOut then
        return
    end
    local ok, sia = pcall(function()
        return require(script.Parent.Parent.utility.sia).new({
            token = constants.siaToken,
            lib = "gen2",
            libVersion = constants.version,
            subtitle = properties and (properties.subtitle or properties.Subtitle),
            theme = if typeof(properties and properties.theme) == "string"
                then properties.theme
                elseif properties and properties.theme ~= nil then "custom"
                else "default",
            script = {
                name = properties and properties.name,
                id = properties and properties.scriptId,
                token = properties and properties.scriptToken,
            },
        })
    end)
    if ok then
        self._sia = sia
        sia:window("open")
    end
end
local SIA_VALUE = { [true] = 1, [false] = 0 }
-- The element's tab position, for its place in the layout.
-- A tab's place for SIA: Rayfield's own settings page is tab 0, the script's tabs follow.
function Window:_siaTab(tab)
    if tab == self.rfSettings then
        return 0
    end
    return table.find(self.tabs, tab) or 0
end
function Window:_siaElement(element, kind)
    if not self._sia then
        return
    end
    element._sia = self._sia:element(kind, element.name, self:_siaTab(element.tab))
    element._siaKind = kind
    if element.description then
        self._sia:describe(element._sia, element.description)
    end
    self:_siaState(element)
end
-- A player did something with an element (never a script's own Set). value: 0..1 where the
-- element has one (a toggle's state, a slider's share of its range).
function Window:_siaUsed(element, action, value)
    if not self._sia or not element._sia then
        return
    end
    if type(value) == "boolean" then
        value = SIA_VALUE[value]
    end
    self._sia:used(element._sia, action, value)
end
-- Register a saveable control under its flag. Keeps flags unique so two same-named
-- elements dont clobber each other's saved value. Updates control.flag to the key we
-- actually stored under and returns it.
function Window:_registerControl(control)
    if not control.flag or control.flag == "" or control.forgetState then
        return
    end
    local flag = control.flag
    if self.controls[flag] then
        local n = 2
        while self.controls[flag .. n] do
            n += 1
        end
        flag = flag .. n
        log.warn(
            "Rayfield: duplicate config flag '"
                .. control.flag
                .. "', saving this one as '"
                .. flag
                .. "'. Set a unique flag to keep it stable across sessions."
        )
    end
    control.flag = flag
    self.controls[flag] = control
    return flag
end
-- Restore an element built after the config was already loaded. autoLoad only fires once on
-- first Show, so without this a late element (one built after a remote fetch, say) keeps its
-- default and the next autosave writes that default over the saved value.
-- Called from the CreateX tails once the element is fully built, since _registerControl runs
-- mid-construction and :Set would touch instances that dont exist yet.
function Window:_restoreLate(element)
    if not self._loadedConfig or not element.flag or element.forgetState then
        return
    end
    local wasLoading = self._loading
    self._loading = true -- dont autosave the value we just read back
    persistence.applyTo(element, self._loadedConfig[element.flag])
    self._loading = wasLoading
end
-- Autosave a control's value after an interactive or programmatic change, when the window is
-- set to autoSave and the control opts into persistence. Every Set/commit path funnels here so
-- persistence stays uniform across elements.
-- A control's current value as SIA keeps it: what the player left it at, whoever set it.
function Window:_siaState(control)
    if not self._sia or not control._sia then
        return
    end
    local kind, v = control._siaKind, nil
    if kind == "toggle" then
        v = if control.value then 1 else 0
    elseif kind == "slider" and control.range then
        local span = control.range[2] - control.range[1]
        v = if span > 0 then (control.value - control.range[1]) / span else 0
    end
    if v then
        self._sia:state(control._sia, v)
    end
end
function Window:_persist(control)
    -- _loading: a config restore fires every control's callback, but must not autosave back over
    -- the file it's reading (or storm Save once per control)
    self:_siaState(control)
    if control.flag and not control.forgetState and self.configuration.autoSave and not self._loading then
        task.spawn(self.Save, self)
    end
end
-- Drop a control from the flag registry when its element is removed, so Save/Load and the
-- Flags view never touch a destroyed instance.
function Window:_unregisterControl(control)
    if control.flag and self.controls[control.flag] == control then
        self.controls[control.flag] = nil
    end
end
-- find a keybind element currently bound to `key`, skipping `exclude` and unbound keys. lets
-- the menu-toggle keybind refuse a key an element keybind already owns. keybinds only live at
-- tab level (groups dont hold them), so a scan over each tab's elements catches them all.
function Window:_keybindUsing(key, exclude)
    if typeof(key) ~= "EnumItem" or key == Enum.KeyCode.Unknown then
        return nil
    end
    for _, tab in self.tabs do
        for _, element in tab.elements do
            if element ~= exclude and element.__type == "Keybind" and element.value == key then
                return element
            end
        end
    end
    return nil
end
function Window:Notify(properties)
    if self.unloaded then
        return -- nothing to parent into once the ScreenGui is gone
    end
    if not self.notifications then
        self.notifications = self:Create("Frame", {
            Name = "Notifications",
            Size = UDim2.new(0, 300, 0, 800),
            Position = UDim2.new(1, -20, 1, -20),
            AnchorPoint = Vector2.new(1, 1),
            BackgroundTransparency = 1,
            Parent = self.screenGui,
        })
        self:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            -- No padding here: the gap lives inside each notification so removing
            -- one doesn't drop an external gap and jolt the stack.
            Padding = UDim.new(0, 0),
            Parent = self.notifications,
        })
    end
    return require(script.Parent.notification).new(self, properties)
end
-- Top-centre / bottom-centre toast stack. Like Notify but for brief, centred messages that drop
-- in from the top (or rise from the bottom) of the screen (newest on top). Each toast takes
-- { title, subtitle?, icon?, duration?, position? }.
function Window:Toast(properties)
    if self.unloaded then
        return
    end
    -- both casings and any case for the value, like every other toast property
    properties = if typeof(properties) == "table" then properties else {}
    local position = properties.position or properties.Position or "Top"
    local isTop = typeof(position) ~= "string" or position:lower() ~= "bottom"
    properties.position = if isTop then "Top" else "Bottom"
    local containerKey = if isTop then "_toastsTop" else "_toastsBottom"
    local container = self[containerKey]
    if not container then
        container = self:Create("Frame", {
            Name = "Toasts",
            Size = UDim2.new(0, maxToastWidth, 1, -24),
            Position = if isTop then topToastOpenPosition else UDim2.new(0.5, 0, 1, -12),
            AnchorPoint = if isTop then Vector2.new(0.5, 0) else Vector2.new(0.5, 1),
            BackgroundTransparency = 1,
            ZIndex = constants.zIndex.toast,
            Parent = self.screenGui,
        })
        self:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = if isTop then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            -- gap lives inside each toast so removing one collapses its gap with it
            Padding = UDim.new(0, 0),
            Parent = container,
        })
        self[containerKey] = container
        -- the pill may already hold the top slot, so let the one rule place it rather than
        -- restating it here. nothing's been on screen yet, so there's nothing to move
        if isTop then
            setTopToastPosition(self, false)
        end
    end
    return require(script.Parent.toast).new(self, properties, container)
end
-- Centred modal over a dimmed backdrop. Takes { title, subtitle?, icon?, content?, boxes?,
-- options?, dismissable? } - give it options for a choice dialog, or boxes for a changelog.
-- Returns the popup handle (call :Close() to dismiss it yourself).
function Window:Popup(properties)
    if self.unloaded then
        return
    end
    return require(script.Parent.popup).new(self, properties)
end
-- Keep the same completion handlers for instant and animated transitions.
function Window:_transition(instance, info, props, done)
    if self.settings.reducedMotion then
        for key, value in props do
            instance[key] = value
        end
        if done then
            done()
        end
        return
    end
    local tween = variables.tweenService:Create(instance, info, props)
    if done then
        tween.Completed:Connect(done)
    end
    tween:Play()
end
function Window:_afterMotion(seconds, callback)
    if self.settings.reducedMotion then
        callback()
    else
        task.delay(seconds, callback)
    end
end
function Window:Hide()
    -- idempotent: a second Hide while collapsed would capture the pill spot as the
    -- restore position and teleport the window there on the next Show
    if self.animating or self.hidden then
        return
    end
    if self._sia then
        self._sia:window("minimise")
    end
    -- drop out of search first so we grow back into the normal tab view on next show. tabList
    -- stays hidden here since the collapse hides it anyway; Show re-enables it.
    if self._searching then
        search.close(self, { showTabs = false, jumpTo = self.selectedTab and self.selectedTab.tabPage })
    end
    -- a keybind left recording would capture the next keypress against an invisible UI and
    -- eat the toggle key
    if self._recordingKeybind then
        self._recordingKeybind:_stopRecording()
    end
    self.animating = true
    self._revealing = true
    self.hidden = true
    self.collapsedInteract.Visible = false -- re-shown once the collapse settles, below
    -- closing while minimised closes properly rather than leaving a stale minimised state -
    -- Show always grows back to the full (non-minimised) layout, so the flag and icon need
    -- to agree with that
    if self.minimised then
        self.minimised = false
        image.assign(self.minimiseAction.iconLabel, "Image", constants.icons.minimise) -- back to the minimise icon
    end
    -- remember where the window sat so Show grows it back to the same spot
    self._restorePosition = self.main.Position
    local home, size = self:_collapsedRect()
    local fadeInfo = if self.settings.reducedMotion
        then nil
        else TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    -- one continuous move for the whole collapse: size and position tween together on the
    -- same curve so they stay perfectly in sync, no seam between separate legs
    local moveInfo = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)
    local cornerInfo = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)
    local faceInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    -- shrink the drag bar back down the same way it grows in on first reveal, instead of
    -- just cutting it
    self:_transition(self.drag.dragCosmetic, fadeInfo, { Size = UDim2.fromOffset(0, 4), BackgroundTransparency = 1 })
    self:_afterMotion(0.18, function()
        if not self.hidden then
            return
        end
        self.drag.drag.Visible = false
    end)
    -- fade the window's own chrome out; main keeps its own background/gradient/corner the
    -- whole time, it just reshapes underneath - there's nothing to hand off to
    self:_fadeSurfaces(false, fadeInfo)
    if self.title then
        self:_transition(self.title, fadeInfo, { TextTransparency = 1 })
    end
    if self.subtitle then
        self:_transition(self.subtitle, fadeInfo, { TextTransparency = 1 })
    end
    if self.topbarIcon then
        self:_transition(self.topbarIcon, fadeInfo, { ImageTransparency = 1 })
    end
    for _, action in ipairs(self.actionContainer:GetChildren()) do
        if action:IsA("Frame") then
            self:_transition(action.ImageLabel, fadeInfo, { ImageTransparency = 1 })
        end
    end
    for _, tag in self.tags do
        tag:_setShown(false, fadeInfo)
    end
    for _, tab in pairs(self.tabs) do
        if not tab.neglectSelector and tab.topbarItem then
            tab:_applyVisual("hidden", fadeInfo)
        end
    end
    self:_setTabSectionsShown(false, fadeInfo)
    self:_fadeSelectedElementsOut()
    -- collapse into the pill in one continuous move - size and position tweened together
    -- so they stay perfectly in sync throughout
    self:_transition(self.main, moveInfo, { Size = size, Position = home }, function()
        -- any end to the collapse settles it, cancelled included. a tween that stops early
        -- still has to hand input back, or the pill sits dead and Show can never run again
        if self.unloaded or not self.hidden then
            return
        end
        -- The pill now occupies the top-centre slot. Move the stack only when the frame says
        -- the collapse is complete, so this cannot drift from the animation that creates it.
        self._collapsedShown = true
        setTopToastPosition(self, true)
        self.collapsedInteract.Visible = true
        self.animating = false
        self._revealing = false
    end)
    self:_transition(self.windowCorner, cornerInfo, { CornerRadius = UDim.new(1, 0) })
    -- once the chrome's faded, drop it and the scrolling content so nothing squashes/pokes
    -- out as the frame shrinks around it, then bring the collapsed face up over the top
    self:_afterMotion(0.18, function()
        if not self.hidden then
            return
        end
        self.topbar.Visible = false
        self:_setContentVisible(false)
        chrome.setCollapsedShown(self, true, if self.settings.reducedMotion then nil else faceInfo)
    end)
end
function Window:ToggleHide()
    if self.animating then
        return
    end
    if self.hidden then
        self:Show()
    else
        self:Hide()
    end
end
function Window:ToggleMinimise()
    if self.animating or self.hidden then
        return
    end
    if self._sia then
        self._sia:window(if self.minimised then "restore" else "minimise")
    end
    -- minimising drops out of search back to the tab view first, so it grows back normally
    if self._searching then
        search.close(self, { showTabs = true })
    end
    self.animating = true
    local sizeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    local fadeInfo = if self.settings.reducedMotion
        then nil
        else TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    if self.minimised then
        self.minimised = false
        image.assign(self.minimiseAction.iconLabel, "Image", constants.icons.minimise) -- back to the minimise icon
        self:_transition(self.main, sizeInfo, { Size = self.size })
        self:_fadeSurfaces(true, fadeInfo)
        self:_transition(self.drag.drag, sizeInfo, {
            Position = UDim2.new(
                self.main.Position.X.Scale,
                self.main.Position.X.Offset,
                self.main.Position.Y.Scale,
                self.main.Position.Y.Offset + self.size.Y.Offset / 2 + 15
            ),
        })
        -- once the window's grown back, fade the content and tab pills in rather than
        -- snapping them visible
        self:_afterMotion(0.2, function()
            if self.minimised or self.hidden then
                return -- re-minimised or hidden mid animation
            end
            self:_setContentVisible(true)
            for _, tab in pairs(self.tabs) do
                if not tab.neglectSelector and tab.topbarItem then
                    tab.topbarItem.Visible = true
                    tab:_applyVisual(if self.selectedTab == tab then "selected" else "unselected", fadeInfo)
                end
            end
            self:_setTabSectionsVisible(true)
            self:_setTabSectionsShown(true, fadeInfo)
            self:_revealElements(0.035, 0.4)
        end)
        self:_afterMotion(0.5, function()
            self.animating = false
        end)
    else
        self.minimised = true
        image.assign(self.minimiseAction.iconLabel, "Image", constants.icons.maximise) -- maximise icon while minimised
        -- fade the content + tab pills out instead of cutting them, then hide them once faded
        -- so they don't sit clipped under the collapsed bar
        self:_fadeSelectedElementsOut()
        for _, tab in pairs(self.tabs) do
            if not tab.neglectSelector and tab.topbarItem then
                tab:_applyVisual("hidden", fadeInfo)
            end
        end
        self:_setTabSectionsShown(false, fadeInfo)
        self:_afterMotion(0.3, function()
            if not self.minimised then
                return -- restored mid animation
            end
            self:_setContentVisible(false)
            for _, tab in pairs(self.tabs) do
                if not tab.neglectSelector and tab.topbarItem then
                    tab.topbarItem.Visible = false
                end
            end
            self:_setTabSectionsVisible(false)
        end)
        self:_fadeSurfaces(false, fadeInfo)
        self:_transition(self.main, sizeInfo, { Size = UDim2.fromOffset(self.size.X.Offset, self.layout.topbarHeight) })
        self:_transition(self.drag.drag, sizeInfo, {
            Position = UDim2.new(
                self.main.Position.X.Scale,
                self.main.Position.X.Offset,
                self.main.Position.Y.Scale,
                self.main.Position.Y.Offset + self.layout.topbarHeight / 2 + 15
            ),
        })
        self:_afterMotion(0.5, function()
            self.animating = false
        end)
    end
end
-- Park the drag bar under the window's bottom edge, matching whichever positioning the window
-- itself uses so a centred window stays centred and a dragged one stays where it was left.
function Window:_syncDragBar()
    local bar = self.drag and self.drag.drag
    if not bar then
        return
    end
    local position = self.main.Position
    local below = self.size.Y.Offset / 2 + 15
    bar.Position = UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale, position.Y.Offset + below)
end
-- Pull a dragged window back on screen after a re-fit, the same way a drag clamps. A window
-- parked near an edge would otherwise end up half off it when the viewport shrinks underneath.
-- Where a position ends up once the current size has to fit on the current screen. Returns it
-- unchanged when theres nothing to do, so callers can compare.
function Window:_clampedPosition(position: UDim2): UDim2
    if not self.settings or not self.settings.keepOnScreen then
        return position
    end
    -- untouched windows sit on scale and are centred, so theyre on screen by construction -
    -- clamping would only freeze them to offsets and stop them recentring later
    if position.X.Scale ~= 0 or position.Y.Scale ~= 0 then
        return position
    end
    local screen = self.screenGui.AbsoluteSize
    local halfX, halfY = self.size.X.Offset / 2, self.size.Y.Offset / 2
    local margin = 8
    -- math.max in case the window is bigger than the screen
    local x = math.clamp(position.X.Offset, halfX + margin, math.max(halfX + margin, screen.X - halfX - margin))
    local y = math.clamp(position.Y.Offset, halfY + margin, math.max(halfY + margin, screen.Y - halfY - margin))
    if x == position.X.Offset and y == position.Y.Offset then
        return position
    end
    return UDim2.fromOffset(x, y)
end
function Window:_clampToScreen()
    self.main.Position = self:_clampedPosition(self.main.Position)
end
-- Take the size the current screen calls for. Only a live window is resized on the spot;
-- hidden, minimised or mid-animation ones just bank the size and pick it up on their next
-- show, so a rotation cant yank a collapsed pill back open.
function Window:_applyWindowSize()
    if self.unloaded then
        return
    end
    local size = fitWindowSize(self.layout.mode, self._customSize)
    local changed = size ~= self.size
    self.size = size
    -- the rail is sized off main, so setting it now is right whether main resizes on the spot
    -- below or grows into the banked size on its next show
    self:_applyRailWidth()
    -- a window mid-animation is already tweening toward the old size, so bank the change and
    -- let the reconcile apply it once the tween is done rather than fighting it
    if self.hidden or self.minimised or self.animating or self._revealing then
        self._pendingResize = self._pendingResize or changed
        return
    end
    if not changed and not self._pendingResize then
        return
    end
    self._pendingResize = false
    self.main.Size = size
    self:_clampToScreen()
    self:_syncDragBar()
end
-- The rail keeps its labels while there's width to spare and drops to icons when there isn't,
-- so the content card never pays for them. No-op outside the sidebar layout.
function Window:_applyRailWidth()
    if self.layout.mode ~= "sidebar" then
        return
    end
    sidebar.applyWidth(self, layouts.railWidthFor(self.layout, self.size.X.Offset))
end
-- Follow the screen. The property signal is the fast path, but CurrentCamera gets swapped
-- (respawn, or a game replacing it) and a listener bound to the old camera dies silently, so
-- rebind on the swap and keep a slow reconcile behind it as the backstop.
function Window:_watchViewport()
    local cameraConnection: RBXScriptConnection? = nil
    local pending = false
    local function request()
        -- a rotation fires a burst of intermediate sizes, so settle on the last one
        if pending then
            return
        end
        pending = true
        task.defer(function()
            pending = false
            self:_applyWindowSize()
        end)
    end
    local function bind()
        if cameraConnection then
            self:Disconnect(cameraConnection)
            cameraConnection = nil
        end
        local camera = variables.workspace.CurrentCamera
        if camera then
            cameraConnection = self:Connect(camera:GetPropertyChangedSignal("ViewportSize"), request)
        end
        request()
    end
    self:Connect(variables.workspace:GetPropertyChangedSignal("CurrentCamera"), bind)
    bind()
    -- Backstop for anything the signals miss. Heartbeat rather than a wait loop so it rides the
    -- normal connection cleanup and cant spin if the scheduler hands back a wait that never yields.
    local sinceReconcile = 0
    self:Connect(variables.runService.Heartbeat, function(delta: number)
        sinceReconcile += delta
        if sinceReconcile < viewportReconcileInterval then
            return
        end
        sinceReconcile = 0
        self:_applyWindowSize()
    end)
end
function Window:_bindKeybind()
    self:Connect(variables.userInputService.InputBegan, function(input, processed)
        if processed or self._recordingKeybind then
            return -- a keybind element is mid-rebind, dont eat its capture
        end
        local toggle = self.settings.toggleKeybind
        if toggle ~= Enum.KeyCode.Unknown and (input.KeyCode == toggle or input.UserInputType == toggle) then
            self:ToggleHide()
        end
    end)
end
function Window:_bindMouseOverride()
    local uis = variables.userInputService
    -- never under secure mode: a game watching MouseBehavior sees it snap back every time it
    -- locks the mouse, which gives the menu away
    local function active()
        return self.settings.mouseOverride and not variables.secureMode and not self.hidden and not self.minimised
    end
    local function free()
        if not active() then
            return
        end
        -- hands off while the right button is held: thats the camera panning in third person,
        -- and it needs to lock the mouse to do it. we free again the moment it lets go.
        if uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            return
        end
        if uis.MouseBehavior ~= Enum.MouseBehavior.Default then
            uis.MouseBehavior = Enum.MouseBehavior.Default
        end
        if not uis.MouseIconEnabled then
            uis.MouseIconEnabled = true
        end
    end
    -- react to the game re-locking instead of racing it each frame. it sets LockCenter, we set
    -- it back, so we always get the last word. same deal if it hides the mouse icon.
    self:Connect(uis:GetPropertyChangedSignal("MouseBehavior"), free)
    self:Connect(uis:GetPropertyChangedSignal("MouseIconEnabled"), free)
    -- right-release doesnt always flip MouseBehavior back (so the signals above wouldnt fire),
    -- so re-free explicitly once the pan ends
    self:Connect(uis.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            free()
        end
    end)
    -- Show calls this on open to free the cursor immediately (the signals above only fire on change)
    self._freeMouse = free
end
-- Grabbing the topbar drags the whole window too, its own separate handle from the bar
-- underneath - tracks the cursor 1:1 with no lag, unlike the bars own deliberate smoothing, and
-- the bar just glues to wherever main currently is each frame so it never drifts off on its own
function Window:_bindTopbarDrag()
    local uis = variables.userInputService
    local dragging = false
    local relative = Vector2.zero
    -- main.Position lives in a space shifted from AbsolutePosition by the gui inset, even
    -- though the ScreenGui ignores it - add it back or the window jumps on the first move
    local offset = Vector2.zero
    if self.screenGui and self.screenGui.IgnoreGuiInset then
        offset = variables.guiService:GetGuiInset()
    end
    local function getTarget()
        local position = uis:GetMouseLocation() + relative + offset
        local x, y = position.X, position.Y
        if self.settings and self.settings.keepOnScreen then
            local size = self.main.AbsoluteSize
            local screen = self.screenGui.AbsoluteSize
            local margin = 8
            local halfX, halfY = size.X / 2, size.Y / 2
            x = math.clamp(x, halfX + margin, math.max(halfX + margin, screen.X - halfX - margin))
            y = math.clamp(y, halfY + margin, math.max(halfY + margin, screen.Y - halfY - margin))
        end
        return UDim2.fromOffset(x, y)
    end
    -- Global ZIndexBehavior still delivers InputBegan to an Active ancestor even when a child
    -- button covers that exact pixel, so checking the event alone isnt enough - a press over the
    -- tabs or the actions has to be rejected by where it actually landed, not just left to bubble
    local function overInteractiveChild(x, y)
        for _, region in { self.tabList, self.actionContainer } do
            local position, size = region.AbsolutePosition, region.AbsoluteSize
            if x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y then
                return true
            end
        end
        return false
    end
    self:Connect(self.topbar.InputBegan, function(input, processed)
        if processed then
            return
        end
        local inputType = input.UserInputType.Name
        if inputType ~= "MouseButton1" and inputType ~= "Touch" then
            return
        end
        if overInteractiveChild(input.Position.X, input.Position.Y) then
            return
        end
        -- a grab started mid-reveal would fight the tween thats still moving the window
        if not self:_interactive() then
            return
        end
        dragging = true
        if self.screenGui and self.screenGui.IgnoreGuiInset then
            offset = variables.guiService:GetGuiInset()
        end
        relative = self.main.AbsolutePosition + self.main.AbsoluteSize * self.main.AnchorPoint - uis:GetMouseLocation()
    end)
    self:Connect(uis.InputEnded, function(input)
        local inputType = input.UserInputType.Name
        if inputType == "MouseButton1" or inputType == "Touch" then
            dragging = false
        end
    end)
    -- alt-tabbing with the button still down never delivers InputEnded, so without this the
    -- grab stays armed and the window snaps to the cursor the moment youre back
    self:Connect(uis.WindowFocusReleased, function()
        dragging = false
    end)
    self:Connect(variables.runService.RenderStepped, function()
        if not dragging then
            return
        end
        -- hidden or mid-animation means the grab went stale under us, so drop it here rather
        -- than let it wake up later and yank the window to wherever the cursor drifted
        if not self:_interactive() then
            dragging = false
            return
        end
        self.main.Position = getTarget()
        if self.drag and self.drag.drag then
            local mainPosition = self.main.Position
            self.drag.drag.Position = UDim2.new(
                mainPosition.X.Scale,
                mainPosition.X.Offset,
                mainPosition.Y.Scale,
                mainPosition.Y.Offset + (self.main.Size.Y.Offset / 2 + 15)
            )
        end
    end)
end
function Window:_buildSettingsUI()
    self.rfSettings:CreateSection({ name = "General" })
    self.rfSettings:CreateKeybind({
        name = "Toggle Keybind",
        icon = constants.icons.search,
        value = self.settings.toggleKeybind,
        isMenuToggle = true, -- reject keys already owned by an element keybind
        onChanged = function(key)
            self.settings.toggleKeybind = key
            self:SaveSettings()
        end,
    })
    local mouseOverrideToggle = self.rfSettings:CreateToggle({
        name = "Unlock cursor while open",
        description = "Unlocks the cursor while the menu is open so you can configure in FPS games that lock it.",
        -- secure mode keeps it off whatever was saved, so show it off. the saved choice is left
        -- alone and comes back the next time the script runs without secure mode
        value = self.settings.mouseOverride and not variables.secureMode,
        callback = function(state)
            self.settings.mouseOverride = state
            self:SaveSettings()
        end,
    })
    if variables.secureMode then
        mouseOverrideToggle:Lock("Off in secure mode, since a game can see the cursor being unlocked.")
    end
    self.rfSettings:CreateToggle({
        name = "Welcome toast",
        description = "Shows a 'Signed in as' toast the first time you open the menu on a new account.",
        value = self.settings.welcomeToast,
        callback = function(state)
            self.settings.welcomeToast = state
            self:SaveSettings()
        end,
    })
    self.rfSettings:CreateToggle({
        name = "Haptics",
        description = "A subtle tap as you interact, on devices that support haptics.",
        value = self.settings.haptics,
        callback = function(state)
            self.settings.haptics = state
            hapticEngine.setEnabled(state)
            self:SaveSettings()
        end,
    })
    self.rfSettings:CreateToggle({
        name = "Usage analytics",
        description = "Sends anonymous counts of which parts of this window are used, so it can be "
            .. "made better. Never your name, what you type or your messages. sirius.menu/privacy",
        value = self.settings.usageAnalytics,
        callback = function(state)
            self.settings.usageAnalytics = state
            if not state and self._sia then
                self._sia:disable()
                self._sia = nil
            end
            self:SaveSettings()
        end,
    })
    self.rfSettings:CreateSection({ name = "Window" })
    self.rfSettings:CreateToggle({
        name = "Reduced motion",
        description = "Skips window, tab and section animations.",
        value = self.settings.reducedMotion,
        callback = function(state)
            self.settings.reducedMotion = state
            self:_applyMotion()
            self:SaveSettings()
        end,
    })
    -- only the sidebar layout has somewhere to put a profile, so only it offers the switch
    if self.layout.mode == "sidebar" and self.profile then
        self.rfSettings:CreateToggle({
            name = "Show profile",
            description = "Shows your avatar and name at the base of the sidebar. Turn it off to keep "
                .. "them out of a stream or a screenshot.",
            value = self.settings.showProfile,
            callback = function(state)
                sidebar.setProfileEnabled(self, state)
                self:SaveSettings()
            end,
        })
    end
    self.rfSettings:CreateToggle({
        name = "Keep window on screen",
        description = "Stops the window being dragged off the edge of the screen and lost.",
        value = self.settings.keepOnScreen,
        callback = function(state)
            self.settings.keepOnScreen = state
            self:SaveSettings()
        end,
    })
    self.rfSettings:CreateButton({
        name = "Reset Window Position",
        callback = function()
            self:_transition(self.main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, 0, 0.5, 0),
            })
            self:_transition(
                self.drag.drag,
                TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                {
                    Position = UDim2.new(0.5, 0, 0.5, self.size.Y.Offset / 2 + 15),
                }
            )
        end,
    })
    -- Configurations: save the current setup under a name and switch between saved ones.
    -- Only shown once the developer opts into config saving.
    if next(self.configuration) ~= nil then
        self.rfSettings:CreateSection({ name = "Configurations" })
        local selected = self:ListConfigs()[1]
        local configDropdown, nameInput
        local function refreshConfigs()
            local names = self:ListConfigs()
            configDropdown:Refresh(names)
            if selected and not table.find(names, selected) then
                selected = names[1]
            end
            if selected then
                configDropdown:Set(selected, true)
            end
        end
        configDropdown = self.rfSettings:CreateDropdown({
            name = "Saved Configurations",
            icon = constants.icons.config,
            options = self:ListConfigs(),
            value = selected,
            placeholder = "No saved configurations",
            callback = function(value)
                selected = value
            end,
        })
        nameInput = self.rfSettings:CreateInput({
            name = "Configuration Name",
            description = "Name a new configuration, or leave blank to overwrite the selected one.",
            placeholder = "e.g. PvP Loadout",
            clearOnFocus = false,
        })
        local actions = self.rfSettings:CreateGroup()
        actions:CreateButton({
            name = "Save",
            icon = constants.icons.config,
            callback = function()
                local name = nameInput.value
                if name == "" then
                    name = selected
                end
                if not name or name == "" then
                    self:Toast({ title = locale.resolve("Name your configuration first") })
                    return
                end
                name = path.sanitizeFile(name)
                if name == "" then
                    self:Toast({ title = locale.resolve("Invalid configuration name") })
                    return
                end
                local function save()
                    if self.unloaded then
                        return
                    end
                    if self:Save(name) then
                        nameInput:Set("")
                        selected = name
                        refreshConfigs()
                        self:Toast({
                            title = locale.resolve("Saved configuration"),
                            subtitle = name,
                            icon = constants.icons.config,
                        })
                    else
                        self:Toast({ title = locale.resolve("Couldn't save configuration"), subtitle = name })
                    end
                end
                if persistence.exists(self, name) == false then
                    save()
                    return
                end
                self:Popup({
                    title = "Overwrite configuration",
                    subtitle = name,
                    content = "Saving replaces the values in this configuration.",
                    options = {
                        { text = "Cancel" },
                        { text = "Overwrite", style = "danger", callback = save },
                    },
                })
            end,
        })
        actions:CreateButton({
            name = "Load",
            callback = function()
                if not selected or selected == "" then
                    self:Toast({ title = locale.resolve("Pick a configuration to load") })
                    return
                end
                local loaded, failure = self:_applyNamedConfig(selected)
                if loaded then
                    self:Toast({ title = locale.resolve("Loaded configuration"), subtitle = selected })
                elseif failure == "save" then
                    self:Toast({
                        title = locale.resolve("Couldn't save the default configuration"),
                        subtitle = selected,
                    })
                else
                    self:Toast({ title = locale.resolve("Couldn't load configuration"), subtitle = selected })
                end
            end,
        })
        actions:CreateButton({
            name = "Delete",
            callback = function()
                local deleting = selected
                if not deleting or deleting == "" then
                    self:Toast({ title = locale.resolve("Pick a configuration to delete") })
                    return
                end
                if self:DeleteConfig(deleting) then
                    refreshConfigs()
                    self:Toast({ title = locale.resolve("Deleted configuration"), subtitle = deleting })
                else
                    self:Toast({ title = locale.resolve("Couldn't delete configuration"), subtitle = deleting })
                end
            end,
        })
    end
    self.rfSettings:CreateButton({
        name = "Reset to defaults",
        callback = function()
            self:Popup({
                title = "Reset to defaults",
                content = if self.configuration.autoSave
                    then "This resets the script’s controls and saves the new values in your default configuration."
                    else "This resets the script’s controls to their original values.",
                options = {
                    { text = "Cancel" },
                    {
                        text = "Reset controls",
                        style = "danger",
                        callback = function()
                            local ok, failure = self:ResetDefaults()
                            if not ok and not self.unloaded then
                                self:Toast({
                                    title = locale.resolve(
                                        if failure == "save"
                                            then "Couldn't save the default configuration"
                                            else "Some controls couldn't be reset"
                                    ),
                                })
                            end
                        end,
                    },
                },
            })
        end,
    })
end
-- The line under the player's name in the sidebar's profile block ("Premium", a rank, a tier).
-- Pass nil or "" to drop it and leave the name on its own. No-op in the top-tab layout, which
-- has no profile block to put it in.
function Window:SetProfile(text)
    self.profileText = text
    sidebar.setSubtitle(self, text)
end
-- Live subtitle update in the topbar (creates the label lazily if none existed).
function Window:SetSubtitle(text)
    local str = if text ~= nil then tostring(text) else ""
    self.subheading = str
    if not self.subtitle and self.titleContainer then
        self.subtitle = self:Create("TextLabel", {
            Text = str,
            Size = UDim2.fromOffset(50, 12),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = false,
            TextTransparency = if self.hidden then 1 else 0.7,
            Parent = self.titleContainer,
        }, { TextColor3 = "TitlingColor", FontFace = "Font" })
    elseif self.subtitle then
        self.subtitle.Text = str
        self.subtitle.Visible = str ~= ""
    end
end
-- Adjust translucent window background opacity live (0 = solid, 0.45 = glassy).
function Window:SetOpacity(transparency)
    local t = math.clamp(tonumber(transparency) or 0, 0, 0.5)
    self._bgTransparency = t
    if not self.hidden and not self.unloaded and self.main then
        self.main.BackgroundTransparency = t
    end
end
-- Programmatically resize the window (clamped to viewport & minimum floor).
function Window:SetSize(width, height)
    if self.unloaded then
        return
    end
    self._customSize = Vector2.new(tonumber(width) or self.size.X.Offset, tonumber(height) or self.size.Y.Offset)
    self:_applyWindowSize()
end
function Window:ResetSize()
    if self.unloaded then
        return
    end
    self._customSize = nil
    self:_applyWindowSize()
end
-- Subtle bottom-right drag-resize grip (double-click resets to default size).
function Window:_buildResizeGrip()
    local grip = self:Create("TextButton", {
        Name = "ResizeGrip",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = constants.zIndex.drag,
        Parent = self.main,
    })
    self.resizeGrip = grip
    -- Minimal 3-dot diagonal corner visual
    local bars = {
        { x = -5, y = -5, w = 2, h = 2 },
        { x = -9, y = -5, w = 2, h = 2 },
        { x = -5, y = -9, w = 2, h = 2 },
        { x = -13, y = -5, w = 2, h = 2 },
        { x = -9, y = -9, w = 2, h = 2 },
        { x = -5, y = -13, w = 2, h = 2 },
    }
    local dots = {}
    for _, b in ipairs(bars) do
        local d = self:Create("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, b.x, 1, b.y),
            Size = UDim2.fromOffset(b.w, b.h),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(200, 220, 255),
            BackgroundTransparency = 0.72,
            ZIndex = constants.zIndex.drag + 1,
            Parent = grip,
        })
        self:Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = d })
        table.insert(dots, d)
    end
    local uis = variables.userInputService
    local resizing = false
    local startMouse = Vector2.zero
    local startSize = Vector2.zero
    local lastClick = 0
    local function setDots(t)
        for _, d in ipairs(dots) do
            d.BackgroundTransparency = t
        end
    end
    self:Connect(grip.MouseEnter, function()
        if not self.hidden and not self.minimised then
            setDots(0.25)
        end
    end)
    self:Connect(grip.MouseLeave, function()
        if not resizing then
            setDots(0.72)
        end
    end)
    self:Connect(grip.InputBegan, function(input)
        if self.hidden or self.minimised or self.animating then
            return
        end
        local ut = input.UserInputType
        if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then
            return
        end
        local now = os.clock()
        if now - lastClick < 0.32 then
            lastClick = 0
            self:ResetSize()
            return
        end
        lastClick = now
        resizing = true
        startMouse = uis:GetMouseLocation()
        startSize = Vector2.new(self.main.AbsoluteSize.X, self.main.AbsoluteSize.Y)
        setDots(0.1)
    end)
    self:Connect(uis.InputEnded, function(input)
        local ut = input.UserInputType
        if (ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch) and resizing then
            resizing = false
            setDots(0.72)
        end
    end)
    self:Connect(uis.WindowFocusReleased, function()
        if resizing then
            resizing = false
            setDots(0.72)
        end
    end)
    self:Connect(variables.runService.RenderStepped, function()
        if not resizing then
            return
        end
        if self.hidden or self.minimised or self.unloaded then
            resizing = false
            setDots(0.72)
            return
        end
        local cur = uis:GetMouseLocation()
        local delta = cur - startMouse
        local newW = startSize.X + delta.X * 2
        local newH = startSize.Y + delta.Y * 2
        local fitted = fitWindowSize(self.layout.mode, Vector2.new(newW, newH))
        if fitted ~= self.size then
            self._customSize = Vector2.new(fitted.X.Offset, fitted.Y.Offset)
            self.size = fitted
            self.main.Size = fitted
            self:_applyRailWidth()
            self:_clampToScreen()
            self:_syncDragBar()
        end
    end)
end
function Window:SaveSettings()
    return persistence.saveSettings(self)
end
function Window:_applyMotion()
    if self.elementsLayout then
        self.elementsLayout.Animated = not self.settings.reducedMotion
    end
    self:_syncLiveAnimation()
end
function Window:LoadSettings()
    local loaded = persistence.loadSettings(self)
    self:_applyMotion()
    return loaded
end
-- Round a shape's corners to the theme's radius. `corners` names the ones that take it and
-- squares the rest; omit it and the whole shape is rounded, which is the single themed radius
-- the top layout has always used.
function Window:_roundCorners(parent, corners)
    if not corners or not perCornerSupported then
        return self:Create("UICorner", {
            Parent = parent,
        }, { CornerRadius = "CornerRoundness" })
    end
    local properties = { Parent = parent }
    local themed = {}
    for _, name in cornerNames do
        properties[name] = UDim.new(0, 0)
    end
    for _, name in corners do
        properties[name] = nil -- the theme sets this one, so dont square it first
        themed[name] = "CornerRoundness"
    end
    return self:Create("UICorner", properties, themed)
end
-- Lock or unlock one element. It dims, it stops taking input, and its callback wont fire (see
-- _runGuarded). `reason` replaces the element's description while it's locked, so the UI can
-- say why without covering the element up to do it.
function Window:_setElementLocked(element, locked, reason)
    locked = locked == true
    -- locked starts out nil, so compare against a real boolean: `nil == false` is false, and
    -- Unlock on an element that was never locked would otherwise build a scrim just to fade it
    -- straight back out. A fresh reason on an already-locked element is still worth applying.
    local wasLocked = element.locked == true
    if wasLocked == locked and not (locked and reason) then
        return
    end
    element.locked = locked
    if locked and element.recording then
        element:_stopRecording()
    end
    if not element.lockScrim then
        self:_buildLockScrim(element)
    end
    local info = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    if locked then
        element.lockScrim.Visible = true
    end
    variables.tweenService
        :Create(element.lockScrim, info, {
            BackgroundTransparency = if locked then lockScrimTransparency else 1,
        })
        :Play()
    if not locked then
        task.delay(info.Time, function()
            if not element.locked and element.lockScrim then
                element.lockScrim.Visible = false -- out of hit-testing once it has faded
            end
        end)
    end
    -- say why in the description, and put the element's own back when it unlocks
    local descriptor = element.descriptor
    if not descriptor then
        return
    end
    local source = if locked then reason or "This element is locked." else descriptor.description
    self:_bindLocale(descriptor.titleLabel, "Text", source)
    variables.tweenService
        :Create(descriptor.titleLabel, info, {
            TextTransparency = if locked then lockedDescriptionTransparency else 0.7,
        })
        :Play()
end
-- The scrim: a sheet of the window's own colour over the element, dimming it. It carries
-- nothing itself - it's the dimming and the description that say what's happened. It is an
-- Active button, so it swallows anything aimed at the element underneath rather than leaving
-- each element to check a flag on every input path.
function Window:_buildLockScrim(element)
    element.lockScrim = self:Create("TextButton", {
        Name = "ElementLock",
        Active = true,
        AutoButtonColor = false,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Text = "",
        TextTransparency = 1,
        ZIndex = constants.zIndex.elementLock,
        Visible = false,
        -- no literal BackgroundColor3 here: Create applies the theme first and plain properties
        -- second, so setting it both ways would paint straight over the themed colour
        BackgroundTransparency = 1, -- In = lockScrimTransparency
        Parent = element.main,
    }, { BackgroundColor3 = { "WindowColor", firstColor } })
    self:Create("UICorner", {
        Parent = element.lockScrim,
    }, { CornerRadius = "ElementCornerRadius" })
end
-- Show or hide everything below the topbar in one go: the content area and the tab selector,
-- whichever shape it is. Kept together so a collapse can never leave a rail floating over a pill.
function Window:_setContentVisible(visible)
    self.elements.Visible = visible
    self.tabList.Visible = visible
    if visible then
        self:_jumpTo(if self.selectedTab then self.selectedTab.tabPage else self.searchPage)
    end
    if self.sidebar then
        self.sidebar.Visible = visible
    end
end
-- The window's own surfaces: shadow, rim, the fade over the content, and (sidebar) the content
-- card and the profile chip. These come and go together every time the window opens or collapses.
function Window:_fadeSurfaces(shown, fadeInfo)
    local targets = {
        [self.windowShadow] = { Transparency = if shown then 0.6 else 1 },
        [self.windowStroke] = { Transparency = if shown then 0.95 else 1 },
        [self.bottomFade] = { BackgroundTransparency = if shown then 0 else 1 },
    }
    if self.elementsStroke then
        targets[self.elements] = {
            BackgroundTransparency = if shown then self.layout.cardTransparency else 1,
        }
        targets[self.elementsStroke] = { Transparency = if shown then 0 else 1 }
    end
    for instance, properties in targets do
        if fadeInfo then
            variables.tweenService:Create(instance, fadeInfo, properties):Play()
        else
            for property, value in properties do
                instance[property] = value
            end
        end
    end
    sidebar.setProfileShown(self, shown, fadeInfo)
end
-- Fade the open tab's elements out - the only ones actually on screen, since the page
-- navigation keeps the other tabs' elements invisible. Shared by Hide and minimise.
function Window:_fadeSelectedElementsOut()
    if self.selectedTab then
        local page = self.selectedTab.tabPage
        local top = page.AbsolutePosition.Y
        local bottom = top + page.AbsoluteWindowSize.Y
        for _, element in ipairs(self.selectedTab.elements) do
            local row = element.main
            local animate = not self.settings.reducedMotion
                and row.Visible
                and row.AbsolutePosition.Y < bottom
                and row.AbsolutePosition.Y + row.AbsoluteSize.Y > top
            element:_setShown(false, animate)
        end
    end
end
-- Reveal the open tab's elements with a quick top-to-bottom stagger, but only for the ones
-- actually within the scroll viewport - whatever's scrolled off (above or below) just snaps in,
-- since nobody's looking at it. So reopening a page scrolled halfway down animates from where
-- you left off, not from the very top. Everything is measured live off the scrolling frame's
-- real viewport + each element's real position, so it's correct at any window size, any scroll.
-- Other tabs snap ready off-screen too. `budget` caps how long the stagger runs before the
-- remaining on-screen elements come in together, so a tall viewport doesn't crawl.
function Window:_revealElements(perElementDelay, budget)
    for _, tab in pairs(self.tabs) do
        if tab ~= self.selectedTab then
            for _, element in ipairs(tab.elements) do
                element:_setShown(true, false)
            end
        end
    end
    local tab = self.selectedTab
    if not tab then
        return
    end
    if self.settings.reducedMotion then
        for _, element in ipairs(tab.elements) do
            element:_setShown(true, false)
        end
        return
    end
    local page = tab.tabPage
    local viewTop = page.AbsolutePosition.Y
    local viewBottom = viewTop + page.AbsoluteWindowSize.Y
    local maxStaggered = math.floor(budget / perElementDelay)
    local staggered = 0
    for _, element in ipairs(tab.elements) do
        local top = element.main.AbsolutePosition.Y
        local onScreen = element.main.Visible and (top + element.main.AbsoluteSize.Y) > viewTop and top < viewBottom
        if onScreen then
            element:_setShown(true, true)
            staggered += 1
            if staggered <= maxStaggered then
                task.wait(perElementDelay)
            end
        else
            element:_setShown(true, false) -- off-screen: no point animating what isn't visible
        end
    end
end
function Window:Show()
    -- idempotent: replaying the restore on a visible window teleports it to a stale position
    if self.animating or not self.hidden then
        return
    end
    self.animating = true
    self._revealing = true
    if self._sia then
        self._sia:window(if self._siaShown then "restore" else "open")
    end
    self._siaShown = true
    -- autoLoad reflects the saved config once, on first open. Re-loading on every show would
    -- wipe any changes the user made and closed without saving. a load that throws must not
    -- strand animating=true, or the window could never open again.
    if self.configuration.autoLoad and not self._autoLoaded then
        self._autoLoaded = true
        local ok, err = pcall(self.Load, self)
        if not ok then
            log.warn("Rayfield: Failed to load configuration - " .. tostring(err))
        end
    end
    self.hidden = false
    self.minimised = false
    -- a ChangeTheme landed while we were collapsed; apply it before anything fades back in
    if self._themeRefreshPending then
        self._themeRefreshPending = false
        self:_refreshElementThemes()
    end
    self.collapsedInteract.Visible = false -- first thing on click: stop it eating any more input
    if self._freeMouse then
        self._freeMouse()
    end
    if self.hasShownOnce then
        self:_quickRestore()
    else
        self.hasShownOnce = true
        self:_firstShow()
    end
end
function Window:_quickRestore()
    -- the screen can have changed while we were hidden, so where it sat may no longer fit
    local target = self:_clampedPosition(self._restorePosition or UDim2.new(0.5, 0, 0.5, 0))
    self._restorePosition = target
    local growInfo = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)
    local cornerInfo = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)
    local fadeInfo = if self.settings.reducedMotion
        then nil
        else TweenInfo.new(0.28, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    -- Phase 1: nothing but the pill morphing back into the window frame. The collapsed face
    -- fades off, main grows + un-rounds. No chrome, no content - so you never see the topbar,
    -- tabs or bottom fade floating over a frame that isn't a window yet.
    chrome.setCollapsedShown(
        self,
        false,
        if self.settings.reducedMotion
            then nil
            else TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    )
    self:_transition(self.main, growInfo, { Size = self.size, Position = target }, function()
        if self.hidden or self.unloaded then
            return
        end
        -- The restored frame has cleared the pill's slot. Its own completion is the single
        -- clock for moving the toast stack back, regardless of how this motion is implemented.
        self._collapsedShown = false
        setTopToastPosition(self, true)
    end)
    self:_transition(self.windowCorner, cornerInfo, { CornerRadius = self.theme.CornerRoundness })
    -- Phase 2: once the frame actually reads as a window, fade its chrome in and stagger the
    -- open tab's elements. Other tabs snap ready off-screen - nobody's looking, so no animation.
    self:_afterMotion(0.22, function()
        self.topbar.Visible = true
        self:_setContentVisible(true)
        self:_fadeSurfaces(true, fadeInfo)
        if self.topbarIcon then
            self:_transition(self.topbarIcon, fadeInfo, { ImageTransparency = 0 })
        end
        if self.title then
            self:_transition(self.title, fadeInfo, { TextTransparency = 0 })
        end
        if self.subtitle then
            self:_transition(self.subtitle, fadeInfo, { TextTransparency = 0.7 })
        end
        for _, action in ipairs(self.actionContainer:GetChildren()) do
            if action:IsA("Frame") then
                self:_transition(action.ImageLabel, fadeInfo, { ImageTransparency = 0.6 })
            end
        end
        -- if we were hidden with the settings page open, bring its cog back lit (its open
        -- state) rather than the default resting brightness the loop above just set
        if self.settingsAction and self.selectedTab == self.rfSettings then
            self:_transition(self.settingsAction.iconLabel, fadeInfo, { ImageTransparency = 0.2 })
        end
        for _, tag in self.tags do
            tag:_setShown(true, fadeInfo)
        end
        for _, tab in pairs(self.tabs) do
            if not tab.neglectSelector and tab.topbarItem then
                tab.topbarItem.Visible = true
                tab:_applyVisual(if self.selectedTab == tab then "selected" else "unselected", fadeInfo)
            end
        end
        self:_setTabSectionsVisible(true)
        self:_setTabSectionsShown(true, fadeInfo)
        self:_revealElements(0.035, 0.4)
    end)
    -- Drag handle grows in with the chrome, same width sweep it uses on first reveal. Position
    -- is recalculated against the full restored size - if the window was minimised (a shorter
    -- bar-hang offset) before hiding, it would otherwise reappear at the old, wrong height.
    self:_afterMotion(0.22, function()
        self.drag.drag.Position =
            UDim2.new(target.X.Scale, target.X.Offset, target.Y.Scale, target.Y.Offset + self.size.Y.Offset / 2 + 15)
        self.drag.dragCosmetic.Size = UDim2.fromOffset(0, 4)
        self.drag.dragCosmetic.BackgroundTransparency = 1
        self.drag.drag.Visible = true
        self:_transition(
            self.drag.dragCosmetic,
            growInfo,
            { Size = UDim2.fromOffset(100, 4), BackgroundTransparency = 0.7 }
        )
    end)
    self:_afterMotion(0.6, function()
        self.animating = false
        self._revealing = false
    end)
end
function Window:_firstShow()
    if self.settings.reducedMotion then
        self.main.Visible = true
        self.main.BackgroundTransparency = self._bgTransparency or 0
        self:_quickRestore()
    else
        self:_introAnimation()
    end
    -- Welcome the user once if this is a new/changed account on this device (unless they've
    -- turned it off in settings). Just a toast now - the profile chip is a toast like any other.
    local localPlayer = variables.localPlayer
    if localPlayer and self.settings.welcomeToast and chrome.isNewUser() then
        self:Toast({
            title = localPlayer.DisplayName,
            subtitle = locale.resolve("Signed in as"),
            subtitleAbove = true, -- reads "Signed in as" / name, label over value
            avatar = localPlayer.UserId,
            minWidth = 220, -- match the old license card's width for that roomy right-hand space
        })
    end
end
function Window:_introAnimation()
    -- Intro animation
    self:_setContentVisible(true)
    self.drag.drag.Visible = false
    self.main.Visible = true
    variables.tweenService
        :Create(
            self.main,
            TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
            { BackgroundTransparency = self._bgTransparency or 0, Size = self.size }
        )
        :Play()
    task.wait(0.85) -- let the frame actually read as a window before anything shows on top of it
    self:_fadeSurfaces(true, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
    task.wait(0.3)
    if self.icon then
        variables.tweenService
            :Create(
                self.topbarIcon,
                TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { ImageTransparency = 0 }
            )
            :Play()
    end
    if self.title then
        variables.tweenService
            :Create(
                self.title,
                TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { TextTransparency = 0 }
            )
            :Play()
    end
    task.wait(0.1)
    if self.subtitle then
        variables.tweenService
            :Create(
                self.subtitle,
                TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                { TextTransparency = 0.7 }
            )
            :Play()
    end
    for _, action in ipairs(self.actionContainer:GetChildren()) do
        if action:IsA("Frame") then
            task.wait(0.02)
            variables.tweenService
                :Create(
                    action.ImageLabel,
                    TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
                    { ImageTransparency = 0.6 }
                )
                :Play()
        end
    end
    for _, tag in self.tags do
        tag:_setShown(true, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
    end
    task.wait(0.2)
    -- Stagger the selector in, but on a budget: past a handful of tabs the rest arrive
    -- together rather than making a long list crawl in one at a time.
    task.spawn(function()
        local info = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        -- headings arrive together, ahead of the stagger: a row shouldn't land under a
        -- heading that hasn't turned up yet
        self:_setTabSectionsVisible(true)
        self:_setTabSectionsShown(true, info)
        local staggered = 0
        for _, tab in pairs(self.tabs) do
            if not tab.neglectSelector then
                tab.topbarItem.Visible = true
                tab:_applyVisual(if self.selectedTab == tab then "selected" else "unselected", info)
                tab:_spinGradients()
                staggered += 1
                if staggered <= maxStaggeredTabs then
                    task.wait(tabStagger)
                end
            end
        end
    end)
    self:_revealElements(0.03, 2)
    task.wait(1)
    -- the fit can change between construction and now (a late camera banks a new size), so
    -- re-derive the bar's spot rather than trusting the construction-time position
    self:_syncDragBar()
    self.drag.drag.Visible = true
    variables.tweenService
        :Create(
            self.drag.dragCosmetic,
            TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { BackgroundTransparency = 0.7 }
        )
        :Play()
    variables.tweenService
        :Create(
            self.drag.dragCosmetic,
            TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(100, 4) }
        )
        :Play()
    self.animating = false
    self._revealing = false
end
function Window:GetPath()
    return persistence.getPath(self)
end
-- name saves to a specific config; omit it to save the default file.
function Window:Save(name)
    if name ~= nil and (type(name) ~= "string" or name == "") then
        return false
    end
    return persistence.save(self, name)
end
-- name loads a specific config; omit it to load the default file.
function Window:Load(name)
    if name ~= nil and (type(name) ~= "string" or name == "") then
        return false
    end
    return persistence.load(self, name)
end
-- Load a named config and make it the live state autoLoad restores next session. Loading only
-- applies to the running UI; writing it back to the default file is what carries it across
-- sessions, so the config manager can pick a config once and have it stick.
function Window:_applyNamedConfig(name)
    if not self:Load(name) then
        return false
    end
    -- promotion means the default file becomes this config, unbuilt elements included; repoint
    -- the carry-forward so Save doesnt drop flags for elements that havent registered yet
    local _, defaultPath = persistence.getPath(self)
    local namedPath = self._loadedConfigPath
    self._loadedConfigPath = defaultPath
    if not self:Save() then
        self._loadedConfigPath = namedPath
        return false, "save"
    end
    return true
end
-- Capture the current controls first. A change callback can remove a sibling or
-- create new elements. Never reset the library's own preferences or presets.
local function collectDefaults(host, controls)
    for _, control in host.elements do
        if control.__type == "Group" then
            collectDefaults(control, controls)
        elseif control._valueEvents or control.collapsible then
            table.insert(controls, control)
        end
    end
end
local function restoreDefault(control)
    if control.collapsible then
        control:SetCollapsed(control._defaultCollapsed)
    elseif not valueEvents.isDefault(control) then
        control:Reset()
    end
end
function Window:ResetDefaults()
    if self.unloaded or self._loading then
        return false, "busy"
    end
    local controls = {}
    for _, tab in self.tabs do
        if tab ~= self.rfSettings then
            collectDefaults(tab, controls)
        end
    end
    local complete = true
    self._loading = true
    for _, control in controls do
        if not control._destroyed then
            local ok = pcall(restoreDefault, control)
            if not ok then
                complete = false
            end
        end
    end
    self._loading = false
    -- A later callback can change a control that was already reset.
    for _, control in controls do
        if not control._destroyed then
            local restored = if control.collapsible
                then control.collapsed == control._defaultCollapsed
                else valueEvents.isDefault(control)
            if not restored then
                complete = false
                break
            end
        end
    end
    if not complete or self.unloaded then
        return false, "control"
    end
    if self.configuration.autoSave and not self:Save() then
        return false, "save"
    end
    return true, nil
end
function Window:ListConfigs()
    return persistence.list(self)
end
function Window:DeleteConfig(name)
    return persistence.delete(self, name)
end
-- Read a flag's current value, or nil if nothing is registered under it.
function Window:Get(flag)
    local control = self.controls[flag]
    return control and control.value
end
-- Set a flag's value, routing through the control so the UI updates and the callback fires.
-- Returns false if no control is registered under the flag.
function Window:Set(flag, value)
    local control = self.controls[flag]
    if not control then
        return false
    end
    control:Set(value)
    return true
end
-- Move the page view only. Tab:Select owns the selection state and the pill.
function Window:_jumpTo(page)
    if not page then
        return
    end
    local function showPageDirectly()
        for _, child in self.elements:GetChildren() do
            if child:IsA("ScrollingFrame") then
                child.Position = UDim2.fromScale(0.5, 0.5)
                child.Visible = child == page
            end
        end
    end
    local layout = self.elementsLayout
    if not layout then
        showPageDirectly()
        return
    end
    local request = (self._pageRequest or 0) + 1
    self._pageRequest = request
    local function isPending()
        return not self.unloaded
            and self._pageRequest == request
            and page.Parent == self.elements
            and self.elements.Visible
            and not self.hidden
    end
    local function pageIsInView()
        if layout.CurrentPage ~= page then
            return false
        end
        local containerCenter = self.elements.AbsolutePosition + self.elements.AbsoluteSize / 2
        local pageCenter = page.AbsolutePosition + page.AbsoluteSize / 2
        return (pageCenter - containerCenter).Magnitude <= 2
    end
    pcall(layout.JumpTo, layout, page)
    if not isPending() then
        return
    end
    task.delay(layout.TweenTime + 0.1, function()
        if not isPending() or pageIsInView() then
            return
        end
        local animated = layout.Animated
        layout.Animated = false
        pcall(layout.JumpTo, layout, page)
        layout.Animated = animated
        -- Let Roblox apply the unanimated layout before falling back for this window.
        task.delay(0.1, function()
            if not isPending() or pageIsInView() then
                return
            end
            self:DestroySubtree(layout)
            self.elementsLayout = nil
            showPageDirectly()
        end)
    end)
end
-- Go to a tab, by name or by the tab itself. Routes through Tab:Select so the selection,
-- the pill and the page all agree; jumping the page alone would leave the wrong tab lit and
-- the reveal animations pointed at the wrong elements.
function Window:Navigate(tab)
    if tab == nil then
        return
    end
    local target
    for _, candidate in self.tabs do
        -- by name, by the tab itself, or by the page instance a caller held onto
        if candidate == tab or candidate.name == tab or candidate.tabPage == tab then
            target = candidate
            break
        end
    end
    if not target then
        return
    end
    target:Select()
end
function Window:Create(className, properties, themeProperties)
    assert(typeof(className) == "string", "Invalid argument #1 (string expected)")
    local instance = Instance.new(className)
    -- Themed properties apply first so animation start-states in `properties` (e.g. a hidden
    -- BackgroundTransparency = 1) still win at build; the theme value is the reveal target.
    if themeProperties and self.theme then
        for property, value in themeProperties do
            instance[property] = (
                if typeof(value) == "table" then value[2](self.theme[value[1]]) else self.theme[value]
            )
        end
        self.themeProperties[instance] = themeProperties
    end
    if properties then
        for property, value in properties do
            if locale.isToken(value) then
                self:_bindLocale(instance, property, locale.sourceOf(value))
            else
                image.assign(instance, property, value)
            end
        end
    end
    table.insert(self.instances, instance)
    return instance
end
-- Bind instance[property] to a source string: set it to the active locale's form now and remember
-- it so SetLocale can re-resolve in place without rebuilding anything. Mirrors how themeProperties
-- lets ChangeTheme re-apply themed values later.
function Window:_bindLocale(instance, property, source)
    instance[property] = locale.resolve(source)
    local entries = self.localeProperties[instance]
    if not entries then
        entries = {}
        self.localeProperties[instance] = entries
    end
    entries[property] = source
end
-- Swap every localized label to `localeId` in place. Element values, slider readouts and other
-- data aren't copy, so they're untouched. AutomaticSize reflows widths for us; the few manually
-- measured labels (toasts) are transient enough not to need a re-measure.
function Window:SetLocale(localeId)
    locale.setActive(localeId)
    for instance, entries in self.localeProperties do
        for property, source in entries do
            instance[property] = locale.resolve(source)
        end
    end
    search.refresh(self)
end
-- Swap the dev translation hook (source, localeId) -> string?. Follow with SetLocale (or pass the
-- same locale back) to re-resolve everything already on screen through the new hook.
function Window:SetTranslator(translator)
    locale.translator = translator
end
-- Merge more translation tables in at runtime ({ [localeId] = { [source] = translated } }) and
-- re-apply the active locale, so a language pack added after the UI is built lands immediately.
function Window:RegisterTranslations(tables)
    locale.register(tables)
    self:SetLocale(locale.current)
end
-- Soft glow behind a GuiObject via a native UIShadow (no image). ZIndex -1 keeps it behind.
-- `color` is a Color3 for a fixed glow, or a theme key (string) for a shadow that tracks the
-- theme and re-tints on ChangeTheme - a ColorSequence key resolves to its first keypoint.
function Window:CreateGlow(parent, color, blur, transparency)
    local properties = {
        BlurRadius = UDim.new(0, blur),
        Transparency = transparency,
        ZIndex = -1,
        Parent = parent,
    }
    if typeof(color) == "string" then
        return self:Create("UIShadow", properties, {
            Color = {
                color,
                function(value)
                    return if typeof(value) == "ColorSequence" then value.Keypoints[1].Value else value
                end,
            },
        })
    end
    properties.Color = color
    return self:Create("UIShadow", properties)
end
-- Flash an element's inset box + glow to signal a set landed: green for a good set, red for a
-- rejected one, then settle back to the box's idle look. green/red are our universal accents.
-- The element supplies `box`, an optional `glow`, and its idle transparencies (_boxIdle/_glowIdle).
function Window:_flashResult(element, ok)
    local box = element.box
    if not box then
        return
    end
    local glow = element.glow
    local stroke = element.boxStroke
    local fill = ok and constants.accent.on or self.theme.ErrorColor
    local edge = ok and constants.accent.onStroke or self.theme.ErrorStrokeColor
    local inInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local outInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    -- a quick coloured pulse: box fill tints (transparency untouched), edge + glow brighten
    variables.tweenService:Create(box, inInfo, { BackgroundColor3 = fill }):Play()
    if stroke then
        variables.tweenService:Create(stroke, inInfo, { Color = edge, Transparency = 0.4 }):Play()
    end
    if glow then
        variables.tweenService:Create(glow, inInfo, { Color = edge, Transparency = 0.6 }):Play()
    end
    -- token so a quick re-set restarts the flash instead of an old revert cutting it short
    element._flashToken = (element._flashToken or 0) + 1
    local token = element._flashToken
    task.delay(0.22, function()
        if element._flashToken ~= token then
            return
        end
        variables.tweenService:Create(box, outInfo, { BackgroundColor3 = self.theme.FieldBackground }):Play()
        if stroke then
            variables.tweenService
                :Create(stroke, outInfo, { Color = self.theme.SurfaceStroke, Transparency = 0.85 })
                :Play()
        end
        if glow then
            variables.tweenService
                :Create(glow, outInfo, { Color = self.theme.FieldGlow, Transparency = element._glowIdle or 1 })
                :Play()
        end
    end)
end
-- Additive white hover-brighten overlay filling an element (fill colour comes from the gradient).
-- Tween its BackgroundTransparency 1 -> ~0.97 on hover.
function Window:CreateHoverOverlay(parent)
    local overlay = self:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = parent,
    })
    self:Create("UICorner", {
        Parent = overlay,
    }, { CornerRadius = "ElementCornerRadius" })
    return overlay
end
-- hover: brighten stroke + title (+ overlay). shared by button/toggle
function Window:_wireElementHover(element)
    local info = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local theme = self.theme
    self:ConnectFor(element, element.main.MouseEnter, function()
        if not self:_interactive() then
            return -- window still revealing/hiding: dont light up mid-animation
        end
        variables.tweenService
            :Create(
                element.stroke,
                info,
                { Transparency = theme.ElementStrokeHoverTransparency, Color = theme.ElementStrokeHover }
            )
            :Play()
        variables.tweenService:Create(element.title, info, { TextColor3 = theme.ElementTextHoverColor }):Play()
        if element.hoverOverlay then
            variables.tweenService:Create(element.hoverOverlay, info, { BackgroundTransparency = 0.97 }):Play()
        end
    end)
    self:ConnectFor(element, element.main.MouseLeave, function()
        variables.tweenService
            :Create(
                element.stroke,
                info,
                { Transparency = theme.ElementStrokeTransparency, Color = theme.ElementStroke }
            )
            :Play()
        variables.tweenService:Create(element.title, info, { TextColor3 = theme.ContentColor }):Play()
        if element.hoverOverlay then
            variables.tweenService:Create(element.hoverOverlay, info, { BackgroundTransparency = 1 }):Play()
        end
    end)
end
-- run a callback with the red error-flash on failure, debounced via element._errored so a
-- slider firing every frame flashes once. shared by every interactive element. elements whose
-- `main` is a transparent wrapper (the dropdown) set `flashTarget` to the frame to tint.
function Window:_runGuarded(element, fn, ...)
    -- a locked element fires nothing. This is the one place every element's callback goes
    -- through, so locking here is what makes the lock real rather than cosmetic.
    local host = element.tab
    while host and host.tab do
        host = host.tab
    end
    if element.locked or (host and host.locked) then
        self:_siaUsed(element, "dead")
        return
    end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(function()
            return fn(table.unpack(args, 1, args.n))
        end)
        if not ok and self._sia then
            self._sia:error(element._sia)
        end
        if ok or element._errored then
            return
        end
        element._errored = true
        local flashFrame = element.flashTarget or element.main
        local previousColor = flashFrame.BackgroundColor3
        local quickOut = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        variables.tweenService:Create(flashFrame, quickOut, { BackgroundColor3 = self.theme.ErrorColor }):Play()
        if element.stroke then
            variables.tweenService:Create(element.stroke, quickOut, { Color = self.theme.ErrorStrokeColor }):Play()
        end
        -- minimal elements build without a label, and the flash must survive that
        if element.title then
            element.title.Text = locale.resolve("Error, log recorded in console.")
        end
        log.warn(
            `Rayfield encountered an error, with the callback for a {element.__type} component named '{element.name}':`
        )
        log.print(err)
        task.wait(1)
        if element.title then
            element.title.Text = locale.resolve(element.name)
        end
        variables.tweenService
            :Create(flashFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                BackgroundColor3 = if element.__type == "Custom" then previousColor else Color3.fromRGB(255, 255, 255),
            })
            :Play()
        if element.stroke then
            variables.tweenService
                :Create(
                    element.stroke,
                    TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    { Color = self.theme.ElementStroke }
                )
                :Play()
        end
        element._errored = false
    end)
end
-- Standard element body: white base + gradient fill + rounded corner + flat stroke (hidden until shown).
-- Returns the stroke; call after creating `main` with a white BackgroundColor3.
function Window:StyleElementBody(main)
    self:Create("UIGradient", {
        Rotation = 270,
        Parent = main,
    }, { Color = "ElementGradient" })
    self:Create("UICorner", {
        Parent = main,
    }, { CornerRadius = "ElementCornerRadius" })
    return self:Create("UIStroke", {
        Transparency = 1,
        Parent = main,
    }, { Color = "ElementStroke", Transparency = "ElementStrokeTransparency" })
end
-- Shared scaffold for the compact button/toggle row: the white body + stroke, the fill flex
-- so it shares the row width, and the click surface. Callers add their own padding + content
-- into the returned interact, keeping the two elements identical where they should be.
function Window:_buildCompactRow(host, name, interactZIndex)
    local main = self:Create("Frame", {
        Name = name,
        Size = UDim2.fromOffset(0, compactRowHeight),
        AutomaticSize = Enum.AutomaticSize.X,
        ClipsDescendants = true, -- overflow guard
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        BackgroundTransparency = 1, -- In = ElementTransparency
        Parent = host.tabPage,
    }, { BackgroundTransparency = "ElementTransparency" })
    local stroke = self:StyleElementBody(main)
    -- share the row width (grow + shrink)
    self:Create("UIFlexItem", {
        FlexMode = Enum.UIFlexMode.Fill,
        Parent = main,
    })
    -- main flows + fills the interact
    self:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalFlex = Enum.UIFlexAlignment.Fill,
        Parent = main,
    })
    -- clickable wrapper, doubles as the hover-brighten surface
    local interact = self:Create("TextButton", {
        Text = "",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, -- hover fades to 0.97
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, compactRowHeight),
        BorderSizePixel = 0,
        TextTransparency = 1,
        ZIndex = interactZIndex or 1,
        Parent = main,
    })
    self:Create("UICorner", {
        Parent = interact,
    }, { CornerRadius = "ElementCornerRadius" })
    return main, stroke, interact
end
-- Like StyleElementBody but with a gradient stroke (subtle sheen) instead of a flat one.
-- White stroke base tinted by the ElementStrokeGradient. Used by the dropdown's header +
-- options cards. Returns the stroke.
function Window:StyleElementPanel(frame)
    self:Create("UIGradient", {
        Rotation = 270,
        Parent = frame,
    }, { Color = "ElementGradient" })
    self:Create("UICorner", {
        Parent = frame,
    }, { CornerRadius = "ElementCornerRadius" })
    local stroke = self:Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1, -- In = ElementStrokeTransparency
        Parent = frame,
    })
    self:Create("UIGradient", {
        Rotation = 270,
        Parent = stroke,
    }, { Color = "ElementStrokeGradient" })
    return stroke
end
-- Reveal a single instance: instantly set props when animate is false, else tween them with info.
function Window:_reveal(instance, props, animate, info)
    if not instance then
        return
    end
    if animate and not self.settings.reducedMotion then
        variables.tweenService:Create(instance, info or revealInfo, props):Play()
    else
        for property, value in props do
            instance[property] = value
        end
    end
end
-- Reveal the parts every non-Section element shares (fill/stroke/title/icon/descriptor).
function Window:_revealCommon(element, animate)
    self:_reveal(element.stroke, { Transparency = self.theme.ElementStrokeTransparency }, animate)
    self:_reveal(element.title, { TextTransparency = 0 }, animate)
    self:_reveal(element.main, { BackgroundTransparency = self.theme.ElementTransparency or 0 }, animate)
    if element.iconLabel then
        self:_reveal(element.iconLabel, { ImageTransparency = 0 }, animate)
    end
    if element.descriptor then
        -- a locked element keeps its reason at the locked strength, even when it was locked
        -- before the window first showed
        local transparency = if element.locked then lockedDescriptionTransparency else 0.7
        self:_reveal(element.descriptor.titleLabel, { TextTransparency = transparency }, animate)
    end
end
-- The reverse of _revealCommon: fade the same shared parts back out to fully transparent.
function Window:_hideCommon(element, animate)
    self:_reveal(element.stroke, { Transparency = 1 }, animate)
    self:_reveal(element.title, { TextTransparency = 1 }, animate)
    self:_reveal(element.main, { BackgroundTransparency = 1 }, animate)
    if element.iconLabel then
        self:_reveal(element.iconLabel, { ImageTransparency = 1 }, animate)
    end
    if element.descriptor then
        self:_reveal(element.descriptor.titleLabel, { TextTransparency = 1 }, animate)
    end
end
-- The rect main morphs into once collapsed: the same top-centre spot the old standalone
-- restore pill used to sit at, translated into main's own centre-anchored space (main never
-- changes AnchorPoint, so its Position always addresses its centre, not its top edge).
function Window:_collapsedRect()
    local size = if self.showIconOnly then collapsedIconSize else collapsedSize
    -- a pill that's been dragged stays where it was put, rather than snapping back to the top
    if self._collapsedPosition then
        return self._collapsedPosition, size
    end
    local home = UDim2.new(
        collapsedTop.X.Scale,
        collapsedTop.X.Offset,
        collapsedTop.Y.Scale,
        collapsedTop.Y.Offset + size.Y.Offset / 2
    )
    return home, size
end
-- true only when the window is fully shown and idle. hover/press animations gate on this so
-- nothing lights up mid show/hide/minimise reveal, while elements are still tweening in.
function Window:_interactive()
    return not self.animating and not self.hidden
end
-- true when the window is up and not mid reveal or hide. action icons settle on this rather
-- than _interactive: minimise animates too, but it never repaints the icons the way show and
-- hide do, so an icon settling during it has nothing to fight and would otherwise stay lit.
function Window:_settled()
    return not self.hidden and not self._revealing
end
function Window:Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.connections, connection)
    return connection
end
-- Like Connect, but also files the connection on the element that owns it, so Tab:Remove can
-- tear an element's connections down instead of leaving them tracked until Unload. Every
-- persistent element connection funnels through here.
function Window:ConnectFor(owner, signal, callback)
    local connection = self:Connect(signal, callback)
    owner.connections = owner.connections or {}
    table.insert(owner.connections, connection)
    return connection
end
-- Disconnect a connection from Window:Connect and drop it from the tracked list.
-- Transient UI (dropdown popups, removed tabs) calls this so open/close churn doesnt
-- pile up dead entries that only get cleared at Unload.
function Window:Disconnect(connection)
    if not connection then
        return
    end
    local index = table.find(self.connections, connection)
    if index then
        table.remove(self.connections, index)
    end
    connection:Disconnect()
end
-- Destroy a subtree and forget every tracked instance inside it. Transient elements
-- (notifications) use this instead of a bare Destroy so self.instances doesnt grow
-- for the whole session.
function Window:DestroySubtree(root)
    if not root then
        return
    end
    local inSubtree = { [root] = true }
    for _, descendant in root:GetDescendants() do
        inSubtree[descendant] = true
    end
    for i = #self.instances, 1, -1 do
        local instance = self.instances[i]
        if inSubtree[instance] then
            table.remove(self.instances, i)
            self.themeProperties[instance] = nil
            self.localeProperties[instance] = nil
        end
    end
    root:Destroy()
end
-- Drop a batch of connections in one go. Disconnect does a linear scan and a shift per
-- connection, which is fine for one and quadratic for a thousand; this filters each list once.
-- `owner` is the element that also tracked them, if any.
function Window:DisconnectMany(owner, connections)
    if not connections or #connections == 0 then
        return
    end
    local dropping = {}
    for _, connection in connections do
        dropping[connection] = true
        connection:Disconnect()
    end
    local function filter(list)
        if not list then
            return
        end
        local kept = 0
        for index = 1, #list do
            local entry = list[index]
            if not dropping[entry] then
                kept += 1
                list[kept] = entry
            end
        end
        for index = #list, kept + 1, -1 do
            list[index] = nil
        end
    end
    filter(self.connections)
    if owner and owner ~= self then
        filter(owner.connections)
    end
end
-- DestroySubtree for a batch. One walk of the tracked instances for the whole set rather than
-- one per subtree - tearing down a long list was otherwise re-walking every instance in the
-- window for every row it dropped.
function Window:DestroySubtrees(roots)
    if not roots or #roots == 0 then
        return
    end
    local inSubtree = {}
    for _, root in roots do
        inSubtree[root] = true
        for _, descendant in root:GetDescendants() do
            inSubtree[descendant] = true
        end
    end
    local kept = 0
    for index = 1, #self.instances do
        local instance = self.instances[index]
        if inSubtree[instance] then
            self.themeProperties[instance] = nil
            self.localeProperties[instance] = nil
        else
            kept += 1
            self.instances[kept] = instance
        end
    end
    for index = #self.instances, kept + 1, -1 do
        self.instances[index] = nil
    end
    for _, root in roots do
        root:Destroy()
    end
end
function Window:Unload()
    self.unloaded = true
    local lifecycle = require(script.Parent.element)
    for _, tab in self.tabs do
        lifecycle.teardown(self, tab.elements)
    end
    if self._sia then
        self._sia:window("close")
    end
    -- drop our effects and release the gui they hung on, but leave the enabled flag alone -
    -- another window may still be open and haptics arent ours to switch off for it
    hapticEngine.teardown()
    hapticEngine.releaseContainer(self.screenGui)
    if self._liveTween then
        self._liveTween:Cancel() -- unparks the LiveAnimation loop before we destroy the gradient
        self._liveTween = nil
    end
    for i = #self.connections, 1, -1 do
        self.connections[i]:Disconnect()
    end
    for i = #self.instances, 1, -1 do
        self.instances[i]:Destroy()
    end
    -- destroying isnt forgetting: a hub that loads and unloads repeatedly would keep the whole
    -- dead instance graph reachable through the handle it still holds. DestroySubtree already
    -- clears as it goes, so match it here.
    table.clear(self.connections)
    table.clear(self.instances)
    table.clear(self.themeProperties)
    table.clear(self.localeProperties)
    table.clear(self.controls)
    table.clear(self.tabs)
end
return Window
end
__ensureNode("Rayfield/themes/amethyst")
__factories["Rayfield/themes/amethyst"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Deep violet dark theme with a purple accent. Partial: overrides the violet tones + accent,
-- inherits corners, fonts and toggle/field behaviour from default.
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 16, 32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 22, 46)),
    }),
    ShadowColor = Color3.fromRGB(12, 6, 22),
    ElementStroke = Color3.fromRGB(54, 42, 74),
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 24, 48)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 28, 54)),
    }),
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(72, 58, 104)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(88, 72, 124)),
    }),
    ElementStrokeHover = Color3.fromRGB(84, 68, 118),
    TabBackground = ColorSequence.new(Color3.fromRGB(54, 42, 80), Color3.fromRGB(34, 26, 52)),
    TabStroke = ColorSequence.new(Color3.fromRGB(88, 70, 128), Color3.fromRGB(54, 42, 80)),
    SliderBackground = Color3.fromRGB(46, 36, 68),
    SliderBackgroundHover = Color3.fromRGB(60, 48, 90),
    SliderProgress = ColorSequence.new(Color3.fromRGB(170, 112, 248), Color3.fromRGB(138, 80, 224)),
    -- Violet accent for the active toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(168, 110, 246),
    AccentStroke = Color3.fromRGB(200, 154, 255),
    ToggleKnobOff = Color3.fromRGB(224, 214, 236), -- cool off-knob on the dark track
    StatBackground = Color3.fromRGB(24, 18, 38),
    DropdownHighlight = Color3.fromRGB(168, 110, 246),
    NeutralButton = Color3.fromRGB(46, 36, 68),
    NeutralButtonHover = Color3.fromRGB(60, 48, 90),
    NeutralButtonStroke = Color3.fromRGB(140, 116, 190),
}
end
__ensureNode("Rayfield/themes/cobalt")
__factories["Rayfield/themes/cobalt"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Deep cobalt dark theme with blue accents. A partial theme: it only overrides the colours that
-- differ from default and inherits the rest (corners, fonts, toggle/field behaviour) from it.
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 16, 34)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 26, 50)),
    }),
    ShadowColor = Color3.fromRGB(6, 8, 20),
    ElementStroke = Color3.fromRGB(44, 52, 82),
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 32, 58)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 38, 66)),
    }),
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 66, 104)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 82, 124)),
    }),
    ElementStrokeHover = Color3.fromRGB(64, 76, 116),
    TabBackground = ColorSequence.new(Color3.fromRGB(48, 58, 92), Color3.fromRGB(30, 38, 64)),
    TabStroke = ColorSequence.new(Color3.fromRGB(78, 92, 140), Color3.fromRGB(48, 58, 92)),
    SliderBackground = Color3.fromRGB(40, 48, 78),
    SliderBackgroundHover = Color3.fromRGB(54, 64, 100),
    SliderProgress = ColorSequence.new(Color3.fromRGB(64, 132, 248), Color3.fromRGB(42, 104, 224)),
    -- Blue accent for the active toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(48, 120, 240),
    AccentStroke = Color3.fromRGB(96, 164, 255),
    ToggleKnobOff = Color3.fromRGB(196, 206, 232), -- cool off-knob on the dark track
    StatBackground = Color3.fromRGB(20, 26, 48),
    DropdownHighlight = Color3.fromRGB(48, 120, 240),
    NeutralButton = Color3.fromRGB(40, 48, 78),
    NeutralButtonHover = Color3.fromRGB(54, 64, 100),
    NeutralButtonStroke = Color3.fromRGB(120, 138, 195), -- clearly lighter than the fill, reads at 0.85
}
end
__ensureNode("Rayfield/themes/default")
__factories["Rayfield/themes/default"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.Parent.utility.variables)
return {
    CornerRoundness = UDim.new(0, 20),
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 10)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 25, 25)),
    }),
    ShadowColor = Color3.fromRGB(20, 20, 20),
    ElementStroke = Color3.fromRGB(35, 35, 35),
    -- Per-element fill gradient (applied over a white base)
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 35)),
    }),
    -- Subtle sheen tint for gradient strokes (dropdown cards). Kept lighter than the fill so
    -- the edge still reads low in the window, where the bg gradient is itself ~35.
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 48, 48)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(58, 58, 58)),
    }),
    TabColor = Color3.fromRGB(255, 255, 255),
    TabBackground = ColorSequence.new(Color3.fromRGB(50, 50, 50), Color3.fromRGB(35, 35, 35)),
    TabStroke = ColorSequence.new(Color3.fromRGB(95, 95, 95), Color3.fromRGB(50, 50, 50)),
    SliderBackground = Color3.fromRGB(47, 47, 47),
    SliderBackgroundHover = Color3.fromRGB(60, 60, 60),
    SliderProgress = ColorSequence.new(Color3.fromRGB(0, 170, 127), Color3.fromRGB(0, 134, 98)),
    SliderStroke = Color3.fromRGB(255, 255, 255),
    ActionColor = Color3.fromRGB(255, 255, 255),
    TitleFont = variables.brandFont(Enum.FontWeight.SemiBold),
    Font = variables.brandFont(Enum.FontWeight.Medium),
    ContentColor = Color3.fromRGB(255, 255, 255),
    LiveAnimation = false, -- Subtly changes window gradient and shadow offset to make Rayfield feel more natural.
    DarkToggleOverlay = true,
    ElementTransparency = 0,
    ElementStrokeTransparency = 0,
    ElementStrokeHoverTransparency = 0,
    ElementStrokeHover = Color3.fromRGB(50, 50, 50),
    ElementCornerRadius = UDim.new(0, 12),
    ElementTextHoverColor = Color3.fromRGB(255, 255, 255),
    TitlingColor = Color3.fromRGB(255, 255, 255),
    DropdownHighlight = Color3.fromRGB(255, 255, 255),
    -- Accent for the active toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(23, 153, 110),
    AccentStroke = Color3.fromRGB(32, 201, 144),
    AccentGlow = 0.4, -- shown transparency of the toggle's accent glow
    StatBackground = Color3.fromRGB(25, 25, 25),
    SliderHandle = Color3.fromRGB(255, 255, 255),
    PillCornerRadius = UDim.new(1, 0), -- tab pills + the collapsed icon
    -- Toggle switch: track colour + transparency, and the off-knob's colour + transparency.
    ToggleTrack = Color3.fromRGB(0, 0, 0),
    ToggleTrackTransparency = 0.9,
    ToggleKnobOff = Color3.fromRGB(255, 255, 255),
    ToggleKnobOffTransparency = 0.8,
    -- Inset fields (input, keybind box): fill, its transparency, and the soft glow behind them.
    FieldBackground = Color3.fromRGB(255, 255, 255),
    FieldTransparency = 0.9,
    FieldGlow = Color3.fromRGB(255, 255, 255),
    PlaceholderColor = Color3.fromRGB(178, 178, 178), -- input/search hint text
    SurfaceStroke = Color3.fromRGB(255, 255, 255), -- faint rim on window/field/toast/popup surfaces
    -- Popup neutral (secondary) button: rest, hover and edge.
    NeutralButton = Color3.fromRGB(38, 38, 38),
    NeutralButtonHover = Color3.fromRGB(54, 54, 54),
    NeutralButtonStroke = Color3.fromRGB(255, 255, 255),
    ErrorColor = Color3.fromRGB(185, 50, 50),
    ErrorStrokeColor = Color3.fromRGB(240, 75, 75),
}
end
__ensureNode("Rayfield/themes/ember")
__factories["Rayfield/themes/ember"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Warm charcoal dark theme with an amber accent. Partial: overrides the warm tones + accent,
-- inherits corners, fonts and toggle/field behaviour from default.
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 18, 16)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(32, 27, 23)),
    }),
    ShadowColor = Color3.fromRGB(16, 12, 8),
    ElementStroke = Color3.fromRGB(54, 46, 40),
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 27, 23)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 32, 27)),
    }),
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(72, 62, 52)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(88, 76, 64)),
    }),
    ElementStrokeHover = Color3.fromRGB(84, 72, 60),
    TabBackground = ColorSequence.new(Color3.fromRGB(56, 47, 40), Color3.fromRGB(36, 30, 26)),
    TabStroke = ColorSequence.new(Color3.fromRGB(92, 78, 66), Color3.fromRGB(56, 47, 40)),
    SliderBackground = Color3.fromRGB(48, 40, 34),
    SliderBackgroundHover = Color3.fromRGB(62, 52, 44),
    SliderProgress = ColorSequence.new(Color3.fromRGB(244, 152, 44), Color3.fromRGB(220, 110, 24)),
    -- Amber accent for the active toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(240, 142, 40),
    AccentStroke = Color3.fromRGB(255, 182, 92),
    ToggleKnobOff = Color3.fromRGB(232, 224, 214), -- warm off-knob on the dark track
    StatBackground = Color3.fromRGB(26, 21, 18),
    DropdownHighlight = Color3.fromRGB(240, 142, 40),
    NeutralButton = Color3.fromRGB(48, 40, 34),
    NeutralButtonHover = Color3.fromRGB(64, 54, 46),
    NeutralButtonStroke = Color3.fromRGB(150, 128, 104),
}
end
__ensureNode("Rayfield/themes/frost")
__factories["Rayfield/themes/frost"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.Parent.utility.variables)
-- Light theme: cool white surfaces, dark text and cyan accents.
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(246, 249, 251)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 241, 245)),
    }),
    -- Soft cool shadow so the window lifts off a light background without a hard edge.
    ShadowColor = Color3.fromRGB(116, 124, 132),
    LiveAnimation = false,
    -- Opaque white elements read against the near-white window through a thin border, not a tint.
    ElementTransparency = 0,
    ElementStroke = Color3.fromRGB(218, 224, 228),
    ElementGradient = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
    ElementStrokeGradient = ColorSequence.new(Color3.fromRGB(224, 230, 234), Color3.fromRGB(232, 238, 242)),
    ElementStrokeTransparency = 0.1,
    ElementStrokeHoverTransparency = 0,
    ElementStrokeHover = Color3.fromRGB(0, 176, 208), -- cyan edge on hover
    DarkToggleOverlay = false, -- no dark veil; the track colour carries the switch instead
    -- Dark label so it reads unselected on white and stays legible on the cyan selected pill.
    TabColor = Color3.fromRGB(38, 42, 46),
    TabBackground = ColorSequence.new(Color3.fromRGB(0, 176, 208), Color3.fromRGB(0, 150, 184)),
    TabStroke = ColorSequence.new(Color3.fromRGB(80, 206, 230), Color3.fromRGB(0, 160, 196)),
    SliderBackground = Color3.fromRGB(224, 230, 234),
    SliderBackgroundHover = Color3.fromRGB(212, 220, 224),
    SliderProgress = ColorSequence.new(Color3.fromRGB(0, 182, 214), Color3.fromRGB(0, 146, 182)),
    SliderStroke = Color3.fromRGB(200, 206, 210),
    -- Cyan accent for the toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(0, 176, 208),
    AccentStroke = Color3.fromRGB(96, 210, 232),
    AccentGlow = 0.85, -- subtle accent bloom on the toggle/slider
    StatBackground = Color3.fromRGB(255, 255, 255),
    SliderHandle = Color3.fromRGB(60, 66, 72), -- dark grip instead of a white blob
    -- Opaque grey track so the switch reads on white without the dark overlay; white off-knob.
    ToggleTrack = Color3.fromRGB(198, 204, 210),
    ToggleTrackTransparency = 0,
    ToggleKnobOffTransparency = 0.05,
    -- Visible grey inset fields with a soft grey shadow instead of an invisible white one.
    FieldBackground = Color3.fromRGB(224, 230, 234),
    FieldTransparency = 0,
    FieldGlow = Color3.fromRGB(148, 154, 160),
    PlaceholderColor = Color3.fromRGB(138, 144, 150),
    SurfaceStroke = Color3.fromRGB(204, 210, 214),
    -- Light secondary button (dark text via adaptive contrast) instead of a dark blob on white.
    NeutralButton = Color3.fromRGB(224, 230, 234),
    NeutralButtonHover = Color3.fromRGB(212, 220, 224),
    NeutralButtonStroke = Color3.fromRGB(242, 246, 248), -- lighter than the fill
    ActionColor = Color3.fromRGB(68, 74, 80), -- top-bar icons
    TitlingColor = Color3.fromRGB(26, 30, 34),
    TitleFont = variables.brandFont(Enum.FontWeight.SemiBold),
    Font = variables.brandFont(Enum.FontWeight.Medium),
    ContentColor = Color3.fromRGB(42, 46, 52),
    ElementTextHoverColor = Color3.fromRGB(18, 22, 26),
    DropdownHighlight = Color3.fromRGB(0, 176, 208),
    ErrorColor = Color3.fromRGB(200, 60, 55),
    ErrorStrokeColor = Color3.fromRGB(240, 80, 70),
}
end
__ensureNode("Rayfield/themes/midnight")
__factories["Rayfield/themes/midnight"] = function(script, require)
--!strict
-- Deep obsidian-indigo theme with electric cyan-indigo accents, tuned for high legibility
-- over vibrant game worlds (Anime Pixel Legends).
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 14, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 24, 46)),
    }),
    ShadowColor = Color3.fromRGB(4, 6, 16),
    ElementStroke = Color3.fromRGB(40, 52, 82),
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 28, 52)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 34, 62)),
    }),
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(54, 72, 114)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 92, 142)),
    }),
    ElementStrokeHover = Color3.fromRGB(74, 118, 178),
    TabBackground = ColorSequence.new(Color3.fromRGB(42, 62, 104), Color3.fromRGB(26, 36, 66)),
    TabStroke = ColorSequence.new(Color3.fromRGB(82, 146, 232), Color3.fromRGB(50, 74, 128)),
    SliderBackground = Color3.fromRGB(34, 44, 72),
    SliderBackgroundHover = Color3.fromRGB(48, 62, 98),
    SliderProgress = ColorSequence.new(Color3.fromRGB(56, 189, 248), Color3.fromRGB(99, 102, 241)),
    AccentColor = Color3.fromRGB(56, 189, 248),
    AccentStroke = Color3.fromRGB(125, 211, 252),
    ToggleKnobOff = Color3.fromRGB(203, 213, 235),
    StatBackground = Color3.fromRGB(17, 23, 42),
    DropdownHighlight = Color3.fromRGB(56, 189, 248),
    NeutralButton = Color3.fromRGB(36, 46, 76),
    NeutralButtonHover = Color3.fromRGB(50, 64, 102),
    NeutralButtonStroke = Color3.fromRGB(118, 144, 202),
}
end
__ensureNode("Rayfield/themes/rose")
__factories["Rayfield/themes/rose"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Dark theme with a rose accent. Partial: overrides the warm-plum tones + pink accent, inherits
-- corners, fonts and toggle/field behaviour from default.
return {
    WindowColor = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 18, 22)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 26, 31)),
    }),
    ShadowColor = Color3.fromRGB(18, 10, 14),
    ElementStroke = Color3.fromRGB(58, 44, 50),
    ElementGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 25, 29)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 30, 34)),
    }),
    ElementStrokeGradient = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(76, 58, 66)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(92, 70, 80)),
    }),
    ElementStrokeHover = Color3.fromRGB(88, 66, 74),
    TabBackground = ColorSequence.new(Color3.fromRGB(62, 46, 53), Color3.fromRGB(38, 29, 33)),
    TabStroke = ColorSequence.new(Color3.fromRGB(102, 78, 88), Color3.fromRGB(62, 46, 53)),
    SliderBackground = Color3.fromRGB(50, 38, 44),
    SliderBackgroundHover = Color3.fromRGB(64, 50, 56),
    SliderProgress = ColorSequence.new(Color3.fromRGB(244, 88, 140), Color3.fromRGB(220, 60, 116)),
    -- Rose accent for the active toggle, slider glow and popup primary button.
    AccentColor = Color3.fromRGB(240, 82, 138),
    AccentStroke = Color3.fromRGB(255, 134, 178),
    ToggleKnobOff = Color3.fromRGB(236, 220, 226), -- warm off-knob on the dark track
    StatBackground = Color3.fromRGB(28, 20, 24),
    DropdownHighlight = Color3.fromRGB(240, 82, 138),
    NeutralButton = Color3.fromRGB(50, 38, 44),
    NeutralButtonHover = Color3.fromRGB(64, 50, 56),
    NeutralButtonStroke = Color3.fromRGB(170, 122, 140),
}
end
__ensureNode("Rayfield/utility/HapticEngine")
__factories["Rayfield/utility/HapticEngine"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Haptic feedback. A thin wrapper over HapticEffect that buzzes the player's device
-- (phone, gamepad, VR controller) on two interactions: a press and a notification. We map
-- them to the presets that feel best in practice - the softer UIHover tick for a press, the
-- crisper UIClick for a notification. No-ops on devices without haptics, off from settings.
local variables = require(script.Parent.variables)
local hapticEngine = {}
hapticEngine.enabled = false -- off by default; the settings toggle flips it (see setEnabled)
-- Resolve the presets once. HapticEffect (and its enum) only exist on newer clients, so
-- everything below is gated on this: on an old client `types` stays empty and every call
-- is a no-op. pcall guards the enum lookup too, since indexing a missing value would throw.
type HapticTypes = {
    click: Enum.HapticEffectType?,
    notify: Enum.HapticEffectType?,
}
local types: HapticTypes = {}
local supported, resolvedTypes = pcall(function()
    Instance.new("HapticEffect"):Destroy() -- probe: errors on clients without the class
    return {
        click = Enum.HapticEffectType.UIHover, -- presses use the softer hover tick
        notify = Enum.HapticEffectType.UIClick, -- notifications use the crisper click
    }
end)
if supported then
    types = resolvedTypes
end
-- One reusable effect per preset, made on first use and kept parented for the session.
--
-- These live with the interface, not in the Workspace the docs examples use. Workspace is
-- readable by the game's own scripts, so a pooled effect sitting there is the one piece of
-- Rayfield a game could find by walking the tree - everything else hides behind gethui with
-- a random name. An effect only needs *a* parent to play, not a world one.
local effects: { [Enum.HapticEffectType]: Instance } = {}
local container: Instance? = nil
-- Where new effects get parented. The window hands us its ScreenGui; until then (or after it
-- goes away) fall back to the container every Rayfield gui lives in.
function hapticEngine.setContainer(target: Instance?)
    container = target
end
-- Let go of a gui thats being torn down, without stamping on a container another window may
-- have set since. Passing nil clears whatever is held.
function hapticEngine.releaseContainer(target: Instance?)
    if target == nil or container == target then
        container = nil
    end
end
local function containerFor(): Instance
    if container and container.Parent then
        return container
    end
    return variables.guiContainer
end
local function effectFor(hapticType: Enum.HapticEffectType): Instance?
    local effect = effects[hapticType]
    -- recreate if it was never made, or got destroyed out from under us (Parent goes nil)
    if effect and effect.Parent then
        return effect
    end
    local ok, made = pcall(Instance.new, "HapticEffect")
    if not ok then
        return nil
    end
    local hapticEffect = made :: any
    hapticEffect.Type = hapticType
    local parented = pcall(function()
        made.Parent = containerFor()
    end)
    if not parented then
        made:Destroy()
        return nil
    end
    effects[hapticType] = made
    return made
end
local function play(hapticType: Enum.HapticEffectType?)
    if not hapticType or not hapticEngine.enabled then
        return
    end
    local effect = effectFor(hapticType)
    if effect then
        local hapticEffect = effect :: any
        pcall(hapticEffect.Play, effect)
    end
end
-- tap for a button, switch, tab or any discrete press
function hapticEngine.click()
    play(types.click)
end
-- attention buzz for a notification, toast or popup
function hapticEngine.notify()
    play(types.notify)
end
-- Global on/off for the settings toggle. Turning it off tears the pooled effects down so
-- nothing lingers behind; they're remade lazily if it's turned back on.
function hapticEngine.setEnabled(state: boolean?)
    hapticEngine.enabled = state and true or false
    if not hapticEngine.enabled then
        hapticEngine.teardown()
    end
end
-- Drop the pool without touching the enabled flag, so a window can clean up after itself
-- without deciding haptics for anyone else.
function hapticEngine.teardown()
    for hapticType, effect in effects do
        pcall(effect.Destroy, effect)
        effects[hapticType] = nil
    end
end
return hapticEngine
end
__ensureNode("Rayfield/utility/assetResolver")
__factories["Rayfield/utility/assetResolver"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local network = require(script.Parent.network)
local log = require(script.Parent.log)
export type AssetId = number | string
export type AssetDownloadUrl = string
export type CacheKey = AssetId
export type ResolvedAsset = AssetId
export type AssetRequestPayload = {
    Url: string,
    Method: string,
}
local assetResolver = {
    Enum = {
        AssetDownloadUrl = {
            RobloxDownloadUrl = "https://assetdelivery.roblox.com/v1/asset/?id=%d" :: AssetDownloadUrl,
            RoProxyDownloadUrl = "https://assetdelivery.roproxy.com/v1/asset?id=%d" :: AssetDownloadUrl,
        },
    },
}
assetResolver.__index = assetResolver
assetResolver.__type = "assetResolver"
type AssetResolverState = {
    contentCache: { [CacheKey]: string }?,
    contentCacheOrder: { CacheKey }?,
    contentDownloadUrl: AssetDownloadUrl,
    pendingRequests: { [CacheKey]: { thread } },
}
export type AssetResolver = AssetResolverState & {
    resolve: (self: AssetResolver, value: unknown) -> ResolvedAsset?,
    getAssetContentFromUrl: (self: AssetResolver, url: string, cacheKey: CacheKey?, forced: boolean?) -> string?,
    getAssetContentFromId: (self: AssetResolver, id: AssetId, forced: boolean?) -> string?,
}
-- example asset ids:
--[[
rbxassetid://12187277209,
rbxassetid://12187293441
]]
-- bodies are whole pngs and ttfs, and every caller gates on isfile, so a cached body is only ever
-- re-read inside a retry loop. keep the last few for that and evict the oldest, rather than pinning
-- a session's worth of assets in memory for readers that never come back
local contentCacheLimit = 8
function assetResolver.new(useCache: boolean?, assetContentDownloadUrl: AssetDownloadUrl?): AssetResolver
    local contentCache: { [CacheKey]: string }? = if useCache then {} else nil
    local self = setmetatable(
        {
            contentCache = contentCache,
            contentCacheOrder = if useCache then {} :: { CacheKey } else nil,
            contentDownloadUrl = assetContentDownloadUrl or assetResolver.Enum.AssetDownloadUrl.RobloxDownloadUrl,
            pendingRequests = {},
        } :: AssetResolverState,
        assetResolver
    ) :: any
    return self
end
function assetResolver.resolve(_self: AssetResolver, value: unknown): ResolvedAsset?
    if type(value) == "number" then
        return value
    end
    if type(value) ~= "string" then
        return nil
    end
    if string.sub(value, 1, 11) == "rbxasset://" or string.sub(value, 1, 11) == "rbxthumb://" then
        return value
    end
    local id = tonumber(string.match(value, "^rbxassetid://(%d+)$"))
    if id then
        return id
    end
    return nil
end
-- executors disagree on response shape, so trust the body only when whatever status
-- info the executor does give us says the request actually succeeded
local function isGoodResponse(response: unknown): boolean
    if type(response) ~= "table" then
        return false
    end
    local shaped = response :: { Body: unknown, StatusCode: unknown, Success: unknown }
    local body = shaped.Body
    if type(body) ~= "string" or #body == 0 then
        return false
    end
    if type(shaped.StatusCode) == "number" then
        local statusCode = shaped.StatusCode :: number
        return statusCode >= 200 and statusCode < 300
    end
    if type(shaped.Success) == "boolean" then
        return shaped.Success :: boolean
    end
    -- no status of any kind: a shape we dont know, so we cant say the body is the asset
    return false
end
function assetResolver.getAssetContentFromUrl(
    self: AssetResolver,
    url: string,
    cacheKey: CacheKey?,
    forced: boolean?
): string?
    -- forced skips the session cache, so retry loops see fresh responses
    local contentCache = self.contentCache
    if cacheKey ~= nil and contentCache and not forced then
        local cachedContent = contentCache[cacheKey]
        if cachedContent then
            return cachedContent
        end
    end
    -- one download per key at a time; late callers wait on the first request's body
    -- instead of racing their own copy down
    local pendingRequests = self.pendingRequests
    if cacheKey ~= nil then
        local pending = pendingRequests[cacheKey]
        if pending then
            table.insert(pending, coroutine.running())
            return coroutine.yield()
        end
        pendingRequests[cacheKey] = {}
    end
    local content: string? = nil
    local requestFn = network.getRequestFn()
    if not requestFn then
        log.warn("No request function available to download asset content.")
    else
        local success, response = pcall(
            requestFn,
            {
                Url = url,
                Method = "GET",
            } :: AssetRequestPayload
        )
        if success and isGoodResponse(response) then
            local body = (response :: { Body: string }).Body
            content = body
            if cacheKey ~= nil and contentCache then
                local order = self.contentCacheOrder
                if order and contentCache[cacheKey] == nil then
                    table.insert(order, cacheKey)
                    local oldest = if #order > contentCacheLimit then table.remove(order, 1) else nil
                    if oldest ~= nil then
                        contentCache[oldest] = nil
                    end
                end
                contentCache[cacheKey] = body
            end
        elseif not forced then
            log.warn("Failed to download asset content for url: " .. tostring(url))
        end
    end
    -- resume waiters with whatever we got, nil included, and always clear the entry.
    -- plain resume, since not every runtime's task.spawn can take a thread
    if cacheKey ~= nil then
        local waiting = pendingRequests[cacheKey]
        pendingRequests[cacheKey] = nil
        if waiting then
            for _, thread in waiting do
                coroutine.resume(thread, content)
            end
        end
    end
    return content
end
function assetResolver.getAssetContentFromId(self: AssetResolver, id: AssetId, forced: boolean?): string?
    local resolvedId = self:resolve(id)
    -- we can only download content for valid asset ids
    if not resolvedId or type(resolvedId) ~= "number" then
        log.warn("Invalid asset id: " .. tostring(resolvedId))
        return nil
    end
    local downloadUrl = string.format(self.contentDownloadUrl, resolvedId)
    return self:getAssetContentFromUrl(downloadUrl, resolvedId, forced)
end
return assetResolver
end
__ensureNode("Rayfield/utility/colors")
__factories["Rayfield/utility/colors"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local colors = {}
-- black or white, whichever reads better on the bg
function colors.contrastColor(color: Color3): Color3
    local luminance = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
    return if luminance > 0.5 then Color3.fromRGB(0, 0, 0) else Color3.fromRGB(255, 255, 255)
end
-- Coerce a Color3 to a ColorSequence (pass a ColorSequence through). UIGradient.Color
-- only accepts a sequence, so theme transforms feed colours through this.
function colors.toColorSequence(color: Color3 | ColorSequence): ColorSequence
    return if typeof(color) == "ColorSequence" then color else ColorSequence.new(color)
end
-- Pick near-black or white text for whatever colour it sits on, by perceived luminance.
-- Used for text on a solid fill whose colour comes from the theme (e.g. popup buttons).
function colors.contrastText(color: Color3): Color3
    local luminance = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
    return if luminance > 0.6 then Color3.fromRGB(20, 20, 20) else Color3.fromRGB(255, 255, 255)
end
return colors
end
__ensureNode("Rayfield/utility/constants")
__factories["Rayfield/utility/constants"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Shared visual constants. Theme-varying colours/fonts live in themes/; these dont.
local constants = {}
-- brand font asset (themes reference this too)
constants.fontAsset = "rbxassetid://12187365364"
-- This build's version, as in version.txt (bump both together).
constants.version = "1.2.7"
-- SIA's product token for Rayfield. Public by design: it names the product, it proves
-- nothing, and the collector checks everything it is sent.
constants.siaToken = "sia_rayfield_bd0f30653a58a75bac2987e3"
-- the input/keybind fields hug their text, tweening width instead of AutomaticSize so it animates
constants.pillResizeInfo = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
-- Every built-in icon Rayfield ships, by name. Single source of truth: secure mode caches
-- exactly these (see utility/image) so the UI never has to fall back to a raw asset id at
-- runtime. Add a new built-in icon here and it's cached automatically.
constants.icons = {
    close = 83277910885129,
    minimise = 108115485663409,
    maximise = 88738500661569,
    settings = 129180860773723,
    search = 100604009889706,
    chevron = 88479147175134,
    check = 125626312718314,
    dot = 91452555903853, -- unselected dropdown option (also the colorpicker "invisible" mark)
    colorpicker = 91452555903853, -- same hollow-box glyph as dot
    banner = 111263549366178,
    config = 125823673784681, -- saved-configurations picker
    rayfield = 80387863064905, -- default show icon on the sign-in toast
}
-- Accent used by the toggle switch + slider glow when active.
constants.accent = {
    on = Color3.fromRGB(23, 153, 110),
    onStroke = Color3.fromRGB(32, 201, 144),
}
-- Stat card accents per direction (fill drives the card + glow, stroke is the brighter edge).
constants.statAccents = {
    positive = {
        fill = ColorSequence.new(Color3.fromRGB(0, 170, 127), Color3.fromRGB(0, 134, 98)),
        stroke = ColorSequence.new(Color3.fromRGB(0, 213, 156), Color3.fromRGB(0, 189, 135)),
    },
    negative = {
        fill = ColorSequence.new(Color3.fromRGB(172, 47, 47), Color3.fromRGB(135, 37, 37)),
        stroke = ColorSequence.new(Color3.fromRGB(255, 75, 75), Color3.fromRGB(244, 67, 67)),
    },
    -- Neutral matches RF2's default green stat exactly
    neutral = {
        fill = ColorSequence.new(Color3.fromRGB(0, 170, 127), Color3.fromRGB(0, 134, 98)),
        stroke = ColorSequence.new(Color3.fromRGB(0, 213, 156), Color3.fromRGB(0, 189, 135)),
    },
}
-- Named stacking layers for window furniture (assumes Global ZIndexBehavior)
constants.zIndex = {
    -- over an element's own content, so a locked element cant be reached through it
    elementLock = 60,
    elementLockContent = 65,
    bottomFade = 100,
    -- bottom-right notification cards, above the bottom fade + drag so they aren't dimmed or
    -- pierced by them (they land over the window's lower-right corner)
    notification = 1500,
    drag = 1000,
    -- top-centre and bottom-centre toasts float over the whole window
    toast = 2000,
    toastContent = 2001,
    restoreContent = 100001,
    restoreInteract = 100002,
}
-- DisplayOrder for the top-level ScreenGuis (the window vs the loading banner).
constants.displayOrder = {
    window = 99999,
    banner = 100000,
    -- modal popups sit above everything, dim included
    popup = 100001,
}
return constants
end
__ensureNode("Rayfield/utility/enums")
__factories["Rayfield/utility/enums"] = function(script, require)
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local enums = {}
-- FromValue with a manual scan fallback for executors whose Enum sandbox lacks it
function enums.itemFromValue(enumType, value)
    local ok, item = pcall(function()
        return enumType:FromValue(value)
    end)
    if ok and item then
        return item
    end
    local itemsOk, items = pcall(function()
        return enumType:GetEnumItems()
    end)
    if not itemsOk then
        return nil
    end
    for _, enumItem in items do
        if enumItem.Value == value then
            return enumItem
        end
    end
    return nil
end
return enums
end
__ensureNode("Rayfield/utility/filesystem")
__factories["Rayfield/utility/filesystem"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Filesystem Abstraction
-- Uses native executor functions when available, simulates with instances
local services = require(script.Parent.services)
-- local variables = require(script.Parent.variables)
local filesystem = {}
local isStudio = services.getService("RunService"):IsStudio()
-- writefile alone isnt proof of a full file API; every one of these gets called
-- unconditionally somewhere, so a partial set must fall through to no filesystem at all
local hasNativeFS = not isStudio
    and typeof(writefile) == "function"
    and typeof(readfile) == "function"
    and typeof(isfile) == "function"
    and typeof(isfolder) == "function"
    and typeof(makefolder) == "function"
    and typeof(listfiles) == "function"
    and typeof(delfile) == "function"
    and typeof(delfolder) == "function"
if hasNativeFS then
    -- Native executor environment - wrap globals directly
    function filesystem.writefile(path: string, content: string)
        writefile(path, content)
    end
    function filesystem.readfile(path: string): string
        return readfile(path)
    end
    -- appendfile is missing on several executors, so only wrap it when its real;
    -- the shared fallback below covers the rest
    if typeof(appendfile) == "function" then
        function filesystem.appendfile(path: string, content: string)
            appendfile(path, content)
        end
    end
    function filesystem.isfile(path: string): boolean
        return isfile(path)
    end
    function filesystem.delfile(path: string)
        delfile(path)
    end
    function filesystem.listfiles(folder: string): { string }
        return listfiles(folder)
    end
    function filesystem.makefolder(path: string)
        makefolder(path)
    end
    function filesystem.isfolder(path: string): boolean
        return isfolder(path)
    end
    function filesystem.delfolder(path: string)
        delfolder(path)
    end
elseif isStudio then
    -- Studio simulation using Instance hierarchy under ReplicatedStorage.
    -- Files are StringValues, folders are Folders. Glass is glass.
    local root = Instance.new("Folder")
    root.Name = "Filesystem"
    root.Parent = services.getService("ReplicatedStorage")
    local function splitPath(path: string): { string }
        local parts = {}
        for part in string.gmatch(path, "[^/]+") do
            table.insert(parts, part)
        end
        return parts
    end
    local function resolveParent(parts: { string }, createMissing: boolean): Instance?
        local current: Instance = root
        for i = 1, #parts - 1 do
            local child = current:FindFirstChild(parts[i])
            if not child then
                if not createMissing then
                    return nil
                end
                local folder = Instance.new("Folder")
                folder.Name = parts[i]
                folder.Parent = current
                child = folder
            end
            current = child :: Instance
        end
        return current
    end
    local function fileFromInstance(instance: Instance?): StringValue?
        if instance and instance:IsA("StringValue") then
            return instance
        end
        return nil
    end
    function filesystem.writefile(path: string, content: string)
        local parts = splitPath(path)
        assert(#parts > 0, "Invalid path")
        local parent = resolveParent(parts, true)
        assert(parent, "Invalid path")
        local fileName = parts[#parts]
        local existing = parent:FindFirstChild(fileName)
        local existingFile = fileFromInstance(existing)
        if existingFile then
            existingFile.Value = content
        else
            if existing then
                existing:Destroy()
            end
            local file = Instance.new("StringValue")
            file.Name = fileName
            file.Value = content
            file.Parent = parent
        end
    end
    function filesystem.readfile(path: string): string
        local parts = splitPath(path)
        assert(#parts > 0, "Invalid path")
        local parent = resolveParent(parts, false)
        assert(parent, "File not found: " .. path)
        local file = parent:FindFirstChild(parts[#parts])
        local stringFile = fileFromInstance(file)
        assert(stringFile, "File not found: " .. path)
        return stringFile.Value
    end
    function filesystem.isfile(path: string): boolean
        local parts = splitPath(path)
        if #parts == 0 then
            return false
        end
        local parent = resolveParent(parts, false)
        if not parent then
            return false
        end
        return fileFromInstance(parent:FindFirstChild(parts[#parts])) ~= nil
    end
    function filesystem.listfiles(folder: string): { string }
        local parts = splitPath(folder)
        local current: Instance = root
        for _, part in parts do
            local child = current:FindFirstChild(part)
            if not child or not child:IsA("Folder") then
                error("Folder not found: " .. folder)
            end
            current = child
        end
        local results: { string } = {}
        for _, child in current:GetChildren() do
            table.insert(results, folder .. "/" .. child.Name)
        end
        return results
    end
    function filesystem.delfile(path: string)
        local parts = splitPath(path)
        assert(#parts > 0, "Invalid path")
        local parent = resolveParent(parts, false)
        assert(parent, "File not found: " .. path)
        local file = parent:FindFirstChild(parts[#parts])
        local stringFile = fileFromInstance(file)
        assert(stringFile, "File not found: " .. path)
        stringFile:Destroy()
    end
    function filesystem.makefolder(path: string)
        local parts = splitPath(path)
        if #parts == 0 then
            return
        end
        local current: Instance = root
        for _, part in parts do
            local child = current:FindFirstChild(part)
            if not child then
                local folder = Instance.new("Folder")
                folder.Name = part
                folder.Parent = current
                child = folder
            end
            current = child :: Instance
        end
    end
    function filesystem.isfolder(path: string): boolean
        local parts = splitPath(path)
        if #parts == 0 then
            return false
        end
        local current: Instance = root
        for _, part in parts do
            local child = current:FindFirstChild(part)
            if not child or not child:IsA("Folder") then
                return false
            end
            current = child
        end
        return true
    end
    function filesystem.delfolder(path: string)
        local parts = splitPath(path)
        assert(#parts > 0, "Invalid path")
        local parent = resolveParent(parts, false)
        assert(parent, "Folder not found: " .. path)
        local folder = parent:FindFirstChild(parts[#parts])
        assert(folder and folder:IsA("Folder"), "Folder not found: " .. path)
        folder:Destroy()
    end
end
-- append built from read + write, shared by the studio sim and executors without
-- appendfile. creates the file when its missing, same as the native global does
if filesystem.writefile and not filesystem.appendfile then
    function filesystem.appendfile(path: string, content: string)
        local existing = if filesystem.isfile(path) then filesystem.readfile(path) else nil
        filesystem.writefile(path, if existing then existing .. content else content)
    end
end
function filesystem.ensureFolder(path: string)
    if not filesystem.isfolder(path) then
        filesystem.makefolder(path)
    end
end
function filesystem.ensureDir(dir: string)
    local built = ""
    for part in string.gmatch(dir, "[^/]+") do
        built = if built == "" then part else built .. "/" .. part
        if not filesystem.isfolder(built) then
            filesystem.makefolder(built)
        end
    end
end
return filesystem
end
__ensureNode("Rayfield/utility/filesystemManager")
__factories["Rayfield/utility/filesystemManager"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local filesystem = require(script.Parent.filesystem)
local path = require(script.Parent.path)
-- defaults
local DEFAULT_ROOT_PATH = "Rayfield"
local fileSystemManager = {}
fileSystemManager.__index = fileSystemManager
export type FileSystemManager = {
    root: string,
    assets: string,
    getPath: (self: FileSystemManager, subpath: string?) -> string,
    getAssetsFolder: (self: FileSystemManager, subfolder: string?) -> string,
    getRootFolder: (self: FileSystemManager) -> string,
}
function fileSystemManager.new(name: string?): FileSystemManager
    -- ensure the folder exists
    local root = name or DEFAULT_ROOT_PATH
    local self = setmetatable({
        root = root,
        assets = root .. "/Assets",
    }, fileSystemManager) :: any
    pcall(filesystem.ensureFolder, self.root)
    pcall(filesystem.ensureFolder, self.assets)
    return self
end
function fileSystemManager:getPath(subpath: string?): string
    return path.join(self.root, subpath)
end
function fileSystemManager:getAssetsFolder(subfolder: string?): string
    if subfolder then
        local assetPath = path.join(self.assets, subfolder)
        pcall(filesystem.ensureFolder, assetPath)
        return assetPath
    end
    return self.assets
end
function fileSystemManager:getRootFolder(): string
    return self.root
end
return fileSystemManager
end
__ensureNode("Rayfield/utility/flagNames")
__factories["Rayfield/utility/flagNames"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local flagNames = {}
local offsetBasis = 2166136261
local prime = 16777619
-- FNV-1a over the raw bytes. Same name, same flag, every session, or saved configs stop reloading.
local function hashName(name: string): number
    local hash = offsetBasis
    for index = 1, #name do
        hash = bit32.bxor(hash, string.byte(name, index))
        -- split the multiply so it never runs out of double precision
        local low = hash % 65536
        local high = (hash - low) / 65536
        hash = (((high * prime) % 65536) * 65536 + low * prime) % 4294967296
    end
    return hash
end
-- Derives a suitable config flag key from element name.
function flagNames.deriveFlagFromName(name: string): string
    local flag = name:gsub("(%S+)", function(w: string): string
        return w:sub(1, 1):upper() .. w:sub(2, -1)
    end):gsub("[^%w]", "")
    -- %w is ASCII only, so a name like "音量" strips down to nothing and the element would
    -- silently skip persistence. Hash the name instead and it keeps a stable key.
    if flag == "" and name ~= "" then
        return string.format("Flag%08x", hashName(name))
    end
    return flag
end
return flagNames
end
__ensureNode("Rayfield/utility/fontManager")
__factories["Rayfield/utility/fontManager"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local services = require(script.Parent.services)
local httpService = services.getService("HttpService")
local runService = services.getService("RunService")
local fileSystem = require(script.Parent.filesystem)
local assetResolver = require(script.Parent.assetResolver)
local log = require(script.Parent.log)
local path = require(script.Parent.path)
local function jsonEncode(data: unknown): string?
    local success, result = pcall(function()
        return httpService:JSONEncode(data)
    end)
    if success and type(result) == "string" then
        return result
    else
        log.warn("Failed to encode JSON:", result)
        return nil
    end
end
local function jsonDecode(jsonString: string): unknown?
    local success, result = pcall(function()
        return httpService:JSONDecode(jsonString)
    end)
    if success then
        return result
    else
        log.warn("Failed to decode JSON:", result)
        return nil
    end
end
local fontManager = {}
fontManager.__type = "fontManager"
export type FontFace = {
    name: string,
    family: string,
    weight: number,
    style: string,
    assetId: string,
}
export type FontManifest = {
    name: string,
    faces: { FontFace },
}
export type CachedFont = {
    customId: number | string,
    manifest: FontManifest,
    loadedFromDisk: boolean,
    variants: { [string]: Font },
}
export type FontCache = { [number]: CachedFont }
export type FontResolverOptions = {
    fallbackFont: Font?,
    saveToDisk: boolean?,
    skipCache: boolean?,
}
type FontManagerState = {
    _debug: boolean,
    _pendingLoads: { [string]: { thread } },
    rootFolder: string,
    assetResolver: assetResolver.AssetResolver,
    defaultOptions: FontResolverOptions,
    fontCache: FontCache?,
}
export type FontManager = FontManagerState & {
    resolve: (self: FontManager, id: number | string) -> Font?,
    loadFont: (
        self: FontManager,
        id: (number | string)?,
        fontWeight: Enum.FontWeight?,
        fontStyle: Enum.FontStyle?,
        saveToDisk: boolean?,
        skipCache: boolean?
    ) -> Font?,
    getFontFromId: (self: FontManager, id: number | string) -> Font?,
}
export type fontManager = FontManager
-- the manifest comes off the network, so trust nothing about its shape. names feed straight
-- into disk paths, so sanitize them here too. returns nil for anything we cant use.
local function validateManifest(manifest: unknown): FontManifest?
    local candidate = manifest :: any
    if type(candidate) ~= "table" or type(candidate.name) ~= "string" or type(candidate.faces) ~= "table" then
        return nil
    end
    candidate.name = path.sanitizeFile(candidate.name)
    if #candidate.name == 0 or #candidate.faces == 0 then
        return nil
    end
    for _, face in candidate.faces do
        if type(face) ~= "table" or type(face.name) ~= "string" or type(face.assetId) ~= "string" then
            return nil
        end
        face.name = path.sanitizeFile(face.name)
        if #face.name == 0 then
            return nil
        end
    end
    return candidate :: FontManifest
end
-- a face only downloads when its file is missing, so an error page or a truncated body written to
-- disk would shadow the real font every session after. check the signature like we do for pngs
local fontSignatures = { "\0\1\0\0", "OTTO", "true", "ttcf", "wOFF", "wOF2" }
local function isFontBody(body: string): boolean
    for _, signature in fontSignatures do
        if string.sub(body, 1, #signature) == signature then
            return true
        end
    end
    return false
end
local env = getfenv()
local function variantKey(fontWeight: Enum.FontWeight, fontStyle: Enum.FontStyle): string
    return tostring(fontWeight) .. "|" .. tostring(fontStyle)
end
local function resolveId(id: unknown): number?
    if type(id) == "number" then
        return id
    end
    if type(id) == "string" then
        return tonumber(id)
    end
    return nil
end
function fontManager.__index(self: FontManagerState, key: unknown): unknown
    local classMember = (fontManager :: any)[key]
    if classMember ~= nil then
        return classMember
    end
    local resolvedId = resolveId(key)
    if not resolvedId then
        return nil
    end
    local fontCache = self.fontCache
    if fontCache then
        local cached = fontCache[resolvedId]
        if cached then
            local regularKey = variantKey(Enum.FontWeight.Regular, Enum.FontStyle.Normal)
            local regularFont = cached.variants and cached.variants[regularKey]
            if regularFont then
                return regularFont
            end
            for _, font in pairs(cached.variants or {}) do
                return font
            end
        end
    end
    return nil
end
function fontManager.new(
    rootFolder: string,
    useDebug: boolean?,
    useCache: boolean?,
    assetContentDownloadUrl: assetResolver.AssetDownloadUrl?,
    defaultOptions: FontResolverOptions?
): FontManager
    local defaultResolverOptions = defaultOptions
        or {
            saveToDisk = true,
            skipCache = not useCache or false,
            fallbackFont = Font.fromEnum(Enum.Font.SourceSans),
        }
    local self = setmetatable(
        {
            rootFolder = rootFolder,
            fontCache = if useCache then {} :: FontCache else nil,
            assetResolver = assetResolver.new(useCache, assetContentDownloadUrl),
            defaultOptions = defaultResolverOptions,
            _debug = useDebug or runService:IsStudio() or false,
            _pendingLoads = {},
        } :: FontManagerState,
        fontManager
    ) :: any
    -- executors without filesystem support must degrade to the fallback font, not kill the require
    pcall(fileSystem.ensureFolder, rootFolder)
    return self
end
-- the full manifest + face pipeline for one font. slow path only; loadFont wraps it
-- with the session cache and in-flight dedup
local function fetchFont(
    self: FontManager,
    resolvedId: number,
    requestedFontWeight: Enum.FontWeight,
    requestedFontStyle: Enum.FontStyle,
    cacheKey: string
): Font?
    local manifestPath = self.rootFolder .. "/" .. resolvedId .. ".json"
    -- fonts only load through the disk cache; without a file API there is just the fallback
    if typeof(fileSystem.isfile) ~= "function" then
        return self.defaultOptions.fallbackFont
    end
    local possibleFontManifest: string? = nil
    local downloadedManifest = false
    if runService:IsStudio() and self._debug then
        log.warn("Font manifest loading is not supported in Studio. Using default font manifest for testing.")
        possibleFontManifest =
            '{"name":"Inter","faces":[{"name":"Thin","weight":100,"style":"normal","assetId":"rbxassetid://12187277209"},{"name":"Extra Light","weight":200,"style":"normal","assetId":"rbxassetid://12187293441"},{"name":"Light","weight":300,"style":"normal","assetId":"rbxassetid://12187268450"},{"name":"Regular","weight":400,"style":"normal","assetId":"rbxassetid://12187266066"},{"name":"Medium","weight":500,"style":"normal","assetId":"rbxassetid://12187336822"},{"name":"Semi Bold","weight":600,"style":"normal","assetId":"rbxassetid://12187254443"},{"name":"Bold","weight":700,"style":"normal","assetId":"rbxassetid://12187275575"},{"name":"Extra Bold","weight":800,"style":"normal","assetId":"rbxassetid://12187267750"},{"name":"Black","weight":900,"style":"normal","assetId":"rbxassetid://12187359223"}]}'
    elseif fileSystem.isfile(manifestPath) then
        local ok, contents = pcall(fileSystem.readfile, manifestPath)
        possibleFontManifest = ok and contents or nil
    else
        -- written below only once it validates, so a bad body never poisons the cache
        possibleFontManifest = self.assetResolver:getAssetContentFromId(resolvedId, false)
        downloadedManifest = possibleFontManifest ~= nil
    end
    local fontManifest: FontManifest? = nil
    if possibleFontManifest then
        local ok, parsedManifest = pcall(jsonDecode, possibleFontManifest)
        if ok and parsedManifest then
            fontManifest = validateManifest(parsedManifest)
        else
            if self._debug then
                log.warn(
                    "Failed to parse font manifest for font id: "
                        .. tostring(resolvedId)
                        .. ". Error: "
                        .. tostring(parsedManifest)
                )
            end
        end
    else
        return self.defaultOptions.fallbackFont
    end
    if not fontManifest then
        if self._debug then
            log.warn("Font manifest is nil for font id: " .. tostring(resolvedId))
        end
        -- a cached manifest that fails validation would fail forever; drop it
        pcall(fileSystem.delfile, manifestPath)
        return self.defaultOptions.fallbackFont
    end
    if downloadedManifest and possibleFontManifest then
        pcall(fileSystem.writefile, manifestPath, possibleFontManifest)
    end
    local fontDirectory = self.rootFolder .. "/" .. fontManifest.name
    local madeAllFontsLocal = true
    -- create folder for the font
    if not pcall(fileSystem.ensureFolder, fontDirectory) then
        return self.defaultOptions.fallbackFont
    end
    -- iterate over each face, caching each to disk like we do images: a face only downloads once,
    -- later sessions reuse the local file and just re-resolve it
    for i, face in ipairs(fontManifest.faces) do
        local fontFacePath = fontDirectory .. "/" .. face.name:gsub(" ", "-") .. ".ttf"
        -- a crash mid-write leaves a truncated face that shadows the real font forever, so
        -- recheck the signature and let a bad file heal the way the manifest does above
        if fileSystem.isfile(fontFacePath) then
            local readOk, existing = pcall(fileSystem.readfile, fontFacePath)
            if not readOk or type(existing) ~= "string" or not isFontBody(existing) then
                pcall(fileSystem.delfile, fontFacePath)
            end
        end
        if not fileSystem.isfile(fontFacePath) then
            local fontFaceId = self.assetResolver:resolve(face.assetId)
            local fontFaceContent = if fontFaceId ~= nil
                then self.assetResolver:getAssetContentFromId(fontFaceId, false)
                else nil
            if not fontFaceContent or not isFontBody(fontFaceContent) then
                madeAllFontsLocal = false
                if self._debug then
                    log.warn(
                        "Font face content is missing or not a font for font id: "
                            .. tostring(resolvedId)
                            .. ", face: "
                            .. face.name
                    )
                end
                continue
            end
            pcall(fileSystem.writefile, fontFacePath, fontFaceContent)
        end
        local ok, uri = pcall(env.getcustomasset, fontFacePath)
        if ok and type(uri) == "string" then
            fontManifest.faces[i].assetId = uri
            if self._debug then
                log.print("Loaded font face for id: " .. tostring(resolvedId) .. ", face: " .. face.name)
            end
        else
            madeAllFontsLocal = false
            if self._debug then
                log.warn("Failed to load font face for id: " .. tostring(resolvedId) .. ", face: " .. face.name)
            end
        end
    end
    -- every face must be local before we hand the font over; falling back to the remote id
    -- here would fetch the asset this whole flow exists to keep off the wire
    if not madeAllFontsLocal then
        return self.defaultOptions.fallbackFont
    end
    local encodedManifest = jsonEncode(fontManifest)
    if not encodedManifest or not pcall(fileSystem.writefile, fontDirectory .. "/manifest.json", encodedManifest) then
        return self.defaultOptions.fallbackFont
    end
    local manifestOk, fontManifestId = pcall(env.getcustomasset, fontDirectory .. "/manifest.json")
    if not manifestOk or not fontManifestId then
        if self._debug then
            log.warn("Failed to load font manifest for id: " .. tostring(resolvedId))
        end
        return self.defaultOptions.fallbackFont
    end
    -- load the font using the manifest
    local ok, loadedFont = pcall(Font.new, fontManifestId :: any, requestedFontWeight, requestedFontStyle)
    if not ok or not loadedFont then
        if self._debug then
            log.warn("Failed to load font for id: " .. tostring(resolvedId))
        end
        return self.defaultOptions.fallbackFont
    end
    -- write the font manifest to the disk
    local fontCache = self.fontCache
    if fontCache then
        fontCache[resolvedId] = {
            customId = fontManifestId,
            manifest = fontManifest,
            loadedFromDisk = true,
            variants = {
                [cacheKey] = loadedFont,
            },
        }
        if self._debug then
            log.print("Cached font for id: " .. tostring(resolvedId))
        end
    end
    return loadedFont
end
function fontManager.loadFont(
    self: FontManager,
    id: (number | string)?,
    fontWeight: Enum.FontWeight?,
    fontStyle: Enum.FontStyle?,
    saveToDisk: boolean?,
    skipCache: boolean?
): Font?
    if saveToDisk == nil then
        saveToDisk = self.defaultOptions.saveToDisk
    end
    if skipCache == nil then
        skipCache = self.defaultOptions.skipCache
    end
    local requestedFontWeight = fontWeight or Enum.FontWeight.Regular
    local requestedFontStyle = fontStyle or Enum.FontStyle.Normal
    local cacheKey = variantKey(requestedFontWeight, requestedFontStyle)
    local rawId = self.assetResolver:resolve(id)
    local resolvedId = resolveId(rawId)
    if not resolvedId then
        log.warn("Invalid font id: " .. tostring(id))
        return self.defaultOptions.fallbackFont
    end
    -- if the font is already cached, return it
    local fontCache = self.fontCache
    if fontCache and not skipCache then
        local cachedFont = fontCache[resolvedId]
        if cachedFont then
            local cachedVariant = cachedFont.variants and cachedFont.variants[cacheKey]
            if cachedVariant then
                if self._debug then
                    log.print("Loaded font from cache for id: " .. tostring(resolvedId))
                end
                return cachedVariant
            end
            local ok, loadedFont = pcall(Font.new, cachedFont.customId :: any, requestedFontWeight, requestedFontStyle)
            if ok and loadedFont then
                cachedFont.variants = cachedFont.variants or {}
                cachedFont.variants[cacheKey] = loadedFont
                if self._debug then
                    log.print("Loaded font variant from cache for id: " .. tostring(resolvedId))
                end
                return loadedFont
            else
                if self._debug then
                    log.warn("Failed to load font from cache for id: " .. tostring(resolvedId))
                end
                fontCache[resolvedId] = nil
                return self.defaultOptions.fallbackFont
            end
        end
    end
    -- if saveToDisk is false, we cannot load the font from disk, so we return the default font
    if not saveToDisk then
        if self._debug then
            log.warn("Font loading without saving to disk can be detected by Anti-cheats.")
        end
        return self.defaultOptions.fallbackFont
    end
    -- concurrent loads of the same variant share one pipeline instead of downloading twice
    local pendingLoads = self._pendingLoads
    local pendingKey = tostring(resolvedId) .. "|" .. cacheKey
    local waiting = pendingLoads[pendingKey]
    if waiting then
        table.insert(waiting, coroutine.running())
        return coroutine.yield()
    end
    pendingLoads[pendingKey] = {}
    local ok, result = pcall(fetchFont, self, resolvedId, requestedFontWeight, requestedFontStyle, cacheKey)
    local loadedFont = if ok then result else self.defaultOptions.fallbackFont
    -- hand every waiter the same result, and always clear the entry so a failure
    -- doesnt strand later callers. plain resume, since not every runtime's
    -- task.spawn can take a thread
    waiting = pendingLoads[pendingKey]
    pendingLoads[pendingKey] = nil
    if waiting then
        for _, thread in waiting do
            coroutine.resume(thread, loadedFont)
        end
    end
    return loadedFont
end
function fontManager.resolve(self: FontManager, id: number | string): Font?
    local resolvedId = resolveId(id)
    if not resolvedId then
        return nil
    end
    local fontCache = self.fontCache
    if fontCache then
        local cached = fontCache[resolvedId]
        if cached then
            if self._debug then
                log.print("Resolved font for id: " .. tostring(resolvedId))
            end
            for _, font in pairs(cached.variants or {}) do
                return font
            end
        end
    end
    return nil
end
function fontManager.getFontFromId(self: FontManager, id: number | string): Font?
    return self:resolve(id)
end
return fontManager
end
__ensureNode("Rayfield/utility/functions")
__factories["Rayfield/utility/functions"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local functions = {}
local textMetrics = require(script.Parent.textMetrics)
local colors = require(script.Parent.colors)
local flags = require(script.Parent.flagNames)
functions.textWidth = textMetrics.textWidth
functions.textHeight = textMetrics.textHeight
functions.deriveFlagFromName = flags.deriveFlagFromName
functions.contrastColor = colors.contrastColor
functions.toColorSequence = colors.toColorSequence
functions.contrastText = colors.contrastText
return functions
end
__ensureNode("Rayfield/utility/heartbeat")
__factories["Rayfield/utility/heartbeat"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Sentivel heartbeats, driven by a window. A heartbeat monitor stays green while pings keep
-- arriving. The window pings once when it opens and again every few minutes while it's up, so
-- the monitor reads "someone is running this script right now". Unloading stops it.
--
-- Everything here is best-effort. Pings run off the calling thread, never throw, and never hold
-- up the script. Two things do warn, because each would otherwise sit silent while the monitor
-- reads it as an outage: a link that isn't a Sentivel heartbeat, and a token Sentivel says it
-- doesn't know. Like all of Rayfield's output, those warnings are silenced under secure mode.
local network = require(script.Parent.network)
local log = require(script.Parent.log)
local runtime = require(script.Parent.runtime)
local heartbeat = {}
-- Seconds between pings while the window is up. A monitor set to 5 minutes with a little grace
-- stays green for as long as anyone has the script open. Slower would force every developer onto
-- long intervals; faster only costs requests, since one ping per interval is all a monitor needs.
heartbeat.period = 300
-- Consecutive 404s before the loop gives up. Sentivel answers 404 for a token it doesn't know,
-- which never recovers, but one stray 404 from a bad deploy shouldn't silence every session.
heartbeat.giveUpAfter = 3
-- the loop that currently owns each ping URL. a newer window on the same link takes it over and
-- the older loop retires when it next wakes, so the link is never pinged twice over, and a
-- window rebuilt straight after an unload isn't turned away by a loop that's still asleep
local owners: { [string]: {} } = {}
-- what a pinging window needs from the outside world. the live one is built per start; specs
-- pass a fake. `get` returns the HTTP status when the transport can see it, nil when it can't
export type Environment = {
    isStudio: boolean,
    get: ((url: string) -> number?)?,
    spawn: (callback: () -> ()) -> (),
    wait: (seconds: number) -> (),
}
-- always www: the bare domain answers with a redirect, which is one more round trip per ping
heartbeat.base = "https://www.sentivel.com/api/heartbeat/"
local HOSTS = { ["sentivel.com"] = true, ["www.sentivel.com"] = true }
-- tokens are hex. the bounds are loose so a future token format still passes; a monitor id (a
-- UUID, so it has dashes) falls outside them and gets told what to paste instead
local function validToken(token: string): boolean
    return #token >= 32 and #token <= 128 and string.match(token, "^%x+$") ~= nil
end
-- A full ping URL or its bare token, to the canonical URL. Returns nil and the reason when the
-- target is not a Sentivel heartbeat, worded for the developer who passed it.
function heartbeat.resolve(target: any): (string?, string?)
    if type(target) ~= "string" then
        return nil, `heartbeat takes your Sentivel ping URL or token as a string, got {typeof(target)}`
    end
    -- a real link is under 100 characters; this keeps the trim below cheap on anything absurd
    if #target > 512 then
        return nil, "heartbeat is far too long to be a Sentivel ping URL. Copy the ping URL and try again"
    end
    -- a copy out of Discord or a browser can drag along no-break and zero-width spaces, which %s
    -- doesn't cover
    local cleaned = string.gsub(string.gsub(target, "\194\160", " "), "\226\128\139", "")
    cleaned = string.gsub(cleaned, "\239\187\191", "")
    local trimmed = string.match(cleaned, "^%s*(.-)%s*$") :: string
    if trimmed == "" then
        return nil, "heartbeat is empty. Paste the ping URL from your Sentivel heartbeat monitor"
    end
    -- a link pasted without its scheme is still a link
    if not string.find(trimmed, "://", 1, true) and string.find(trimmed, "/", 1, true) then
        trimmed = "https://" .. trimmed
    end
    local token = trimmed
    if string.find(trimmed, "://", 1, true) then
        -- host first, on its own, so a Sentivel link that is merely the wrong page is told that
        -- rather than being told it isn't Sentivel
        local host, rest = string.match(trimmed, "^[Hh][Tt][Tt][Pp][Ss]?://([^/?#]+)(.*)$")
        -- the default port and a fully qualified trailing dot name the same host
        local bare = if host then string.gsub(string.gsub(string.lower(host), ":443$", ""), "%.$", "") else nil
        if not bare or not HOSTS[bare] then
            return nil, "heartbeat only pings Sentivel. Use the ping URL from your heartbeat monitor"
        end
        local found = string.match(rest :: string, "^/api/heartbeat/([^/?#]+)/?$")
        if not found then
            return nil,
                "That Sentivel link isn't a heartbeat ping URL. It should look like " .. heartbeat.base .. "<token>"
        end
        token = found
    end
    if not validToken(token) then
        if string.match(token, "^%x+%-%x+%-%x+%-%x+%-%x+$") then
            return nil, "That looks like a monitor ID. heartbeat needs the monitor's ping URL, not its ID"
        end
        return nil, "That doesn't look like a Sentivel heartbeat token. Copy the whole ping URL and try again"
    end
    -- Sentivel issues lowercase tokens and matches them exactly, so an uppercased one would 404
    return heartbeat.base .. string.lower(token), nil
end
-- The executor's HTTP request function first, the same one asset downloads use, since it hands
-- back the status code. Then HttpGet, which every executor has in some form. It throws on a
-- failed request instead, so a 404 is read out of its error. nil when there is no way to send.
function heartbeat.transport(env: any?, dataModel: any?): ((url: string) -> number?)?
    local requestFn = network.getRequestFn(env)
    if requestFn then
        return function(url: string): number?
            local response = requestFn({ Url = url, Method = "GET" })
            -- some executors hand the status back as a string
            return if type(response) == "table" then tonumber(response.StatusCode) else nil
        end
    end
    local target = dataModel or game
    local found, httpGet = pcall(function()
        return target.HttpGet
    end)
    if found and type(httpGet) == "function" then
        return function(url: string): number?
            -- called as a method: some executors only route HttpGet through __namecall
            local ok, err = pcall(function()
                return target:HttpGet(url)
            end)
            if not ok and string.find(tostring(err), "404", 1, true) then
                return 404
            end
            return nil
        end
    end
    return nil
end
local function liveEnvironment(): Environment
    local isStudio = runtime.runService:IsStudio()
    return {
        isStudio = isStudio,
        get = if isStudio then nil else heartbeat.transport(),
        -- deferred rather than spawned: spawning runs the first ping right away, and a request
        -- that blocks without yielding would hold CreateWindow up for a whole round trip
        spawn = function(callback)
            task.defer(callback)
        end,
        wait = function(seconds)
            task.wait(seconds)
        end,
    }
end
-- Ping `target` now and every `heartbeat.period` seconds after, for as long as `alive` says so.
-- Returns true when the loop started, false when the link was bad or there is nowhere to send
-- (Studio, or no HTTP at all). A bad link warns; Studio stays quiet, since playtests aren't runs.
function heartbeat.start(target: any, alive: () -> boolean, environment: Environment?): boolean
    local url, reason = heartbeat.resolve(target)
    if not url then
        log.warn(`Rayfield: {reason}.`)
        return false
    end
    local env = environment or liveEnvironment()
    if env.isStudio then
        return false
    end
    local get = env.get
    if not get then
        log.warn("Rayfield: heartbeat couldn't find an HTTP function in this executor, so no pings will be sent.")
        return false
    end
    local send = get :: (url: string) -> number?
    local resolved = url :: string
    local owner = {}
    owners[resolved] = owner
    env.spawn(function()
        local notFound = 0
        while owners[resolved] == owner and alive() do
            local ok, status = pcall(send, resolved)
            -- a 404 is Sentivel saying the token names no heartbeat (deleted, rotated, or mistyped
            -- into another valid-looking one). once it keeps saying so, stop asking
            notFound = if ok and status == 404 then notFound + 1 else 0
            if notFound >= heartbeat.giveUpAfter then
                log.warn(
                    "Rayfield: Sentivel doesn't recognise this heartbeat, so pings have stopped. Check the ping URL."
                )
                break
            end
            env.wait(heartbeat.period)
        end
        if owners[resolved] == owner then
            owners[resolved] = nil
        end
    end)
    return true
end
return heartbeat
end
__ensureNode("Rayfield/utility/iconCatalog")
__factories["Rayfield/utility/iconCatalog"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local catalog = {}
local providers: { [string]: string } = { l = "lucide", p = "phosphor", t = "tabler", f = "fluent" }
local codes: { [string]: string } = { lucide = "l", phosphor = "p", ph = "p", tabler = "t", fluent = "f" }
local order = { "l", "p", "t", "f" }
local aliases: { [string]: string } = {
    discord = "brand-discord",
    github = "brand-github",
    youtube = "brand-youtube",
    twitter = "brand-twitter",
    instagram = "brand-instagram",
    facebook = "brand-facebook",
    tiktok = "brand-tiktok",
    twitch = "brand-twitch",
    spotify = "brand-spotify",
}
type Loader = (string) -> string?
function catalog.isProvider(name: string): boolean
    return codes[name] ~= nil
end
function catalog.normalize(name: string): string
    local spaced = name:gsub("(%l)(%u)", "%1-%2"):gsub("(%u)(%u%l)", "%1-%2")
    return (spaced:lower():gsub("[ _%-]+", "-"):gsub("^%-", ""):gsub("%-$", ""))
end
-- One insertion, deletion, substitution or adjacent transposition.
local function near(a: string, b: string): boolean
    if math.abs(#a - #b) > 1 then
        return false
    end
    if #a > #b then
        a, b = b, a
    end
    local i = 1
    while i <= #a and a:byte(i) == b:byte(i) do
        i += 1
    end
    if #a ~= #b then
        return a:sub(i) == b:sub(i + 1)
    end
    return a:sub(i + 1) == b:sub(i + 1)
        or (a:byte(i) == b:byte(i + 1) and a:byte(i + 1) == b:byte(i) and a:sub(i + 2) == b:sub(i + 2))
end
local function exact(index: string, code: string?, name: string): string?
    if code then
        return if index:find("\n" .. code .. name .. "\n", 1, true) then providers[code] .. "/" .. name else nil
    end
    for _, id in order do
        if index:find("\n" .. id .. name .. "\n", 1, true) then
            return providers[id] .. "/" .. name
        end
    end
    return nil
end
-- The first letter selects one small index. Exact lookups scan the raw bytes
-- without allocating a Lua table for each of the 40,000 names.
function catalog.find(provider: string, name: string, load: Loader): string?
    local code = codes[provider]
    if provider ~= "" and not code then
        return nil
    end
    if not name:match("^[a-z0-9][a-z0-9%-]*$") or #name > 72 then
        return nil
    end
    local index = load(name:sub(1, 1))
    if not index then
        return nil
    end
    local match = exact(index, code, name)
    if match then
        return match
    end
    if not code or code == "t" then
        local alias = aliases[name]
        if alias then
            local brands = load("b")
            return if brands then exact(brands, "t", alias) else nil
        end
    end
    if not code or code == "f" then
        local base, style = name:match("^(.*)%-(%a+)$")
        if style ~= "filled" and style ~= "regular" and style ~= "light" then
            base, style = name, "regular"
        end
        for _, size in { "20", "24", "16", "32", "28", "48", "12", "10" } do
            local fluent = exact(index, "f", (base :: string) .. "-" .. size .. "-" .. (style :: string))
            if fluent then
                return fluent
            end
        end
    end
    local key = name:gsub("%-", "")
    local candidate, spelling = nil, nil
    local ambiguous = false
    for _, length in { #key, #key - 1, #key + 1 } do
        local _, first = index:find("\n#" .. length .. "\n", 1, true)
        if not first then
            continue
        end
        local last = index:find("#", first + 1, true) or (#index + 1)
        for id, icon in index:sub(first, last - 1):gmatch("\n([lptf])([a-z0-9%-]+)") do
            if not id or not icon or (code and code ~= id) then
                continue
            end
            local compact = icon:gsub("%-", "")
            if compact == key then
                return providers[id] .. "/" .. icon
            end
            if #key >= 4 and near(compact, key) then
                if not candidate then
                    candidate, spelling = providers[id] .. "/" .. icon, compact
                elseif compact ~= spelling then
                    ambiguous = true
                end
            end
        end
        if #key < 4 or ambiguous then
            break
        end
    end
    return if ambiguous then nil else candidate
end
return catalog
end
__ensureNode("Rayfield/utility/image")
__factories["Rayfield/utility/image"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local imageCache = require(script.Parent.imageCache)
local variables = require(script.Parent.variables)
type AvatarCallback = imageCache.AvatarCallback
type PreloadCallback = imageCache.PreloadCallback
local constants = require(script.Parent.constants)
local catalog = require(script.Parent.iconCatalog)
local image = {}
type Pack = { [string]: string }
local builtins: Pack = {}
for name, id in constants.icons do
    builtins[name :: string] = tostring(id) .. ".png"
end
local packs: { [string]: Pack } = { rayfield = builtins }
-- Registered providers use local PNGs and never replace a built-in pack.
function image.registerIcons(provider: string, icons: Pack)
    provider = provider:lower()
    assert(
        provider:match("^[%w_%-]+$") and provider ~= "rayfield" and not catalog.isProvider(provider),
        "Invalid or reserved icon provider"
    )
    local pack: Pack = {}
    for name, value in icons do
        assert(type(name) == "string" and name:match("^[%w_%-]+$"), "Invalid icon name")
        assert(
            type(value) == "string" and value:match("^[%w_%-][%w_%.%-/ ]*%.png$") and not value:find("..", 1, true),
            "Expected a relative PNG path"
        )
        pack[name] = value
    end
    packs[provider] = pack
end
local function named(value: unknown): (string?, string?)
    if type(value) ~= "string" or #value > 120 or value == "" then
        return nil, nil
    end
    local provider, name = value:match("^%s*([%w_%-]+):%s*([%w_%- ]+)%s*$")
    if provider and name then
        provider = provider:lower()
        local pack = packs[provider]
        if pack then
            return provider, pack[name]
        end
        if not catalog.isProvider(provider) then
            return provider, nil
        end
    elseif value:match("^[%w_%- ]+$") and not tonumber(value) then
        provider, name = "", value
    else
        return nil, nil
    end
    return provider, catalog.normalize(name :: string)
end
local function resolveNamed(provider: string, file: string): string?
    if provider == "" or catalog.isProvider(provider) then
        return imageCache.provider(provider, file)
    end
    return imageCache.named(file, provider == "rayfield")
end
type Requests = { [string]: string }
local requests: { [Instance]: Requests } = setmetatable({}, { __mode = "k" }) :: any
image.rewrites = imageCache.rewrites
image.onBlock = nil :: ((unknown) -> ())?
-- images that resolve blank in secure mode (their icon isnt cached yet) register here, so the real
-- texture can be dropped in once the background download lands instead of leaving a blank. keyed by
-- instance so re-assigning the same icon cant stack up, and weakly so a destroyed one isnt pinned
type PendingProperties = { [string]: boolean }
image.pending = {} :: { [number]: { [Instance]: PendingProperties } }
-- once preload settles nothing else will ever land, so theres nothing left worth tracking
local settled = false
local imageProperties: { [string]: boolean } = {
    Image = true,
    HoverImage = true,
    PressedImage = true,
}
local function idOf(value: unknown): number?
    if type(value) == "number" then
        return value
    elseif type(value) == "string" then
        return tonumber(string.match(value, "^rbxassetid://(%d+)$"))
    end
    return nil
end
local function blocked(value: unknown): string
    if image.onBlock then
        image.onBlock(value)
    end
    return ""
end
function image.preload(onSettled: PreloadCallback?): (boolean, number)
    settled = false
    return imageCache.preload(function(failed)
        -- everything that cached has already rebound through onCached, and everything else never
        -- will, so drop whats left and stop tracking rather than growing all session
        settled = true
        table.clear(image.pending)
        if onSettled then
            onSettled(failed)
        end
    end)
end
function image.avatar(userId: number, onReady: AvatarCallback?): string
    if not variables.secureMode then
        return `rbxthumb://type=AvatarHeadShot&id={userId}&w=48&h=48`
    end
    return imageCache.avatar(userId, onReady)
end
function image.assign(instance: Instance, property: string, value: unknown)
    local target = instance :: any
    if not imageProperties[property] then
        target[property] = value
        return
    end
    local pending = requests[instance]
    if pending then
        pending[property] = nil
    end
    -- A late download must never replace a newer assignment, including a cleared icon.
    if not settled then
        for _, waiting in image.pending do
            local properties = waiting[instance]
            if properties then
                properties[property] = nil
            end
        end
    end
    local provider, file = named(value)
    if provider then
        target[property] = ""
        if not file or type(getfenv().getcustomasset) ~= "function" then
            return
        end
        local active: Requests = pending or {}
        requests[instance] = active
        active[property] = value :: string
        task.spawn(function()
            if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
                pcall(function()
                    if getthreadidentity() < 8 then
                        setthreadidentity(8)
                    end
                end)
            end
            local uri = resolveNamed(provider, file)
            if active[property] == value then
                active[property] = nil
                if uri and uri ~= "" then
                    target[property] = uri
                    if target:IsA("ImageLabel") or target:IsA("ImageButton") then
                        target.Visible = true
                    end
                elseif target:IsA("ImageLabel") then
                    -- Hide dead placeholder slot when local PNGs cannot be published (e.g. executor limit)
                    target.Visible = false
                end
            end
        end)
        return
    end
    target[property] = image.resolve(value)
    -- in secure mode an un-cached icon resolves blank; remember it so it appears once cached
    if variables.secureMode and not settled then
        local id = idOf(value)
        if id and not image.rewrites[id] then
            local waiting = image.pending[id]
            if not waiting then
                waiting = setmetatable({}, { __mode = "k" }) :: any
                image.pending[id] = waiting
            end
            local properties = waiting[instance]
            if not properties then
                properties = {}
                waiting[instance] = properties
            end
            properties[property] = true
        end
    end
end
-- imageCache calls this when a background icon download lands: drop the real texture into every
-- instance that resolved blank waiting for it
imageCache.onCached = function(id: number)
    if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        pcall(function()
            if getthreadidentity() < 8 then
                setthreadidentity(8)
            end
        end)
    end
    local waiting = image.pending[id]
    if not waiting then
        return
    end
    local uri = image.rewrites[id]
    if uri then
        for instance, properties in waiting do
            if instance.Parent then
                local target = instance :: any
                for property in properties do
                    target[property] = uri
                end
            end
        end
    end
    image.pending[id] = nil
end
function image.resolve(value: unknown): string
    local provider, file = named(value)
    if provider then
        if not file then
            return ""
        end
        return resolveNamed(provider, file) or ""
    end
    if value == nil or value == 0 or value == "" then
        return ""
    end
    if type(value) == "string" then
        if string.sub(value, 1, 11) == "rbxasset://" then
            return value
        end
        if string.sub(value, 1, 11) == "rbxthumb://" then
            return if variables.secureMode then blocked(value) else value
        end
    end
    local id: number? = nil
    if type(value) == "number" then
        id = value
    elseif type(value) == "string" then
        id = tonumber(string.match(value, "^rbxassetid://(%d+)$"))
    end
    local rewrite = if id then image.rewrites[id] else nil
    if rewrite then
        return rewrite
    end
    if variables.secureMode then
        return blocked(value)
    end
    if type(value) == "number" then
        return "rbxassetid://" .. value
    end
    if type(value) == "string" then
        return value
    end
    return blocked(value)
end
return image
end
__ensureNode("Rayfield/utility/imageCache")
__factories["Rayfield/utility/imageCache"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local filesystem = require(script.Parent.filesystem)
local path = require(script.Parent.path)
local variables = require(script.Parent.variables)
local constants = require(script.Parent.constants)
export type RewriteMap = { [number]: string }
export type CacheSettledCallback = (failed: number) -> ()
export type PreloadCallback = CacheSettledCallback
export type AvatarCallback = (uri: string) -> ()
export type OnCachedCallback = (id: number) -> ()
export type ThumbnailEntry = {
    state: string?,
    imageUrl: string?,
}
export type ThumbnailResponse = {
    data: { ThumbnailEntry }?,
}
local imageCache = {}
local cacheRoot = variables.fileSystemManager:getRootFolder()
local cacheFolder = variables.fileSystemManager:getAssetsFolder()
local assetResolver = variables.assetResolver
-- raw host, not the /blob/ page: that 302s and executors that dont follow redirects
-- would cache the redirect body instead of the png
local assetBase = "https://raw.githubusercontent.com/SiriusSoftwareLtd/rayfield-gen2/main/assets/"
-- Pin the named pack so preview builds can load the same files as releases.
local namedBase =
    "https://raw.githubusercontent.com/SiriusSoftwareLtd/rayfield-gen2/58eb42c957a34cdf9357f2a7a26fb5467762a531/assets/"
local headshotPx = 48
local thumbEndpoint =
    "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=%dx%d&format=Png&isCircular=false"
local manifest: { [number]: string } = {}
for _, id in constants.icons do
    local iconId = id :: number
    manifest[iconId] = assetBase .. tostring(iconId) .. ".png"
end
local manifestSize = 0
for _ in manifest do
    manifestSize += 1
end
imageCache.rewrites = {} :: RewriteMap
imageCache.onCached = nil :: OnCachedCallback? -- image sets this to rebind blank instances when a background download lands
local pngMagic = "\137PNG\r\n\26\n"
local function cacheFile(filePath: string, url: string): string?
    -- no custom assets or no file API means nothing can be cached at all
    if type(getfenv().getcustomasset) ~= "function" or typeof(filesystem.isfile) ~= "function" then
        return nil
    end
    if not filesystem.isfile(filePath) then
        pcall(filesystem.ensureFolder, cacheRoot)
        pcall(filesystem.ensureFolder, cacheFolder)
        -- A rejected response may still be in the resolver cache. Retry from the source.
        local body = assetResolver:getAssetContentFromUrl(url, filePath, true)
        -- never write a non-png body (error page, redirect html) to disk; a poisoned
        -- cache file would shadow the real asset on every later session
        if not body or string.sub(body, 1, 8) ~= pngMagic then
            return nil
        end
        if not pcall(filesystem.writefile, filePath, body) then
            return nil
        end
    end
    local ok, uri = pcall(getfenv().getcustomasset, filePath)
    return if ok and type(uri) == "string" then uri else nil
end
-- The catalogue and the PNGs are pinned together. A new revision gets its own
-- cache namespace, so an older index can never select files from a newer pack.
local revision = "36050844b99dc1a05cb788685dd700d3c771385e"
local base = "https://raw.githubusercontent.com/SiriusSoftwareLtd/rayfield-gen2/" .. revision .. "/"
local prefix = "icons-" .. revision:sub(1, 10) .. "-"
local catalog = require(script.Parent.iconCatalog)
local pending: { [string]: { thread } } = {}
local ready: { [string]: string } = {}
-- Share the whole operation, including the disk write and getcustomasset call.
local function once(key: string, resolve: () -> string?): string?
    if ready[key] then
        return ready[key]
    end
    local waiting = pending[key]
    if waiting then
        table.insert(waiting, coroutine.running())
        return coroutine.yield()
    end
    local queue: { thread } = {}
    pending[key] = queue
    local ok, result = pcall(resolve)
    local value = if ok and type(result) == "string" and result ~= "" then result else nil
    if value then
        ready[key] = value
    end
    pending[key] = nil
    for _, caller in queue do
        coroutine.resume(caller, value)
    end
    return value
end
local function validIndex(body: unknown, initial: string): boolean
    if type(body) ~= "string" or #body > 200000 then
        return false
    end
    local _, offset, size = body:find("^RF2 " .. initial .. " (%d+)\n")
    return offset ~= nil and size ~= nil and tonumber(size) == #body - offset and body:sub(-1) == "\n"
end
local function loadIndex(initial: string): string?
    if not initial:match("^[a-z123]$") then
        return nil
    end
    return once("index:" .. initial, function()
        local file = path.join(cacheFolder, prefix .. initial .. ".txt")
        if filesystem.isfile(file) then
            local ok, data = pcall(filesystem.readfile, file)
            if ok and validIndex(data, initial) then
                return data
            end
        end
        local data = assetResolver:getAssetContentFromUrl(base .. "index/" .. initial .. ".txt", nil, false)
        if not data or not validIndex(data, initial) then
            return nil
        end
        pcall(filesystem.ensureFolder, cacheRoot)
        pcall(filesystem.ensureFolder, cacheFolder)
        pcall(filesystem.writefile, file, data)
        return data
    end)
end
function imageCache.provider(provider: string, name: string): string?
    if type(getfenv().getcustomasset) ~= "function" or typeof(filesystem.isfile) ~= "function" then
        return nil
    end
    return once("query:" .. provider .. ":" .. name, function()
        local found = catalog.find(provider, name, loadIndex)
        if not found then
            return nil
        end
        local pack, icon = found:match("^([a-z]+)/([a-z0-9%-]+)$")
        if not pack or not icon then
            return nil
        end
        local file = path.join(cacheFolder, prefix .. pack .. "-" .. icon .. ".png")
        return once(file, function()
            return cacheFile(file, base .. "assets/" .. pack .. "/" .. icon:sub(1, 1) .. "/i-" .. icon .. ".png")
        end)
    end)
end
-- Both hosted and local named icons require getcustomasset in every mode.
local namedUris: { [string]: string } = {}
function imageCache.named(file: string, builtin: boolean): string?
    local getAsset = getfenv().getcustomasset
    if type(getAsset) ~= "function" then
        return nil
    end
    local location = if builtin then path.join(cacheFolder, file) else file
    if namedUris[location] then
        return namedUris[location]
    end
    local ok, uri = pcall(function()
        if builtin then
            return cacheFile(location, namedBase .. file)
        end
        return getAsset(location)
    end)
    if ok and type(uri) == "string" and uri ~= "" then
        namedUris[location] = uri
        return uri
    end
    return nil
end
local function avatarPath(userId: number): string
    return path.join(cacheFolder, "avatar_" .. tostring(userId) .. ".png")
end
local function decodeThumbnailUrl(body: string): string?
    local decodeOk, parsed = pcall(function()
        return variables.httpService:JSONDecode(body)
    end)
    if not decodeOk or type(parsed) ~= "table" then
        return nil
    end
    local data = (parsed :: ThumbnailResponse).data
    if type(data) ~= "table" then
        return nil
    end
    local entry = data[1]
    if type(entry) ~= "table" then
        return nil
    end
    local thumbnail = entry :: ThumbnailEntry
    if thumbnail.state == "Completed" and type(thumbnail.imageUrl) == "string" then
        return thumbnail.imageUrl
    end
    return nil
end
local function fetchAvatar(userId: number): string?
    local cdnUrl: string? = nil
    for attempt = 1, 4 do
        -- retries must bypass the session cache or a cached "Pending" response wins forever
        local body = assetResolver:getAssetContentFromUrl(
            string.format(thumbEndpoint, userId, headshotPx, headshotPx),
            "avatar:" .. tostring(userId),
            attempt > 1
        )
        if body then
            local imageUrl = decodeThumbnailUrl(body)
            if imageUrl then
                cdnUrl = imageUrl
                break
            end
        end
        if attempt < 4 then
            task.wait(0.3)
        end
    end
    if not cdnUrl then
        return nil
    end
    return cacheFile(avatarPath(userId), cdnUrl)
end
-- one fetch pipeline per user, and a miss is remembered for the session so the same
-- broken avatar doesnt re-burn the retry loop on every call
local pendingAvatars: { [number]: { AvatarCallback } } = {}
local failedAvatars: { [number]: boolean } = {}
-- onSettled(failed) fires once every background download has finished, with the count that never
-- cached (a genuine failure), so callers can surface it without spamming per-icon.
function imageCache.preload(onSettled: PreloadCallback?): (boolean, number)
    local env = getfenv()
    if type(env.getcustomasset) ~= "function" or typeof(filesystem.isfile) ~= "function" then
        if onSettled then
            -- defer so a caller that assigns state right after calling preload still sees this
            task.defer(onSettled, manifestSize)
        end
        return false, manifestSize
    end
    local rewrites = imageCache.rewrites
    table.clear(rewrites) -- drop stale entries before remapping (no-op on the fixed built-in manifest)
    local function settle()
        if not onSettled then
            return
        end
        local failed = 0
        for id in manifest do
            if not rewrites[id] then
                failed += 1
            end
        end
        onSettled(failed)
    end
    local pending, missing = 0, 0
    local spawning = true -- keep a synchronously-finishing download from settling mid-loop
    for id, url in manifest do
        local filePath = path.join(cacheFolder, tostring(id) .. ".png")
        local uri: string? = nil
        if filesystem.isfile(filePath) then
            local ok, res = pcall(env.getcustomasset, filePath)
            uri = if ok and type(res) == "string" then res else nil
        end
        if uri then
            -- already on disk from a past session: use it right away
            rewrites[id] = uri
        else
            -- not cached yet: fetch it in the background and swap it in once it lands
            missing += 1
            pending += 1
            task.spawn(function()
                local cached = cacheFile(filePath, url)
                if cached then
                    rewrites[id] = cached
                    if imageCache.onCached then
                        -- a throw in here would strand the counter and settle would never fire
                        pcall(imageCache.onCached, id)
                    end
                end
                pending -= 1
                if pending == 0 and not spawning then
                    settle()
                end
            end)
        end
    end
    spawning = false
    if pending == 0 then
        settle()
    end
    return missing == 0, missing
end
function imageCache.avatar(userId: unknown, onReady: AvatarCallback?): string
    if type(userId) ~= "number" then
        return ""
    end
    -- no file API means no local avatar cache; secure mode just goes without the headshot
    if typeof(filesystem.isfile) ~= "function" then
        return ""
    end
    local filePath = avatarPath(userId)
    if filesystem.isfile(filePath) then
        local ok, uri = pcall(getfenv().getcustomasset, filePath)
        if ok and type(uri) == "string" then
            return uri
        end
    end
    -- this user already failed this session; dont spend another retry loop on them
    if failedAvatars[userId] then
        return ""
    end
    -- a fetch already in flight for this user takes our callback along instead of
    -- racing a duplicate pipeline
    local waiting = pendingAvatars[userId]
    if waiting then
        if onReady then
            table.insert(waiting, onReady)
        end
        return ""
    end
    if onReady then
        pendingAvatars[userId] = { onReady }
        task.spawn(function()
            local uri = fetchAvatar(userId)
            local callbacks = pendingAvatars[userId]
            pendingAvatars[userId] = nil
            if not uri then
                failedAvatars[userId] = true
                return
            end
            if callbacks then
                for _, callback in callbacks do
                    -- one bad callback must not starve the rest
                    pcall(callback, uri)
                end
            end
        end)
    end
    return ""
end
return imageCache
end
__ensureNode("Rayfield/utility/layouts")
__factories["Rayfield/utility/layouts"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Where a window puts its tab selector, and every measurement that follows from it.
-- "top" is the horizontal pill strip under the topbar. "sidebar" is a vertical rail down the
-- left with the content in its own card. Anything that needs one of these numbers reads it
-- from here, so the two layouts cant drift apart in a stray offset somewhere.
local layouts = {}
-- The same bar in both layouts: title and subtitle left, actions right.
local topbarHeight = 64
-- The strip hangs a pixel into the topbar's base, and the content starts a small gap below it.
local tabStripTop = topbarHeight - 1
local tabStripHeight = 38
local tabStripGap = 3
export type Mode = "top" | "sidebar"
export type Layout = {
    mode: Mode,
    -- Everything above the content area. The elements frame is sized (1, -chromeHeight).
    topbarHeight: number,
    chromeHeight: number,
    -- Which way the pages slide as you change tab: across for a strip, up and down for a rail,
    -- so the movement always answers the selector.
    pageDirection: Enum.FillDirection,
    -- Bottom fade over the content: elements dissolve into the window as they scroll out.
    -- fadeCorners nil means the whole shape is rounded; a list rounds only those corners.
    fadeSize: UDim2,
    fadeTransparency: NumberSequence,
    fadeCorners: { string }?,
    -- top only
    tabStripTop: number?,
    tabStripHeight: number?,
    -- sidebar only
    railWidth: number?,
    railCollapsedWidth: number?,
    railCollapseBelow: number?,
    rowHeight: number?,
    rowCornerRadius: number?,
    rowSpacing: number?,
    railPadding: number?,
    rowInset: number?,
    rowPadding: number?,
    rowContentSpacing: number?,
    rowIconSize: number?,
    footerHeight: number?,
    avatarSize: number?,
    cardTransparency: number?,
    cardStrokeRotation: number?,
    cardStrokeTransparency: NumberSequence?,
    cardCorners: { string }?,
}
layouts.top = {
    mode = "top" :: Mode,
    topbarHeight = topbarHeight,
    chromeHeight = tabStripTop + tabStripHeight + tabStripGap,
    tabStripTop = tabStripTop,
    tabStripHeight = tabStripHeight,
    pageDirection = Enum.FillDirection.Horizontal,
    -- the negative scale keeps the fade a touch shorter on a tall window, so it stays a hint
    -- of a fade rather than swallowing the last row
    fadeSize = UDim2.new(1, 0, -0.093, 100),
    fadeTransparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.4414, 0),
        NumberSequenceKeypoint.new(0.7007, 0.631),
        NumberSequenceKeypoint.new(1, 1),
    }),
} :: Layout
layouts.sidebar = {
    mode = "sidebar" :: Mode,
    topbarHeight = topbarHeight,
    chromeHeight = topbarHeight,
    -- offset, not scale: element rows want a stable width, so a narrower window takes it out
    -- of the rail rather than shaving both sides proportionally.
    railWidth = 208,
    -- under railCollapseBelow the rail drops its titles and becomes an icon rail, which is the
    -- difference between a usable content card and an unusable one on a phone.
    railCollapsedWidth = 64,
    railCollapseBelow = 589,
    rowHeight = 38,
    rowCornerRadius = 14,
    rowSpacing = 4,
    -- clears the selected row's glow, which reaches about this far past its own top edge
    railPadding = 17,
    rowInset = 15,
    rowPadding = 10,
    rowContentSpacing = 6,
    rowIconSize = 20,
    footerHeight = 60,
    avatarSize = 34,
    pageDirection = Enum.FillDirection.Vertical,
    cardTransparency = 0.98,
    cardStrokeRotation = 55,
    -- the card is tucked into the window's bottom-right corner, so it shares that radius and
    -- the one diagonally opposite it. The other two butt against the topbar and the rail.
    cardCorners = { "TopLeftRadius", "BottomRightRadius" },
    cardStrokeTransparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.9),
        NumberSequenceKeypoint.new(0.128, 0.95),
        NumberSequenceKeypoint.new(0.414, 0.985),
        NumberSequenceKeypoint.new(1, 1),
    }),
    fadeSize = UDim2.new(1, 0, 0, 55),
    fadeTransparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.377, 0),
        NumberSequenceKeypoint.new(1, 1),
    }),
    -- only the corner it actually sits in; the rail holds the other side
    fadeCorners = { "BottomRightRadius" },
} :: Layout
-- Resolve whatever the dev passed to a layout. An unknown name warns through the caller's
-- fallback rather than here, so this stays a pure lookup.
function layouts.get(mode: unknown): Layout?
    if mode == "sidebar" then
        return layouts.sidebar
    elseif mode == "top" then
        return layouts.top
    end
    return nil
end
-- How wide the rail reads at this window width. Titles need the room to be there; below that
-- they cost more than they give, so the rail keeps the icons and drops them.
function layouts.railWidthFor(layout: Layout, windowWidth: number): number
    if layout.mode ~= "sidebar" then
        return 0
    end
    local full = layout.railWidth :: number
    if windowWidth < (layout.railCollapseBelow :: number) then
        return layout.railCollapsedWidth :: number
    end
    return full
end
return layouts
end
__ensureNode("Rayfield/utility/locale")
__factories["Rayfield/utility/locale"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Rayfield's localization core. Two kinds of copy pass through here: the library's own chrome
-- (search placeholder, "Signed in as", the settings page, and so on) and whatever names a dev
-- gives its elements. Both resolve the same way - the dev translator first, then the built-in
-- table for the active locale, then the source string itself - so anything untranslated still
-- reads in plain English instead of a blank or a raw key.
--
-- Only strings wrapped in locale.t() are treated as copy. Element values, slider readouts,
-- keybind keys and hex codes are data, not language, so they're deliberately left alone.
local variables = require(script.Parent.variables)
local log = require(script.Parent.log)
local locale = {}
export type LocaleToken = { [any]: string }
export type Translator = (source: string, localeId: string) -> string?
export type TranslationTables = { [string]: { [string]: string } }
-- English is canonical: every wrapped string in src is written in it, so the source text is
-- also its own lookup key. A new language is just a table keyed by those same source strings;
-- any key it omits falls back to English on its own. Regional tables ("pt-br") win over the
-- bare language ("pt") when both exist.
locale.strings = {} :: TranslationTables
-- ["fr"] = { ["Signed in as"] = "Connecte en tant que", ... },
-- active locale id and the optional dev hook (source, localeId) -> string?. both start neutral,
-- so with no setup at all everything renders in English.
locale.current = "en"
locale.translator = nil :: Translator?
-- a wrapped string carries this tag as a key so Window:Create can tell copy apart from a plain
-- value. property values are always Roblox datatypes or primitives, never plain tables, so the
-- table-with-tag shape is unambiguous.
local tokenTag = {}
local function languageOf(id: string): string
    return string.match(id, "^(%a+)") or id
end
-- Wrap a string so it localizes. Returns the value untouched when there's nothing to translate
-- (non-strings, empty) so callers can wrap unconditionally without special-casing nil names.
function locale.t(source: unknown): unknown
    if type(source) ~= "string" or source == "" then
        return source
    end
    return { [tokenTag] = source }
end
-- True for a value produced by locale.t that still carries a source string.
function locale.isToken(value: unknown): boolean
    return type(value) == "table" and type((value :: { [any]: unknown })[tokenTag]) == "string"
end
function locale.sourceOf(token: LocaleToken): string
    return token[tokenTag]
end
-- Resolve a source string to the active locale: dev translator wins, then an exact-locale table,
-- then the language-only table, then the source itself. The translator is pcall'd so a dev's bad
-- hook can't take the UI down with it.
function locale.resolve(source: unknown): any
    if type(source) ~= "string" then
        return source
    end
    if locale.translator then
        local ok, translated = pcall(locale.translator, source, locale.current)
        if ok and type(translated) == "string" and translated ~= "" then
            return translated
        end
    end
    local exact = locale.strings[locale.current]
    if exact and exact[source] then
        return exact[source]
    end
    local language = locale.strings[languageOf(locale.current)]
    if language and language[source] then
        return language[source]
    end
    return source
end
-- Merge dev-supplied translation tables into the built-in set. Keyed by locale id (lowercased),
-- each a map of source string -> translation. Merges rather than replaces, so repeated calls (or
-- several windows) accumulate instead of clobbering. These sit alongside the library's own tables;
-- a dev translator, if set, still wins over both.
--
-- Entries are checked here rather than trusted: a non-string translation would sail through
-- resolve() into a Text property and only blow up at render, nowhere near the register call.
function locale.register(tables: TranslationTables?)
    if type(tables) ~= "table" then
        return
    end
    for id, entries in tables do
        if type(id) == "string" and type(entries) == "table" then
            id = string.lower(id)
            local target = locale.strings[id]
            if not target then
                target = {}
                locale.strings[id] = target
            end
            for source, translated in entries do
                if type(source) == "string" and type(translated) == "string" then
                    target[source] = translated
                else
                    log.warn(`Rayfield: skipping a '{id}' translation, entries must be string to string.`)
                end
            end
        end
    end
end
-- Point the active locale at `localeId` (lowercased), falling back to English when it isn't a
-- usable string. Setting it alone touches nothing on screen; callers re-resolve their own labels.
function locale.setActive(localeId: string?): string
    locale.current = if type(localeId) == "string" and localeId ~= "" then string.lower(localeId) else "en"
    return locale.current
end
-- The player's language from Roblox's locale id (e.g. "fr-fr"), lowercased and kept whole so a
-- translator sees the exact region. resolve() narrows to the language part when it needs to.
function locale.detect(): string
    local id = variables.localizationService.RobloxLocaleId
    if type(id) == "string" and id ~= "" then
        return string.lower(id)
    end
    return "en"
end
return locale
end
__ensureNode("Rayfield/utility/lockable")
__factories["Rayfield/utility/lockable"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Shared Lock/Unlock for tab elements. Call lockable(Class) once on the prototype.
--
-- A locked element does three things, and it needs all three: it dims so you can see it's out
-- of reach, it stops taking input, and its callback won't fire. The last one is the important
-- one - a lock that only greys the pixels is a lock that other libraries have shipped broken.
local function lockable<T>(class: T): T
    local target = class :: any
    -- Lock it. `reason` is an optional line shown in place of the description while locked.
    function target:Lock(reason: string?)
        self._manualLock = true
        self._lockReason = reason
        self.window:_setElementLocked(self, true, reason)
    end
    function target:Unlock()
        self._manualLock = false
        self._lockReason = nil
        local disabled = self._enabled == false or self._conditionEnabled == false
        self.window:_setElementLocked(self, disabled, if disabled then "This element is locked." else nil)
    end
    function target:IsLocked(): boolean
        return self.locked == true
    end
    return class
end
return lockable
end
__ensureNode("Rayfield/utility/log")
__factories["Rayfield/utility/log"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Rayfield's own console output. Silenced under secure mode so the library never announces
-- itself through warn/print, both of which anti-cheats hook. The game's and the dev's own
-- output are left alone; this only gags Rayfield.
local runtime = require(script.Parent.runtime)
local log = {}
type SuppressPredicate = () -> boolean
local function defaultSecureModeSource(): boolean
    return runtime.secureMode
end
local secureModeSource: SuppressPredicate = defaultSecureModeSource
local suppressPredicate: SuppressPredicate? = nil
-- variables.luau points this at its mutable secureMode once it loads; until then the
-- runtime snapshot answers. nil restores the default.
function log.setSecureModeSource(source: SuppressPredicate?)
    secureModeSource = if type(source) == "function" then source else defaultSecureModeSource
end
-- extra gag for embedders (the test runner uses this), layered over secure mode so
-- loading variables never clobbers it. nil clears it.
function log.setSuppressPredicate(predicate: SuppressPredicate?)
    suppressPredicate = if type(predicate) == "function" then predicate else nil
end
local function shouldSuppress(): boolean
    if suppressPredicate and suppressPredicate() then
        return true
    end
    return secureModeSource()
end
function log.warn(...)
    if shouldSuppress() then
        return
    end
    warn(...)
end
function log.print(...)
    if shouldSuppress() then
        return
    end
    print(...)
end
return log
end
__ensureNode("Rayfield/utility/moveable")
__factories["Rayfield/utility/moveable"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Shared Move* methods for tab elements. Call moveable(Class) once on the prototype.
local function moveable<T>(class: T): T
    local target = class :: any
    function target:MoveTo(index: number)
        self.tab:_moveElement(self, index)
    end
    function target:MoveToTop()
        self.tab:_moveElement(self, 1)
    end
    function target:MoveToBottom()
        self.tab:_moveElement(self, #self.tab.elements)
    end
    function target:MoveUp()
        local idx = table.find(self.tab.elements, self)
        if idx then
            self.tab:_moveElement(self, idx - 1)
        end
    end
    function target:MoveDown()
        local idx = table.find(self.tab.elements, self)
        if idx then
            self.tab:_moveElement(self, idx + 1)
        end
    end
    return class
end
return moveable
end
__ensureNode("Rayfield/utility/network")
__factories["Rayfield/utility/network"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local network = {}
network.__index = network
export type RequestFn = (...any) -> any
-- accepts the environment table from getfenv()
function network.getRequestFn(env: any?): RequestFn?
    env = env or getfenv()
    return env.request
        or env.http_request
        or (env.http and env.http.request)
        or (env.syn and env.syn.request)
        or (env.fluxus and env.fluxus.request)
end
return network
end
__ensureNode("Rayfield/utility/odometer")
__factories["Rayfield/utility/odometer"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Odometer readout: a number as a row of per-digit reels. Each digit is a clipped
-- cell holding a strip of glyphs; changing it tweens the strip so the new digit
-- rolls up from the bottom and the old one leaves the top. Non-digit characters
-- (separators, %, prefix/suffix) are static cells.
--
-- Cells are variable width (each digit's natural advance) so it reads like normal
-- text, not a monospaced counter, and the width tweens with the roll. Reconciles
-- from the right so decimals/suffixes stay put as digits grow on the left. Cells are
-- pooled and reused (hidden, never destroyed) so window:Create owns their cleanup.
local variables = require(script.Parent.variables)
local TextService = variables.textService
local odometer = {}
odometer.__index = odometer
-- Two stacked copies of 0-9. A reel on digit d rests at strip Y = -d*H. Rolling up
-- moves to higher indices; rolling down first jumps to the second copy (same glyph)
-- so it can travel down without running past index 0.
local stripLength = 20
local function measure(font, size, text)
    local params = Instance.new("GetTextBoundsParams")
    params.Text = text
    params.Font = font
    params.Size = size
    params.Width = math.huge
    local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
    return if ok then bounds else Vector2.new(size * 0.6, size)
end
-- Digit advances are the same for every odometer of a given font+size, but
-- GetTextBoundsAsync yields, so measure the ten digits once per (font, size) and
-- cache. Later odometers reuse the result and never touch TextService again.
local metricsCache = {}
local function digitMetrics(font, size)
    -- Style is part of the key: italic and normal measure differently
    local key = tostring(font.Family)
        .. "|"
        .. tostring(font.Weight)
        .. "|"
        .. tostring(font.Style)
        .. "|"
        .. tostring(size)
    local cached = metricsCache[key]
    if cached then
        return cached
    end
    local advance, maxWidth = {}, 0
    for d = 0, 9 do
        local w = math.ceil(measure(font, size, tostring(d)).X)
        advance[d] = w
        if w > maxWidth then
            maxWidth = w
        end
    end
    cached = { advance = advance, maxWidth = maxWidth }
    metricsCache[key] = cached
    return cached
end
-- window   : owning Window (for :Create, theming + cleanup)
-- container: Frame the row lives in; the odometer lays its cells out inside it
-- opts     : { textSize, alignment (Enum.HorizontalAlignment), transparency, duration }
function odometer.new(window, container, opts)
    opts = opts or {}
    local self = setmetatable({
        window = window,
        container = container,
        textSize = opts.textSize or 16,
        transparency = opts.transparency or 1, -- current base text transparency
        duration = opts.duration or 0.55,
        slots = {}, -- [indexFromRight] = { reel = reelData?, static = label? }
        length = 0, -- how many slots are currently shown
    }, odometer)
    self.roll = TweenInfo.new(self.duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    -- Cells sit above the container so the digits never get hidden by it under Global
    -- ZIndexBehavior, wherever the container itself is stacked (floored at the old default).
    self.zIndex = math.max(container.ZIndex + 1, 6)
    -- Height tracks the text size (not the taller text-bounds height) so the readout
    -- keeps a plain-label footprint; neighbour digits sit one cell away, outside the clip.
    self.height = math.ceil(self.textSize)
    -- Natural advance per digit (includes side bearings), plus the widest: the
    -- scrolling strip uses the widest so no glyph clips mid-roll, while each clip
    -- cell uses its own digit's advance.
    local metrics = digitMetrics(window.theme.Font, self.textSize)
    self.advance = metrics.advance
    self.maxWidth = metrics.maxWidth
    window:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = opts.alignment or Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 0),
        Parent = container,
    })
    return self
end
-- Lazily build (or fetch) the reel for a slot: a clipped cell + a fixed-width
-- strip of 20 themed digit labels, centred so the visible glyph sits in the
-- middle of the (variable-width) cell.
function odometer:_reel(index)
    local slot = self.slots[index]
    if slot.reel then
        return slot.reel
    end
    local cell = self.window:Create("Frame", {
        Name = "Reel",
        Size = UDim2.fromOffset(self.maxWidth, self.height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = self.zIndex,
        Parent = self.container,
    })
    local strip = self.window:Create("Frame", {
        Size = UDim2.fromOffset(self.maxWidth, self.height),
        AnchorPoint = Vector2.new(0.5, 0), -- centred horizontally in the cell
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = self.zIndex,
        Parent = cell,
    })
    for i = 0, stripLength - 1 do
        self.window:Create("TextLabel", {
            Text = tostring(i % 10),
            Position = UDim2.fromOffset(0, i * self.height),
            Size = UDim2.fromOffset(self.maxWidth, self.height),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            TextSize = self.textSize,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTransparency = self.transparency,
            ZIndex = self.zIndex,
            Parent = strip,
        }, { TextColor3 = "ContentColor", FontFace = "Font" })
    end
    local reel = { cell = cell, strip = strip, digit = 0, target = 0, stripTween = nil, sizeTween = nil }
    slot.reel = reel
    return reel
end
-- Fetch/build the static (separator/letter) label for a slot. Statics hug their
-- own glyph width so separators/suffixes space naturally.
function odometer:_static(index)
    local slot = self.slots[index]
    if slot.static then
        return slot.static
    end
    local label = self.window:Create("TextLabel", {
        Name = "Static",
        Size = UDim2.fromOffset(0, self.height),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = self.textSize,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTransparency = self.transparency,
        ZIndex = self.zIndex,
        Parent = self.container,
    }, { TextColor3 = "ContentColor", FontFace = "Font" })
    slot.static = label
    return label
end
local function stopReel(reel)
    if reel.stripTween then
        reel.stripTween:Cancel()
        reel.stripTween = nil
    end
    if reel.sizeTween then
        reel.sizeTween:Cancel()
        reel.sizeTween = nil
    end
end
function odometer:_reelSnap(reel, digit)
    stopReel(reel)
    reel.cell.Size = UDim2.fromOffset(self.advance[digit], self.height)
    reel.strip.Position = UDim2.new(0.5, 0, 0, -digit * self.height)
    reel.digit = digit
    reel.target = digit
end
function odometer:_reelRoll(reel, digit, up)
    -- Finalise any in-flight roll so we start from a clean resting digit.
    if reel.stripTween or reel.sizeTween then
        self:_reelSnap(reel, reel.target)
    end
    local a = reel.digit
    if a == digit then
        return
    end
    local startIndex, targetIndex
    if up then
        startIndex = a
        targetIndex = a + (digit - a) % 10 -- 1..9 above, glyph at target = digit
    else
        startIndex = a + 10 -- jump to 2nd copy (same glyph) to travel downward
        targetIndex = startIndex - (a - digit) % 10
    end
    reel.strip.Position = UDim2.new(0.5, 0, 0, -startIndex * self.height)
    reel.target = digit
    -- Roll the strip vertically and reflow the cell to the new digit's width together.
    local stripTween = variables.tweenService:Create(reel.strip, self.roll, {
        Position = UDim2.new(0.5, 0, 0, -targetIndex * self.height),
    })
    local sizeTween = variables.tweenService:Create(reel.cell, self.roll, {
        Size = UDim2.fromOffset(self.advance[digit], self.height),
    })
    reel.stripTween = stripTween
    reel.sizeTween = sizeTween
    stripTween.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed and reel.stripTween == stripTween then
            self:_reelSnap(reel, digit)
        end
    end)
    stripTween:Play()
    sizeTween:Play()
    reel.digit = digit
end
-- Show a slot as a digit; hide its static twin. A cell coming back from hidden
-- (the number grew past this column earlier, e.g. 100 -> 99 -> 100) snaps rather
-- than rolling from whatever stale digit it last held.
function odometer:_putDigit(index, digit, up, animate)
    local reel = self:_reel(index)
    local wasHidden = not reel.cell.Visible
    reel.cell.Visible = true
    reel.cell.LayoutOrder = -index
    if self.slots[index].static then
        self.slots[index].static.Visible = false
    end
    if animate and not wasHidden then
        self:_reelRoll(reel, digit, up)
    else
        self:_reelSnap(reel, digit)
    end
end
-- Show a slot as a static char; hide its reel twin.
function odometer:_putStatic(index, char)
    local label = self:_static(index)
    if not label.Visible then
        -- reveal only fades visible statics, so a hidden cell may carry a stale level
        label.TextTransparency = self.transparency
    end
    label.Text = char
    label.Visible = true
    label.LayoutOrder = -index
    if self.slots[index].reel then
        self.slots[index].reel.cell.Visible = false
    end
end
function odometer:_hide(index)
    local slot = self.slots[index]
    if not slot then
        return
    end
    if slot.reel then
        slot.reel.cell.Visible = false
    end
    if slot.static then
        slot.static.Visible = false
    end
end
-- Core: render `text`, animating digit changes when `animate` and rolling in the
-- direction implied by `up` (value increased vs decreased).
function odometer:_render(text, animate, up)
    text = tostring(text)
    -- skip the reconcile when unchanged; snap() runs every drag frame
    if text == self._lastText then
        return
    end
    self._lastText = text
    -- Split into whole UTF-8 characters, not bytes: a suffix like "°" is two
    -- bytes and string.sub would tear it into invalid halves (rendered as tofu).
    local chars = {}
    for _, code in utf8.codes(text) do
        table.insert(chars, utf8.char(code))
    end
    local n = #chars
    for i = 0, math.max(n, self.length) - 1 do
        self.slots[i] = self.slots[i] or {}
        if i < n then
            local char = chars[n - i] -- reconcile from the right
            if char:match("%d") then
                self:_putDigit(i, tonumber(char), up, animate)
            else
                self:_putStatic(i, char)
            end
        else
            self:_hide(i)
        end
    end
    self.length = n
end
-- Roll to `text` (digits animate, direction from `up`).
function odometer:to(text, up)
    self:_render(text, true, up)
end
-- Set `text` instantly (no roll).
function odometer:snap(text)
    self:_render(text, false, true)
end
-- Fade every current label toward `target` transparency, and remember it so
-- lazily-created cells come in at the same level. Mirrors Window:_reveal.
function odometer:reveal(target, animate, info)
    self.transparency = target
    for _, slot in self.slots do
        if slot.static and slot.static.Visible then
            self.window:_reveal(slot.static, { TextTransparency = target }, animate, info)
        end
        if slot.reel then
            for _, lbl in slot.reel.strip:GetChildren() do
                if lbl:IsA("TextLabel") then
                    self.window:_reveal(lbl, { TextTransparency = target }, animate, info)
                end
            end
        end
    end
end
return odometer
end
__ensureNode("Rayfield/utility/ordering")
__factories["Rayfield/utility/ordering"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Shared layout ordering. Tabs and groups both space children by tens so a descriptor can
-- slot in right after its element (order + 1) without colliding with the next one.
type OrderedElement = {
    main: GuiObject,
    descriptor: { main: GuiObject }?,
}
local function assignOrder(element: OrderedElement, order: number)
    element.main.LayoutOrder = order
    if element.descriptor then
        element.descriptor.main.LayoutOrder = order + 1
    end
end
return assignOrder
end
__ensureNode("Rayfield/utility/path")
__factories["Rayfield/utility/path"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local path = {}
function path.join(basePath: string, childPath: string?): string
    if not childPath or childPath == "" then
        return basePath
    end
    return basePath .. "/" .. childPath
end
-- Removing a character can expose a fresh "..", so every sanitizer drops the illegal
-- characters first and only then walks the dots out, repeating until nothing changes.
-- ".:./.:./x" is the case that motivates it: the dots are inert until the colons go.
local function stripTraversal(text: string): string
    local previous
    repeat
        previous = text
        text = text:gsub("%.%.", "")
    until text == previous
    return text
end
-- strips drive letters and leading slashes too, so a folder name can never escape the
-- executors workspace on its own
function path.sanitizeFolder(value: unknown): string
    local text = tostring(value):gsub("\\", "/"):gsub('[:<>"|?*%c]', "")
    text = stripTraversal(text):gsub("/+", "/")
    return (text:gsub("^/+", ""))
end
-- also drops the characters Windows refuses in filenames, so a window named
-- "MyHub: S3" still writes instead of failing on every save
function path.sanitizeFile(value: unknown): string
    local text = tostring(value):gsub("[/\\]", ""):gsub('[:<>"|?*%c]', "")
    return stripTraversal(text)
end
function path.basename(value: unknown): string
    return tostring(value):match("[^/\\]+$") or tostring(value)
end
function path.stripExtension(value: unknown, extension: string?): string
    if extension and extension ~= "" then
        local text = tostring(value)
        if text:sub(-#extension) == extension then
            return text:sub(1, -#extension - 1)
        end
        return text
    end
    local base = tostring(value):match("^(.+)%.%w+$")
    return base or tostring(value)
end
return path
end
__ensureNode("Rayfield/utility/persistence")
__factories["Rayfield/utility/persistence"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local persistence = {}
local config = require(script.Parent.persistenceConfig)
local settings = require(script.Parent.persistenceSettings)
persistence.getPath = config.getPath
persistence.exists = config.exists
persistence.save = config.save
persistence.load = config.load
persistence.applyTo = config.applyTo
persistence.list = config.list
persistence.delete = config.delete
persistence.getSettingsPath = settings.getSettingsPath
persistence.saveSettings = settings.saveSettings
persistence.loadSettings = settings.loadSettings
return persistence
end
__ensureNode("Rayfield/utility/persistenceConfig")
__factories["Rayfield/utility/persistenceConfig"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.variables)
local filesystem = require(script.Parent.filesystem)
local log = require(script.Parent.log)
local path = require(script.Parent.path)
local paths = require(script.Parent.persistencePaths)
local atomic = require(script.Parent.persistenceWrite)
local persistenceConfig = {}
type PersistedControl = {
    value: unknown,
    flag: string?,
    _canBeNil: boolean?,
    _serialize: ((PersistedControl) -> unknown)?,
    _deserialize: ((PersistedControl, unknown) -> ())?,
    Set: (PersistedControl, unknown) -> (),
}
type ConfigWindow = {
    controls: { [string]: PersistedControl },
    configuration: {
        fileName: string?,
        customFolder: string?,
    },
    name: string,
    _loading: boolean?,
    _loadedConfig: { [string]: unknown }?,
    _loadedConfigPath: string?,
}
function persistenceConfig.getPath(window: ConfigWindow, name: unknown?): (string?, string?)
    return paths.getConfigPath(window, name)
end
-- Use the same resolved path as save, including names missing from listfiles.
-- An inconclusive check must never silently overwrite a file.
function persistenceConfig.exists(window: ConfigWindow, name: string): boolean?
    local _, fullPath = persistenceConfig.getPath(window, name)
    if not fullPath or typeof(filesystem.isfile) ~= "function" then
        return nil
    end
    for _, candidate in { fullPath, atomic.tempPathFor(fullPath) } do
        local ok, exists = pcall(filesystem.isfile, candidate)
        if not ok or type(exists) ~= "boolean" then
            return nil
        end
        if exists then
            return true
        end
    end
    return false
end
function persistenceConfig.save(window: ConfigWindow, name: unknown?): boolean
    local dir, fullPath = persistenceConfig.getPath(window, name)
    if not dir or not fullPath then
        log.warn("Rayfield: configuration name '" .. tostring(name) .. "' has no usable characters")
        return false
    end
    -- no file API on this executor: nowhere to save, degrade as quietly as load does
    if typeof(filesystem.writefile) ~= "function" then
        return false
    end
    local flags: { [string]: unknown } = {}
    for flag, control in window.controls do
        local ok, value = pcall(function()
            local serialize = control._serialize
            if serialize then
                return serialize(control)
            end
            return control.value
        end)
        if ok then
            flags[flag] = value
        else
            log.warn("Rayfield: Failed to serialize flag '" .. tostring(flag) .. "' - " .. tostring(value))
        end
    end
    -- carry forward saved values whose elements aren't built yet; without this an early
    -- autosave would permanently drop a late element's saved value. only into the file they
    -- came from though, or Load("A") then Save("B") would smuggle A's flags into B.
    local loadedConfig = window._loadedConfig
    if loadedConfig and window._loadedConfigPath == fullPath then
        for flag, value in loadedConfig do
            if window.controls[flag] == nil then
                flags[flag] = value
            end
        end
    end
    local encodeSuccess, encoded = pcall(variables.httpService.JSONEncode, variables.httpService, flags)
    if not encodeSuccess then
        log.warn("Rayfield: Failed to encode configuration - " .. tostring(encoded))
        return false
    end
    local ok, err = pcall(function()
        atomic.write(dir, fullPath, encoded)
    end)
    if not ok then
        log.warn("Rayfield: Failed to save configuration - " .. tostring(err))
        return false
    end
    -- the file we just wrote is now the truth, so later carry-forwards use current values,
    -- not the ones from load time; without this an element torn down after a change would
    -- have its old value written back by the next autosave
    if window._loadedConfigPath == nil or window._loadedConfigPath == fullPath then
        window._loadedConfig = flags
        window._loadedConfigPath = fullPath
    end
    return true
end
-- Decode a saved config. Also hands back the raw text, so a file that read fine but isn't a
-- config can be backed up.
local function decodeFile(fullPath: string): ({ [string]: unknown }?, string?)
    if not filesystem.isfile(fullPath) then
        return nil, nil
    end
    local readOk, contents = pcall(filesystem.readfile, fullPath)
    if not readOk or type(contents) ~= "string" then
        log.warn("Rayfield: Failed to read configuration file")
        return nil, nil
    end
    local decodeOk, parsed = pcall(variables.httpService.JSONDecode, variables.httpService, contents)
    -- a scalar root is valid JSON but not a config, so it resets like any other bad file
    if not decodeOk or type(parsed) ~= "table" then
        return nil, contents
    end
    return parsed :: { [string]: unknown }, contents
end
-- Every corrupt file gets its own backup. Reusing one name would let a second corruption
-- destroy the salvageable data the first backup exists to keep.
local function backupPathFor(fullPath: string): string
    -- same path logic as getConfigPath, so the backup lands next to the file it mirrors
    local stem = path.stripExtension(fullPath, ".rfld")
    local candidate = stem .. " (Incorrect Format).rfld"
    local index = 2
    while filesystem.isfile(candidate) do
        if index > 100 then
            error("no free backup name")
        end
        candidate = stem .. " (Incorrect Format " .. index .. ").rfld"
        index += 1
    end
    return candidate
end
function persistenceConfig.load(window: ConfigWindow, name: unknown?): boolean
    local dir, fullPath = persistenceConfig.getPath(window, name)
    if not dir or not fullPath then
        log.warn("Rayfield: configuration name '" .. tostring(name) .. "' has no usable characters")
        return false
    end
    -- no file API on this executor: nothing to load, degrade quietly
    if typeof(filesystem.isfile) ~= "function" then
        return false
    end
    local parsedFlags, raw = decodeFile(fullPath)
    -- a save that died mid-overwrite leaves its whole copy parked beside the wreck, so take
    -- that instead. only when the real file is really there, or a deleted config could come back.
    if not parsedFlags and raw then
        local parked, parkedRaw = decodeFile(atomic.tempPathFor(fullPath))
        if parked and parkedRaw then
            parsedFlags = parked
            -- put it back where it belongs so the next load reads it straight
            pcall(atomic.restore, fullPath, parkedRaw)
        end
    end
    if not parsedFlags then
        if raw then
            log.warn("Rayfield: Configuration file has an invalid format, backing up and resetting")
            pcall(function()
                local backupPath = backupPathFor(fullPath)
                filesystem.ensureDir(dir)
                atomic.writeVerified(backupPath, raw)
                filesystem.delfile(fullPath)
            end)
        end
        return false
    end
    local flags = parsedFlags :: { [string]: unknown }
    local wasLoading = window._loading
    window._loading = true
    -- the reset must survive a throwing restore, or autosave stays suppressed all session
    local applyOk, applyErr = pcall(function()
        for flag, control in window.controls do
            persistenceConfig.applyTo(control, flags[flag])
        end
    end)
    -- back to what it was, not just down: a nested load from a control callback must leave
    -- the outer load's guard standing
    window._loading = wasLoading
    if not applyOk then
        log.warn("Rayfield: Failed to apply configuration - " .. tostring(applyErr))
    end
    -- kept so elements built after this load can still restore themselves (see
    -- Window:_restoreLate). without it a late element shows its default and the next
    -- autosave writes that default over the saved value.
    window._loadedConfig = flags
    window._loadedConfigPath = fullPath
    return true
end
-- restore one control from a decoded config. callers own the window._loading guard.
function persistenceConfig.applyTo(control: PersistedControl, value: unknown)
    if value == nil and not control._canBeNil then
        return
    end
    local ok, err = pcall(function()
        local deserialize = control._deserialize
        if deserialize then
            deserialize(control, value)
        else
            control:Set(value)
        end
    end)
    if not ok then
        log.warn("Rayfield: Failed to restore flag '" .. tostring(control.flag) .. "' - " .. tostring(err))
    end
end
function persistenceConfig.list(window: ConfigWindow): { string }
    local dir = persistenceConfig.getPath(window)
    local names: { string } = {}
    -- the no-name path always resolves; the guard just narrows the type
    if not dir then
        return names
    end
    local ok, files = pcall(filesystem.listfiles, dir)
    if not ok or type(files) ~= "table" then
        return names
    end
    for _, filePath in files do
        local file = path.basename(filePath)
        -- listfiles returns folders and anything else in the dir; only our own configs are
        -- real names, so require the extension rather than listing whatever is lying around
        if file:sub(-5) == ".rfld" then
            local base = path.stripExtension(file, ".rfld")
            if base and base ~= "" and not base:find(" %(Incorrect Format[^%)]*%)$") then
                table.insert(names, base)
            end
        end
    end
    table.sort(names)
    return names
end
function persistenceConfig.delete(window: ConfigWindow, name: unknown): boolean
    if type(name) ~= "string" or name == "" then
        return false
    end
    local _, fullPath = persistenceConfig.getPath(window, name)
    if not fullPath then
        return false
    end
    if typeof(filesystem.isfile) ~= "function" or not filesystem.isfile(fullPath) then
        return false
    end
    -- take the parked copy with it, or a later load could resurrect what was just deleted
    pcall(filesystem.delfile, atomic.tempPathFor(fullPath))
    return (pcall(filesystem.delfile, fullPath))
end
return persistenceConfig
end
__ensureNode("Rayfield/utility/persistencePaths")
__factories["Rayfield/utility/persistencePaths"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.variables)
local path = require(script.Parent.path)
local paths = {}
type ConfigWindow = {
    configuration: {
        fileName: string?,
        customFolder: string?,
    },
    name: string,
}
function paths.getConfigPath(window: ConfigWindow, name: unknown?): (string?, string?)
    local dir = variables.fileSystemManager:getPath("Configurations")
    if window.configuration.customFolder then
        dir = path.join(dir, path.sanitizeFolder(window.configuration.customFolder))
    end
    if name ~= nil then
        -- an explicit name that sanitizes away must fail here, not quietly
        -- target the window's default file
        local safe = path.sanitizeFile(name)
        if safe == "" then
            return nil, nil
        end
        return dir, path.join(dir, safe .. ".rfld")
    end
    local safe = path.sanitizeFile(window.configuration.fileName or window.name)
    if safe == "" then
        safe = path.sanitizeFile(window.name)
    end
    if safe == "" then
        safe = "Configuration"
    end
    return dir, path.join(dir, safe .. ".rfld")
end
function paths.getSettingsPath(): (string, string)
    local dir = variables.fileSystemManager:getPath("Settings")
    return dir, path.join(dir, "rayfield.rfld")
end
return paths
end
__ensureNode("Rayfield/utility/persistenceSettings")
__factories["Rayfield/utility/persistenceSettings"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.variables)
local filesystem = require(script.Parent.filesystem)
local paths = require(script.Parent.persistencePaths)
local atomic = require(script.Parent.persistenceWrite)
local enums = require(script.Parent.enums)
local persistenceSettings = {}
type SettingsWindow = {
    settings: {
        toggleKeybind: EnumItem,
        mouseOverride: boolean,
        keepOnScreen: boolean,
        welcomeToast: boolean,
        haptics: boolean,
        reducedMotion: boolean,
        showProfile: boolean,
        usageAnalyticsOptIn: boolean,
    },
}
type DecodedSettings = {
    toggleKeybind: { [number]: unknown }?,
    mouseOverride: unknown?,
    keepOnScreen: unknown?,
    welcomeToast: unknown?,
    haptics: unknown?,
    reducedMotion: unknown?,
    showProfile: unknown?,
    usageAnalyticsOptIn: unknown?,
}
function persistenceSettings.getSettingsPath(): (string, string)
    return paths.getSettingsPath()
end
function persistenceSettings.saveSettings(window: SettingsWindow): boolean
    local dir, fullPath = persistenceSettings.getSettingsPath()
    local data: { [string]: unknown } = {
        toggleKeybind = {
            tostring(window.settings.toggleKeybind.EnumType),
            window.settings.toggleKeybind.Value,
        } :: { unknown },
        mouseOverride = window.settings.mouseOverride,
        keepOnScreen = window.settings.keepOnScreen,
        welcomeToast = window.settings.welcomeToast,
        haptics = window.settings.haptics,
        reducedMotion = window.settings.reducedMotion,
        showProfile = window.settings.showProfile,
        usageAnalyticsOptIn = window.settings.usageAnalytics,
    }
    local ok, encoded = pcall(variables.httpService.JSONEncode, variables.httpService, data)
    if not ok then
        return false
    end
    local writeOk = pcall(atomic.write, dir, fullPath, encoded)
    if not writeOk then
        return false
    end
    return true
end
-- Decode the settings file. Also hands back the raw text, so a parked copy can be put back.
local function decodeFile(fullPath: string): (DecodedSettings?, string?, boolean)
    local fileExists = false
    local checked = pcall(function()
        fileExists = filesystem.isfile(fullPath)
    end)
    if not fileExists then
        return nil, nil, checked
    end
    local readOk, contents = pcall(filesystem.readfile, fullPath)
    if not readOk or type(contents) ~= "string" then
        return nil, nil, false
    end
    local decodeOk, parsed = pcall(variables.httpService.JSONDecode, variables.httpService, contents)
    -- JSONDecode happily returns scalars; a corrupt file must not brick CreateWindow
    if not decodeOk or type(parsed) ~= "table" then
        return nil, contents, true
    end
    return parsed :: DecodedSettings, contents, true
end
function persistenceSettings.loadSettings(window: SettingsWindow): boolean
    local _, fullPath = persistenceSettings.getSettingsPath()
    local settings, _, canRecover = decodeFile(fullPath)
    -- a save that died mid-overwrite leaves its whole copy parked beside the wreck, so take that
    if not settings and canRecover then
        local parked, parkedRaw = decodeFile(atomic.tempPathFor(fullPath))
        if parked and parkedRaw then
            settings = parked
            -- put it back where it belongs so the next load reads it straight
            pcall(atomic.restore, fullPath, parkedRaw)
        end
    end
    if not settings then
        return false
    end
    if settings.toggleKeybind then
        pcall(function()
            local enumName = tostring(settings.toggleKeybind[1]):gsub("^Enum%.", "")
            local enumType = (Enum :: any)[enumName]
            if enumType then
                local enumItem = enums.itemFromValue(enumType, settings.toggleKeybind[2])
                if enumItem then
                    window.settings.toggleKeybind = enumItem
                end
            end
        end)
    end
    if type(settings.mouseOverride) == "boolean" then
        window.settings.mouseOverride = settings.mouseOverride
    end
    if type(settings.keepOnScreen) == "boolean" then
        window.settings.keepOnScreen = settings.keepOnScreen
    end
    if type(settings.welcomeToast) == "boolean" then
        window.settings.welcomeToast = settings.welcomeToast
    end
    if type(settings.reducedMotion) == "boolean" then
        window.settings.reducedMotion = settings.reducedMotion
    end
    if type(settings.haptics) == "boolean" then
        window.settings.haptics = settings.haptics
    end
    if type(settings.showProfile) == "boolean" then
        window.settings.showProfile = settings.showProfile
    end
    -- Not the old usageAnalytics key: earlier builds saved its "on" default without the player choosing it
    if type(settings.usageAnalyticsOptIn) == "boolean" then
        window.settings.usageAnalytics = settings.usageAnalyticsOptIn
    end
    return true
end
return persistenceSettings
end
__ensureNode("Rayfield/utility/persistenceWrite")
__factories["Rayfield/utility/persistenceWrite"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Crash-safe writes for the persistence layer.
local filesystem = require(script.Parent.filesystem)
local persistenceWrite = {}
local parkedExtension = ".saving"
-- Where a save parks its new copy while it works.
function persistenceWrite.tempPathFor(fullPath: string): string
    return fullPath .. parkedExtension
end
function persistenceWrite.writeVerified(path: string, contents: string)
    filesystem.writefile(path, contents)
    if filesystem.readfile(path) ~= contents then
        error("file did not write cleanly")
    end
end
-- Recovery starts here. Rewriting the parked copy could destroy the only intact file.
function persistenceWrite.restore(fullPath: string, contents: string)
    persistenceWrite.writeVerified(fullPath, contents)
    pcall(filesystem.delfile, persistenceWrite.tempPathFor(fullPath))
end
function persistenceWrite.write(dir: string, fullPath: string, contents: string)
    filesystem.ensureDir(dir)
    persistenceWrite.writeVerified(persistenceWrite.tempPathFor(fullPath), contents)
    persistenceWrite.restore(fullPath, contents)
end
return persistenceWrite
end
__ensureNode("Rayfield/utility/pointerDrag")
__factories["Rayfield/utility/pointerDrag"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.variables)
local inputService = variables.userInputService
-- Only the active control needs release and focus listeners. Element removal
-- disconnects the group through the same _dragConnection as a normal release.
return function(owner, input, update, checkMouseButton)
    local touch = input.UserInputType == Enum.UserInputType.Touch
    local connections = {}
    local drag = {}
    function drag:Disconnect()
        for _, connection in connections do
            connection:Disconnect()
        end
        table.clear(connections)
    end
    owner._dragConnection = drag
    local function finish()
        if owner._dragConnection ~= drag then
            return
        end
        if owner.window.unloaded then
            drag:Disconnect()
            owner._dragConnection = nil
            return
        end
        owner:_endDrag()
    end
    connections[1] = inputService.InputEnded:Connect(function(ended)
        if ended == input or (not touch and ended.UserInputType == Enum.UserInputType.MouseButton1) then
            finish()
        end
    end)
    connections[2] = inputService.WindowFocusReleased:Connect(finish)
    connections[3] = variables.runService.RenderStepped:Connect(function()
        if
            owner.window.unloaded
            or input.UserInputState == Enum.UserInputState.Cancel
            or input.UserInputState == Enum.UserInputState.End
            or (
                checkMouseButton
                and not touch
                and not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            )
        then
            finish()
            return
        end
        update(owner, if touch then input.Position else nil)
    end)
    update(owner, if touch then input.Position else nil)
end
end
__ensureNode("Rayfield/utility/runtime")
__factories["Rayfield/utility/runtime"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local services = require(script.Parent.services)
export type RuntimeState = {
    secureMode: boolean,
    coreGui: CoreGui,
    workspace: Workspace,
    runService: RunService,
    userInputService: UserInputService,
    guiService: GuiService,
    localPlayer: Player?,
    tweenService: TweenService,
    httpService: HttpService,
    textService: TextService,
    replicatedStorage: ReplicatedStorage,
    localizationService: LocalizationService,
    guiContainer: Instance,
}
local runtime = {} :: RuntimeState
runtime.secureMode = (function()
    -- getgenv lives in the executor's script environment, not _G, same as gethui below
    if typeof(getgenv) ~= "function" then
        return false
    end
    local ok, val = pcall(function()
        return getgenv().RAYFIELD_SECURE
    end)
    return ok and val == true
end)()
runtime.coreGui = services.getService("CoreGui") :: CoreGui
runtime.workspace = services.getService("Workspace") :: Workspace -- read for CurrentCamera
runtime.runService = services.getService("RunService") :: RunService
runtime.userInputService = services.getService("UserInputService") :: UserInputService
runtime.guiService = services.getService("GuiService") :: GuiService
runtime.localPlayer = (services.getService("Players") :: Players).LocalPlayer
runtime.tweenService = services.getService("TweenService") :: TweenService
runtime.httpService = services.getService("HttpService") :: HttpService
runtime.textService = services.getService("TextService") :: TextService
runtime.replicatedStorage = services.getService("ReplicatedStorage") :: ReplicatedStorage
runtime.localizationService = services.getService("LocalizationService") :: LocalizationService
-- a gethui stub that returns nil would parent every ScreenGui nowhere, so fall back to CoreGui
runtime.guiContainer = (function(): Instance
    if runtime.runService:IsStudio() then
        -- Run mode and the command bar have no LocalPlayer, so land in CoreGui instead
        local player = runtime.localPlayer
        if player then
            return player.PlayerGui
        end
        return runtime.coreGui
    end
    if typeof(gethui) == "function" then
        local ok, container = pcall(gethui)
        if ok and container then
            return container
        end
    end
    return runtime.coreGui
end)()
return runtime
end
__ensureNode("Rayfield/utility/services")
__factories["Rayfield/utility/services"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local services = {}
function services.getService(name)
    local service = game:GetService(name)
    return if cloneref then cloneref(service) else service
end
return services
end
__ensureNode("Rayfield/utility/sia")
__factories["Rayfield/utility/sia"] = function(script, require)
--!nocheck
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- SIA, bundled. The source is SiriusSoftwareLtd/sia
-- client/sia.luau: change it there and copy it here (not checked:
-- executor globals such as request and identifyexecutor are untyped).
--[[
	SIA client core (docs/design.md, The client module).
	Counts what a script's players do, in memory, and sends it in small
	batches: one as the run starts, one shortly after, then every five
	minutes, and one when the window closes or the player teleports. Nothing here may slow the
	script or break it: every call is pcall-wrapped and never yields the
	caller's thread, and a failed send is dropped, never retried.
	A library (Rayfield Gen1, Gen2) drives it through:
		local sia = SIA.new({ token, lib, libVersion, script = { id, token, name } })
		local id = sia:element(kind, label, tab)   -- an element exists
		sia:tabName(tab, name)                     -- a tab's name (tab 0 is Rayfield's settings page)
		sia:section(tab, name)                     -- a section heading on a tab
		sia:describe(id, text)                     -- an element's description line
		sia:used(id, action, value)                -- it was used (value 0..1 where it has one)
		sia:state(id, value)                       -- its current value (toggles: 1 on, 0 off)
		sia:tab(tab)                               -- a tab was shown: its elements were seen
		sia:window("open" | "minimise" | "restore" | "close")
		sia:keyScreen("shown" | "copied" | "attempt" | "accepted")
		sia:error(id)                              -- a callback errored
		sia:track(name)                            -- the author's own event
		sia:disable()                              -- the player turned it off
	Never sent: player names, display names or typed text. The window title,
	element labels and tab names go with player names, rich text and numbers
	taken out (numbers stay in the title), and kick messages only as a
	template. The Roblox user id goes over HTTPS and is turned into an
	anonymous id on the server, which never stores the number.
]]
local ENDPOINT = "https://sia.sirius.menu"
local FORMAT = 1
local MAX_ORDERED = 50
local function service(name)
    local s = game:GetService(name)
    return if cloneref then cloneref(s) else s
end
local Players = service("Players")
local UserInputService = service("UserInputService")
local GuiService = service("GuiService")
local HttpService = service("HttpService")
local RunService = service("RunService")
local Workspace = service("Workspace")
-- The game never sees SIA: every service and object it reads or connects to goes through
-- cloneref first, every callback and call into the game runs inside pcall, nothing is
-- printed and no instance is made. Requests go through the executor's own request function.
local function clone(instance)
    return if cloneref and instance then cloneref(instance) else instance
end
local function localPlayer()
    return clone(Players.LocalPlayer)
end
-- A connection whose callback can never raise an error into the game's output.
local function connect(signal, fn)
    return signal:Connect(function(...)
        pcall(fn, ...)
    end)
end
local httpRequest = (syn and syn.request)
    or (fluxus and fluxus.request)
    or (http and http.request)
    or http_request
    or request
-- ── Small hashes (FNV-1a), for ids and fingerprints, never for secrets ──────────
local function fnv(s, seed)
    local h = seed or 0x811C9DC5
    for i = 1, #s do
        h = bit32.bxor(h, string.byte(s, i))
        h = (h * 0x01000193) % 0x100000000
    end
    return h
end
local function hash16(s)
    return string.format("%08x%08x", fnv(s), fnv(s, 0x050C5D1F))
end
local function shortId(s)
    -- Element ids: lowercase base-36, so the server's [a-z0-9] check holds.
    local n, out, digits = fnv(s), "", "0123456789abcdefghijklmnopqrstuvwxyz"
    repeat
        local d = n % 36
        out = string.sub(digits, d + 1, d + 1) .. out
        n = (n - d) / 36
    until n == 0
    return out
end
-- ── Labels become categories here; the words never leave ───────────────────────
local CATEGORY_WORDS = {
    { "silentaim", { "silent aim", "silentaim" } },
    { "aimbot", { "aimbot", "aim bot", "aimlock", "aim lock", "lock on", "lockon", "triggerbot" } },
    { "esp", { "esp", "chams", "tracer", "highlight", "wallhack", "box esp", "name esp" } },
    { "killaura", { "kill aura", "killaura", "kill all", "auto kill", "autokill" } },
    {
        "autofarm",
        { "auto farm", "autofarm", "farm", "auto collect", "autocollect", "auto grind", "auto quest", "auto level" },
    },
    { "autobuy", { "auto buy", "autobuy", "auto purchase", "auto hatch", "auto roll", "auto spin" } },
    { "autosell", { "auto sell", "autosell", "sell all" } },
    { "autoequip", { "auto equip", "equip best", "autoequip" } },
    { "fly", { "fly", "flight" } },
    { "speed", { "speed", "walkspeed", "walk speed", "jump power", "jumppower" } },
    { "noclip", { "noclip", "no clip" } },
    { "teleport", { "teleport", "tp to", " tp", "goto", "go to" } },
    { "godmode", { "god mode", "godmode", "invincib", "no damage", "infinite health" } },
    { "infinitejump", { "infinite jump", "inf jump", "infjump" } },
    { "dupe", { "dupe", "duplicate" } },
    { "trade", { "trade", "freeze trade" } },
    { "visual", { "fov", "fullbright", "full bright", "no fog", "nofog", "xray", "x-ray" } },
    { "settings", { "setting", "config", "keybind", "save", "load", "theme", "destroy ui", "unload", "menu" } },
}
local function categoryOf(label)
    local l = " " .. string.lower(tostring(label or "")) .. " "
    for _, entry in CATEGORY_WORDS do
        for _, w in entry[2] do
            if string.find(l, w, 1, true) then
                return entry[1]
            end
        end
    end
    return "misc"
end
-- ── Device, worked out once ─────────────────────────────────────────────────────
local function device()
    local platform, input = "computer", "keyboard"
    pcall(function()
        if GuiService:IsTenFootInterface() then
            platform, input = "console", "gamepad"
        elseif UserInputService.VREnabled then
            platform, input = "vr", "vr"
        elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
            local size = clone(Workspace.CurrentCamera).ViewportSize
            platform = if math.min(size.X, size.Y) >= 600 then "tablet" else "phone"
            input = "touch"
        end
    end)
    local screen, quality, locale, offset = "unknown", 0, "unknown", 0
    pcall(function()
        local s = clone(Workspace.CurrentCamera).ViewportSize
        local w = math.max(s.X, s.Y)
        screen = if w < 900 then "s" elseif w < 1400 then "m" elseif w < 2000 then "l" else "xl"
    end)
    pcall(function()
        quality = clone(UserSettings():GetService("UserGameSettings")).SavedQualityLevel.Value
    end)
    pcall(function()
        locale = string.sub(tostring(localPlayer().LocaleId), 1, 16)
    end)
    pcall(function()
        -- Minutes from UTC, from the player's own clock.
        local now = os.time()
        local u, l = os.date("!*t", now), os.date("*t", now)
        offset = math.floor((os.time(l) - os.time(u)) / 60 + 0.5)
    end)
    return { platform, input, screen, quality, locale, offset }
end
-- ── Kick reasons, made safe here (names and numbers out) ──────────────────────
-- Player names in the server, longest first, swapped for <player>.
local function withoutNames(text)
    pcall(function()
        local names = {}
        for _, p in Players:GetPlayers() do
            table.insert(names, p.Name)
            table.insert(names, p.DisplayName)
        end
        table.sort(names, function(a, b)
            return #a > #b
        end)
        for _, n in names do
            if #n >= 3 then
                text = string.gsub(text, string.gsub(n, "%p", "%%%0"), "<player>")
            end
        end
    end)
    return text
end
-- An element or tab name as sent: the script's own words, with rich text tags, player names
-- and numbers taken out, so a label like "Welcome, Name" or "Coins: 1200" carries nothing personal.
local function cleanLabel(label, max)
    local text = string.gsub(tostring(label or ""), "<[^>]*>", "")
    text = withoutNames(text)
    text = string.gsub(text, "%d+", "#")
    text = string.gsub(text, "%s+", " ")
    text = string.match(text, "^%s*(.-)%s*$") or ""
    return string.sub(text, 1, max or 60)
end
local function kickTemplate(message)
    local text = withoutNames(tostring(message or ""))
    text = string.gsub(text, "%d+", "#")
    text = string.gsub(text, "%s+", " ")
    text = string.sub(text, 1, 160)
    local l = string.lower(text)
    local category = "game"
    if string.find(l, "ban") then
        category = "ban"
    elseif
        string.find(l, "exploit")
        or string.find(l, "cheat")
        or string.find(l, "hack")
        or string.find(l, "detect")
        or string.find(l, "suspicious")
        or string.find(l, "unusual")
        or string.find(l, "anti")
    then
        category = "anticheat"
    elseif string.find(l, "idle") or string.find(l, "afk") or string.find(l, "inactiv") then
        category = "idle"
    elseif
        string.find(l, "shut")
        or string.find(l, "restart")
        or string.find(l, "server")
        or string.find(l, "update")
    then
        category = "server"
    end
    return text, category, hash16(l)
end
-- ── The instance ────────────────────────────────────────────────────────────────
local SIA = {}
SIA.__index = SIA
local function randomHex(n)
    local t = {}
    for i = 1, n do
        t[i] = string.format("%x", math.random(0, 15))
    end
    return table.concat(t)
end
function SIA.new(opts)
    local self = setmetatable({}, SIA)
    self._token = opts.token
    self._lib = { tostring(opts.lib or "other"), tostring(opts.libVersion or "") }
    self._theme = if opts.theme ~= nil then string.sub(tostring(opts.theme), 1, 32) else nil
    self._tabs = {} -- tab index -> { name, sent }
    self._sections = {} -- tab index -> the current section heading
    self._subtitle = if opts.subtitle ~= nil then opts.subtitle else nil
    self._script = opts.script or {}
    self._run = randomHex(16)
    self._seq = 0
    self._start = os.clock()
    self._elements = {} -- id -> {type, tab, category, uses, onSince, onSeconds, value, seen, rage, lastUse, presses}
    self._order = {} -- element ids in creation order, for the fingerprint
    self._ordered = {}
    self._session = { inView = 0, viewSince = os.clock(), minimised = 0, reopened = 0, closed = false, idle = 0 }
    self._lastInput = os.clock()
    self._lastUsed = nil
    self._lastUsedAt = 0
    self._errors = 0
    self._events = {}
    self._key = { 0, 0, 0, 0, 0 }
    self._keyAwaySince = nil
    -- opts.request and opts.config are for tests: the executor's request function and the
    -- server's settings, given rather than found. opts.manual skips the timers and watchers,
    -- so a test drives _flush itself.
    self._request = opts.request or httpRequest
    self._disabled = self._request == nil
    self._config = nil
    self._detail = false
    self._fps = 0
    pcall(function()
        self._device = device()
    end)
    if opts.config then
        self:_apply(opts.config)
    end
    if not self._disabled and not opts.manual then
        task.spawn(function()
            self:_start_()
        end)
    end
    return self
end
function SIA:_apply(cfg)
    if type(cfg) ~= "table" or cfg.on == false then
        self._disabled = true
        return false
    end
    self._config = cfg
    self._detail = math.random() < (tonumber(cfg.detail) or 0.1)
    return true
end
function SIA:_start_()
    if not self._config then
        local cfg
        pcall(function()
            local res = self._request({ Url = ENDPOINT .. "/v1/config?k=" .. self._token, Method = "GET" })
            cfg = HttpService:JSONDecode(res.Body)
        end)
        if not self:_apply(cfg) then
            return
        end
    end
    local cfg = self._config
    -- Outside the sample (config "sample", 0..1): the run sends its first batch, to be counted,
    -- and nothing more. Feature use and sessions come from the sampled runs.
    if not self:_inSample() then
        self:_startBatch()
        self._disabled = true
        return
    end
    -- Input, for idle stretches and farm detection.
    pcall(function()
        connect(UserInputService.InputBegan, function()
            local now = os.clock()
            if now - self._lastInput > 60 then
                self._session.idle += now - self._lastInput
            end
            self._lastInput = now
        end)
        connect(UserInputService.WindowFocusReleased, function()
            self:_viewStop()
            if self._keyAwaySince == nil and self._key[2] == 1 and self._key[5] == 0 then
                self._keyAwaySince = os.clock()
            end
        end)
        connect(UserInputService.WindowFocused, function()
            self._session.viewSince = os.clock()
            if self._keyAwaySince then
                self._key[3] += os.clock() - self._keyAwaySince
                self._keyAwaySince = nil
            end
        end)
    end)
    pcall(function()
        connect(localPlayer().OnTeleport, function(state)
            if state == Enum.TeleportState.Started then
                self:_flush(true)
            end
        end)
    end)
    self:_watchKicks()
    self:_startBatch()
    self:_waitFor(tonumber(cfg.firstBatch) or 60)
    while not self._disabled and not self._session.closed do
        self:_sampleFrames()
        self:_flush(false)
        self:_waitFor(tonumber(cfg.every) or 300)
    end
end
-- Waits up to `seconds`, waking every few to stop early once the run is off or closed, so a
-- disabled client lets go of its thread instead of sleeping out a five-minute wait.
-- Whether this run reports past its first batch (config "sample"); one outside it is marked
-- count-only and sends no detail.
function SIA:_inSample()
    local sample = tonumber(self._config and self._config.sample) or 1
    self._countOnly = math.random() >= sample
    if self._countOnly then
        self._detail = false
    end
    return not self._countOnly
end
-- A run counts the moment it starts (owner, 9 Nov 2026): a first, small batch goes now,
-- before any wait, so a player who leaves within seconds is still counted. The config can
-- turn it off ("start": false).
function SIA:_startBatch()
    if self._config and self._config.start ~= false then
        self:_flush(false)
    end
end
function SIA:_waitFor(seconds)
    local left = seconds
    while left > 0 and not self._disabled and not self._session.closed do
        local step = math.min(left, 5)
        task.wait(step)
        left -= step
    end
end
function SIA:_viewStop()
    if self._session.viewSince then
        self._session.inView += os.clock() - self._session.viewSince
        self._session.viewSince = nil
    end
end
-- Five seconds of frame times into two numbers: no table made per frame.
function SIA:_sampleFrames()
    pcall(function()
        local frames, total = 0, 0
        local conn = connect(RunService.RenderStepped, function(dt)
            frames += 1
            total += dt
        end)
        task.wait(5)
        conn:Disconnect()
        if total > 0 then
            self._fps = math.floor(frames / total + 0.5)
        end
    end)
end
-- A section heading: elements made on that tab after it sit under it.
function SIA:section(tab, name)
    pcall(function()
        self._sections[tonumber(tab) or 0] = name
    end)
end
-- Text the library shows with an element: a description line under it (Gen2).
function SIA:describe(id, text)
    pcall(function()
        local e = self._elements[id]
        if e and text and text ~= "" and e.description ~= text then
            e.description = text
            e.labelSent = false
        end
    end)
end
function SIA:element(kind, label, tab)
    local ok, id = pcall(function()
        local key = tostring(kind) .. "|" .. tostring(label) .. "|" .. tostring(tab or 0)
        local id = shortId(key)
        if not self._elements[id] then
            self._elements[id] = {
                type = tostring(kind),
                tab = tonumber(tab) or 0,
                category = categoryOf(label),
                label = label,
                labelSent = false,
                section = self._sections[tonumber(tab) or 0],
                uses = 0,
                onSince = nil,
                onSeconds = 0,
                value = 0,
                seen = false,
                rage = 0,
                presses = {},
            }
            table.insert(self._order, id)
        end
        return id
    end)
    return if ok then id else nil
end
function SIA:used(id, action, value)
    pcall(function()
        local e = id and self._elements[id]
        if not e then
            return
        end
        local now = os.clock()
        e.uses += 1
        e.seen = true
        if value ~= nil then
            self:state(id, value)
        end
        -- Rage: three presses on one element inside a second.
        table.insert(e.presses, now)
        if #e.presses > 3 then
            table.remove(e.presses, 1)
        end
        if #e.presses == 3 and e.presses[3] - e.presses[1] <= 1 then
            e.rage += 1
            e.presses = {}
        end
        self._lastUsed, self._lastUsedAt = id, now
        if self._detail and #self._ordered < MAX_ORDERED then
            table.insert(self._ordered, { math.floor(now - self._start), id, tostring(action or "use") })
        end
    end)
end
function SIA:state(id, value)
    pcall(function()
        local e = id and self._elements[id]
        if not e then
            return
        end
        local v = math.clamp(tonumber(value) or 0, 0, 1)
        if e.type == "toggle" then
            if v >= 1 and not e.onSince then
                e.onSince = os.clock()
            elseif v < 1 and e.onSince then
                e.onSeconds += os.clock() - e.onSince
                e.onSince = nil
            end
        end
        e.value = v
    end)
end
-- A tab's name, sent once like element labels.
function SIA:tabName(tab, name)
    pcall(function()
        local i = tonumber(tab)
        if i and not self._tabs[i] then
            self._tabs[i] = { name = name, sent = false }
        end
    end)
end
function SIA:tab(tab)
    pcall(function()
        for _, e in self._elements do
            if e.tab == tab then
                e.seen = true
            end
        end
    end)
end
function SIA:window(what)
    pcall(function()
        local s = self._session
        if what == "minimise" then
            s.minimised += 1
            self:_viewStop()
        elseif what == "restore" or what == "open" then
            if what == "restore" then
                s.reopened += 1
            end
            s.viewSince = s.viewSince or os.clock()
        elseif what == "close" then
            self:_viewStop()
            s.closed = true
            task.spawn(function()
                self:_flush(true)
            end)
        end
    end)
end
function SIA:keyScreen(what)
    pcall(function()
        local k = self._key
        if what == "shown" then
            k[1] = 1
        elseif what == "copied" then
            k[2] = 1
        elseif what == "attempt" then
            k[4] += 1
        elseif what == "accepted" then
            k[5] = 1
        end
    end)
end
function SIA:error(_id)
    self._errors += 1
end
function SIA:track(name)
    pcall(function()
        local n = string.lower(string.sub(tostring(name), 1, 32))
        n = string.gsub(n, "[^%w_.-]", "_")
        self._events[n] = (self._events[n] or 0) + 1
    end)
end
function SIA:disable()
    self._disabled = true
end
-- ── Kicks: the Roblox error prompt, read once ───────────────────────────────────
function SIA:_watchKicks()
    task.spawn(function()
        local CoreGui = service("CoreGui")
        for _ = 1, 7200 do
            task.wait(1)
            if self._disabled then
                return
            end
            local prompt
            pcall(function()
                prompt = CoreGui.RobloxPromptGui.promptOverlay:FindFirstChild("ErrorPrompt")
            end)
            if prompt then
                local message = ""
                pcall(function()
                    message = prompt.MessageArea.ErrorFrame.ErrorMessage.Text
                end)
                -- Roblox ends the message with "(Error Code: 267)"; a number
                -- earlier on may be a player's name, so the last one counts.
                local code = tonumber(string.match(message, "(%d%d%d+)%)?%s*$"))
                    or tonumber(string.match(message, "[Cc]ode%s*:?%s*(%d+)"))
                    or 0
                local template, category, hash = kickTemplate(message)
                local on = {}
                for id, e in self._elements do
                    if e.onSince then
                        table.insert(on, id)
                    end
                end
                self._kick = {
                    c = code,
                    k = category,
                    h = hash,
                    w = template,
                    l = self._lastUsed,
                    a = if self._lastUsed then math.floor(os.clock() - self._lastUsedAt) else 0,
                    n = on,
                    s = math.floor(os.clock() - self._start),
                }
                self:_flush(true)
                return
            end
        end
    end)
end
-- ── Sending ─────────────────────────────────────────────────────────────────────
-- The window's title, with player names taken out: some scripts put the player's name in it
-- ("Speed Legends V1 | Name"), which would make it personal and split one script per player.
function SIA:_title()
    return withoutNames(tostring(self._script.name or ""))
end
function SIA:_fingerprint()
    local ids = table.clone(self._order)
    table.sort(ids)
    return hash16(self:_title() .. "|" .. table.concat(ids, ","))
end
function SIA:_flush(final)
    if self._disabled or not self._config then
        return
    end
    pcall(function()
        local now = os.clock()
        local s = self._session
        local inView = s.inView + (if s.viewSince then now - s.viewSince else 0)
        local idleNow = now - self._lastInput
        local totals, kept = {}, {}
        for id, e in self._elements do
            local onSeconds = e.onSeconds + (if e.onSince then now - e.onSince else 0)
            -- An element new since the last batch goes too, so its label arrives with its type and tab.
            if e.uses > 0 or e.seen or self._seq == 0 or not e.labelSent then
                table.insert(totals, {
                    id,
                    e.type,
                    e.tab,
                    e.category,
                    e.uses,
                    math.floor(onSeconds),
                    e.value,
                    if e.seen then 1 else 0,
                    e.rage,
                })
            end
            if final and self._detail then
                table.insert(kept, { id, e.value })
            end
            -- Totals are since the last batch.
            e.uses, e.rage, e.onSeconds = 0, 0, 0
            if e.onSince then
                e.onSince = now
            end
        end
        -- Labels and tab names go once each, in the first batch that has them.
        local labels, tabNames, extras = {}, {}, {}
        for id, e in self._elements do
            if not e.labelSent and #labels < 300 then
                e.labelSent = true
                table.insert(labels, { id, cleanLabel(e.label) })
                if e.section or e.description then
                    table.insert(extras, {
                        id,
                        if e.section then cleanLabel(e.section) else "",
                        if e.description then cleanLabel(e.description, 140) else "",
                    })
                end
            end
        end
        for i, t in self._tabs do
            if not t.sent then
                t.sent = true
                table.insert(tabNames, { i, cleanLabel(t.name) })
            end
        end
        local events = {}
        for name, n in self._events do
            table.insert(events, { name, n })
        end
        self._events = {}
        local g = { game.PlaceId, game.GameId, 0 }
        pcall(function()
            g[3] = game.PlaceVersion
        end)
        local userId = 0
        pcall(function()
            userId = localPlayer().UserId
        end)
        local ex, exv = "unknown", ""
        pcall(function()
            local a, b = identifyexecutor()
            ex, exv = tostring(a or "unknown"), tostring(b or "")
        end)
        local body = {
            v = FORMAT,
            k = self._token,
            s = self._run,
            q = self._seq,
            u = if userId > 0 then userId else nil,
            g = g,
            x = { ex, exv },
            l = self._lib,
            c = { i = self._script.id, t = self._script.token, f = self:_fingerprint(), n = self:_title() },
            d = self._device,
            f = if self._detail then 1 else 0,
            co = if self._countOnly then 1 else nil,
            e = {
                math.floor(now - self._start),
                math.floor(inView),
                s.minimised,
                s.reopened,
                if s.closed then 1 else 0,
                math.floor(s.idle + (if idleNow > 60 then idleNow else 0)),
                if idleNow > 7200 then 1 else 0,
            },
            t = totals,
            o = if self._detail then self._ordered else nil,
            z = if #kept > 0 then kept else nil,
            kk = self._kick,
            ks = if self._key[1] == 1 then self._key else nil,
            h = { self._errors, self._fps or 0 },
            ev = if #events > 0 then events else nil,
            lb = if #labels > 0 then labels else nil,
            tn = if #tabNames > 0 then tabNames else nil,
            th = if self._seq == 0 then self._theme else nil,
            sb = if self._seq == 0 and self._subtitle then cleanLabel(self._subtitle) else nil,
            ex = if #extras > 0 then extras else nil,
        }
        self._seq += 1
        self._ordered = {}
        self._errors = 0
        self._kick = nil
        local json = HttpService:JSONEncode(body)
        task.spawn(function()
            pcall(function()
                local res = self._request({
                    Url = ENDPOINT .. "/v1/batch",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = json,
                })
                -- The server can say stop (a revoked token): stop for this run.
                if res and res.StatusCode == 403 then
                    self._disabled = true
                end
            end)
        end)
    end)
end
-- For tests.
SIA._kickTemplate = kickTemplate
SIA._categoryOf = categoryOf
return SIA
end
__ensureNode("Rayfield/utility/textMetrics")
__factories["Rayfield/utility/textMetrics"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local variables = require(script.Parent.variables)
local textService = variables.textService
local textMetrics = {}
-- Width (px) a string renders at for a given font+size, cached since GetTextBoundsAsync
-- yields. Elements use this to report how much room they need before they'd overlap,
-- so a horizontal group can decide how many fit per row.
local widthCache: { [string]: number } = {}
local widthCacheCount = 0
local widthCacheCap = 1024 -- dynamic labels (a live stat) would otherwise grow this forever
local function getTextBounds(params: GetTextBoundsParams): unknown
    local ok, bounds = pcall(function()
        return textService:GetTextBoundsAsync(params)
    end)
    return if ok then bounds else nil
end
local function boundAxis(bounds: unknown, axis: "X" | "Y"): number?
    if typeof(bounds) == "Vector2" then
        return if axis == "X" then bounds.X else bounds.Y
    end
    if type(bounds) == "table" and type((bounds :: any)[axis]) == "number" then
        return (bounds :: any)[axis]
    end
    return nil
end
function textMetrics.textWidth(font: Font, size: number, text: any): number
    text = tostring(text)
    -- Style is part of the key: italic and normal measure differently
    local key = tostring(font.Family)
        .. "|"
        .. tostring(font.Weight)
        .. "|"
        .. tostring(font.Style)
        .. "|"
        .. tostring(size)
        .. "|"
        .. text
    local cached = widthCache[key]
    if cached then
        return cached
    end
    local params = Instance.new("GetTextBoundsParams")
    params.Text = text
    params.Font = font
    params.Size = size
    params.Width = math.huge
    local measuredWidth = boundAxis(getTextBounds(params), "X")
    if not measuredWidth then
        -- rough fallback for this call only. never cached, so a transient failure doesnt
        -- lock in a wrong width for the string forever. count characters, not bytes, or
        -- anything non-ascii measures far too wide. utf8.len is nil on malformed input.
        local length = utf8.len(text) or #text
        return math.ceil(size * 0.55 * length)
    end
    local width = math.ceil(measuredWidth)
    if widthCacheCount >= widthCacheCap then
        widthCache = {}
        widthCacheCount = 0
    end
    widthCache[key] = width
    widthCacheCount += 1
    return width
end
-- Height (px) wrapped text needs at a fixed width. The vertical counterpart to textWidth,
-- used by notifications to size their card. Not cached: notification copy is one-shot.
function textMetrics.textHeight(font: Font, size: number, text: any, width: number): number
    local params = Instance.new("GetTextBoundsParams")
    params.Text = tostring(text)
    params.Font = font
    params.Size = size
    params.Width = width
    local measuredHeight = boundAxis(getTextBounds(params), "Y")
    return if measuredHeight then math.ceil(measuredHeight) else size
end
return textMetrics
end
__ensureNode("Rayfield/utility/valueEvents")
__factories["Rayfield/utility/valueEvents"] = function(script, require)
--!nonstrict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local valueEvents = {}
local supported =
    { Toggle = true, Slider = true, Dropdown = true, Input = true, Keybind = true, ColorPicker = true, Custom = true }
local function copy(value)
    return if typeof(value) == "table" then table.clone(value) else value
end
local function same(a, b)
    if typeof(a) ~= "table" or typeof(b) ~= "table" then
        return a == b
    end
    if #a ~= #b then
        return false
    end
    for index, item in a do
        if b[index] ~= item then
            return false
        end
    end
    return true
end
local function connect(listeners, callback)
    assert(type(callback) == "function", "Expected a change callback")
    local connection = { Connected = listeners ~= nil }
    function connection:Disconnect()
        if self.Connected then
            self.Connected = false
            table.remove(listeners, table.find(listeners, self))
            self.callback = nil
            listeners = nil
        end
    end
    if listeners then
        connection.callback = callback
        table.insert(listeners, connection)
    end
    return connection
end
local function onChanged(element, callback)
    local state = element._valueEvents
    return connect(state and state.listeners, callback)
end
-- Dependencies must follow silent changes too, including changes to locked controls.
function valueEvents.observe(element, callback)
    local state = element._valueEvents
    return connect(state and state.observers, callback)
end
function valueEvents.isDefault(element)
    local state = element._valueEvents
    return state and state.defaultAlpha == element.alpha and same(state.default, element._desiredValue or element.value)
end
local function reset(element, silent)
    local state = element._valueEvents
    if not state then
        return
    end
    if element.__type == "ColorPicker" then
        element.alpha = state.defaultAlpha
    end
    local setter = element._resetValue or element.Set
    setter(element, copy(state.default), silent)
end
function valueEvents.attach(element)
    if not supported[element.__type] or element._valueEvents then
        return
    end
    element._valueEvents = {
        default = copy(element._desiredValue or element.value),
        defaultAlpha = element.alpha,
        previous = copy(element.value),
        alpha = element.alpha,
        listeners = {},
        observers = {},
    }
    element.Reset = reset
    element.OnChanged = onChanged
end
function valueEvents.changed(element, silent)
    local state = element._valueEvents
    if not state or (state.alpha == element.alpha and same(state.previous, element.value)) then
        return
    end
    state.previous = copy(element.value)
    state.alpha = element.alpha
    local value = state.previous
    if element.__type == "Dropdown" and not element.multiSelect then
        value = value[1]
    end
    local alpha = state.alpha
    -- A listener can disconnect itself or another listener during dispatch.
    if #state.observers > 0 then
        for _, connection in table.clone(state.observers) do
            if connection.Connected then
                connection.callback(copy(value), alpha)
            end
        end
    end
    if not silent and #state.listeners > 0 then
        for _, connection in table.clone(state.listeners) do
            if connection.Connected then
                if element.__type == "ColorPicker" then
                    element.window:_runGuarded(element, connection.callback, value, alpha)
                else
                    element.window:_runGuarded(element, connection.callback, copy(value))
                end
            end
        end
    end
end
function valueEvents.detach(element)
    local state = element._valueEvents
    if not state then
        return
    end
    element._valueEvents = nil
    for _, listeners in { state.observers, state.listeners } do
        while #listeners > 0 do
            listeners[#listeners]:Disconnect()
        end
    end
end
return valueEvents
end
__ensureNode("Rayfield/utility/variables")
__factories["Rayfield/utility/variables"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
local runtime = require(script.Parent.runtime)
local constants = require(script.Parent.constants)
local log = require(script.Parent.log)
local fileSystemManager = require(script.Parent.filesystemManager)
local assetResolver = require(script.Parent.assetResolver)
local fontManager = require(script.Parent.fontManager)
type RuntimeState = runtime.RuntimeState
type FileSystemManager = fileSystemManager.FileSystemManager
type AssetResolver = assetResolver.AssetResolver
type FontManager = fontManager.FontManager
export type VariablesState = RuntimeState & {
    fallbackFont: Font,
    fileSystemManager: FileSystemManager,
    assetResolver: AssetResolver,
    fontManager: FontManager,
    setFallbackFont: (font: Enum.Font | Font) -> (),
    brandFont: (weight: Enum.FontWeight?) -> Font,
}
local variables = table.clone(runtime) :: VariablesState
log.setSecureModeSource(function()
    return variables.secureMode
end)
-- built-in stand-in shown in secure mode until the real brand faces download. a dev can override
-- it per window with the FallbackFont prop (see setFallbackFont); defaults to BuilderSans.
variables.fallbackFont = Font.fromEnum(Enum.Font.BuilderSans)
variables.fileSystemManager = fileSystemManager.new()
variables.assetResolver =
    assetResolver.new(true, assetResolver.Enum.AssetDownloadUrl.RoProxyDownloadUrl) :: AssetResolver
variables.fontManager = fontManager.new(
    variables.fileSystemManager:getAssetsFolder("fonts"),
    false,
    true,
    assetResolver.Enum.AssetDownloadUrl.RoProxyDownloadUrl,
    {
        saveToDisk = true,
        skipCache = false,
        fallbackFont = variables.fallbackFont,
    }
) :: FontManager
-- let a dev pick the stand-in font, as an Enum.Font or a ready Font. keeps the font managers
-- own fallback in step so the swap check in init still lines up.
function variables.setFallbackFont(font: Enum.Font | Font)
    if typeof(font) == "EnumItem" then
        font = Font.fromEnum(font)
    end
    if typeof(font) == "Font" then
        variables.fallbackFont = font
        variables.fontManager.defaultOptions.fallbackFont = font
    end
end
-- brand font at a weight, non-blocking. normal mode streams the family id direct; secure mode
-- shows the fallback until the real faces download and swap in (see init).
function variables.brandFont(weight: Enum.FontWeight?): Font
    if variables.secureMode then
        return Font.new(variables.fallbackFont.Family, weight)
    end
    return Font.new(constants.fontAsset, weight)
end
return variables
end
__ensureNode("Rayfield/utility/windowSizing")
__factories["Rayfield/utility/windowSizing"] = function(script, require)
--!strict
-- Copyright (c) 2026 Corridon Capital
-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.
-- Picks the window size for a given screen. Each layout has its own ideal shape and its own
-- idea of which axis matters: the top-tab window is portrait and defends its height, the
-- sidebar window is landscape and defends its width. Anything roomy keeps the ideal untouched.
local layouts = require(script.Parent.layouts)
local windowSizing = {}
export type Profile = {
    -- The size we ship on a roomy screen, and the smallest we'll shrink to on a tiny one. The
    -- minimum is a floor, not a guarantee: a screen too small to hold it gets a window that
    -- fits instead.
    defaultSize: Vector2,
    minSize: Vector2,
    -- Most of the screen we'll ever take, per axis, plus a pixel floor so a huge display still
    -- gets a margin. Fractions rather than a flat inset: a fixed margin only ever bites on the
    -- small screens least able to afford it, which is how a phone ended up filled top to bottom
    -- while half its width sat unused.
    -- plain numbers, not a Vector2: its components are 32 bit, so 0.70 would come back as
    -- 0.69999998 and the cap would sit a pixel under what it says on some screens
    maxOccupancyX: number,
    maxOccupancyY: number?,
    marginFloorX: number,
    marginFloorY: number,
    -- Room to leave above a centred window for the Roblox topbar. Where this is set it takes
    -- the place of a vertical fraction: it is the thing the fraction was standing in for, and
    -- it does not give away half a phone screen to express it.
    topbarClearance: number?,
    -- How wide the window is ever allowed to read against its own height, and (sidebar only)
    -- how narrow, so a landscape window never turns portrait on the way down.
    maxAspectRatio: number,
    minAspectRatio: number?,
    -- top only: when a short screen forces the height down, the window earns a little width
    -- back. Scales with the height actually lost, so a screen tall enough keeps the ideal width.
    widthCompensation: number?,
    chromeHeight: number,
}
-- Below this, either axis is a viewport we dont believe - a camera mid-init or a stray 1x1
-- report. Sizing off one would pin the window at its floor for the session, so take the
-- default and let the caller's reconcile correct it once the screen reports properly.
local minPlausibleViewport = 200
local profiles = {
    top = {
        defaultSize = Vector2.new(475, 500),
        minSize = Vector2.new(300, 285),
        -- Height is bounded by the topbar rather than by a fraction. A flat 70% was chosen so a
        -- centred window cleared the Roblox topbar, but on a phone that gave away far more than
        -- the topbar needs: 273px of a 390px screen, leaving four rows of content. Asking for
        -- the clearance directly keeps the same gap above and hands the rest back. On a big
        -- screen nothing changes, because the ideal height caps it long before this does.
        maxOccupancyX = 0.86,
        topbarClearance = 36,
        marginFloorX = 24,
        marginFloorY = 28,
        -- A landscape phone leaves plenty of width spare, and the window could not reach it:
        -- at a phone's height the aspect ceiling bound the width long before the screen did.
        -- Both are raised together so a short screen gets a usably wide window, while a roomy
        -- one is untouched - the compensation only applies once height has actually been lost.
        maxAspectRatio = 2.3,
        widthCompensation = 130,
        chromeHeight = layouts.top.chromeHeight,
    } :: Profile,
    sidebar = {
        defaultSize = Vector2.new(880, 560),
        -- the floor sits where a rail plus a usable card still fit, in the same band the other
        -- landscape libraries settle on rather than something we invented.
        minSize = Vector2.new(560, 350),
        -- the mirror of the portrait window: width is what the layout is for, so it takes more
        -- of the screen across. The vertical cap is looser than the top layout's because a
        -- phone held landscape is short, and a rail of tabs needs the height to be worth using.
        maxOccupancyX = 0.94,
        maxOccupancyY = 0.88,
        marginFloorX = 20,
        marginFloorY = 24,
        maxAspectRatio = 2.6,
        minAspectRatio = 1.15,
        chromeHeight = layouts.sidebar.chromeHeight,
    } :: Profile,
}
function windowSizing.profile(mode: layouts.Mode?): Profile
    if mode == "sidebar" then
        return profiles.sidebar
    end
    return profiles.top
end
-- The page a window of this height can show. Nil height means the window hasn't been sized yet,
-- so answer with the smallest page there can be rather than nothing.
function windowSizing.pageHeight(windowHeight: number?, mode: layouts.Mode?): number
    local profile = windowSizing.profile(mode)
    local height = if windowHeight and windowHeight > 0 then windowHeight else profile.minSize.Y
    return math.max(height - profile.chromeHeight, 0)
end
-- How much height this screen will give. Whichever bound the profile declares applies; a
-- profile with both gets the tighter of the two.
local function availableHeight(profile: Profile, viewportY: number): number
    local limit = viewportY - profile.marginFloorY
    if profile.topbarClearance then
        limit = math.min(limit, viewportY - profile.topbarClearance * 2)
    end
    if profile.maxOccupancyY then
        limit = math.min(limit, viewportY * profile.maxOccupancyY)
    end
    return limit
end
-- How much of an axis we had to give up, 0 on a screen big enough and 1 once pinned to the floor.
local function deficit(actual: number, ideal: number, floor: number): number
    return math.clamp((ideal - actual) / (ideal - floor), 0, 1)
end
-- Portrait: settle the height first and buy a slice of width back for whatever it cost.
local function fitVertical(profile: Profile, availableX: number, availableY: number): UDim2
    -- the floor gives way to the screen: a viewport too small to hold it gets a smaller window
    -- rather than one hanging off the edge, so the occupancy caps hold at every size. settle the
    -- height to whole pixels first, so the aspect cap is measured against the height we ship
    -- rather than a fraction that rounds away underneath it.
    local height = math.floor(math.min(math.clamp(availableY, profile.minSize.Y, profile.defaultSize.Y), availableY))
    local lost = deficit(height, profile.defaultSize.Y, profile.minSize.Y)
    local width = math.max(profile.defaultSize.X + (profile.widthCompensation :: number) * lost, profile.minSize.X)
    -- the screen and the aspect ceiling are the hard limits, so they are applied after the
    -- floor has lifted the width: a minimum that can push back past a cap is not a cap.
    -- floor, not round: rounding up can carry the result back past those same limits.
    return UDim2.fromOffset(math.floor(math.min(width, availableX, height * profile.maxAspectRatio)), height)
end
-- Landscape: settle the width first, then take whatever height the screen allows without
-- letting the window read portrait.
local function fitHorizontal(profile: Profile, availableX: number, availableY: number): UDim2
    local width = math.min(math.clamp(availableX, profile.minSize.X, profile.defaultSize.X), availableX)
    local height = math.min(math.clamp(availableY, profile.minSize.Y, profile.defaultSize.Y), availableY)
    -- a tall screen doesn't make this a tall window, and a short one narrows it rather than
    -- stretching it into a letterbox. Height gives way first, so the layout keeps the width it
    -- exists for wherever the screen can afford it.
    -- the height settles to whole pixels before the width is capped against it, so the ceiling
    -- holds against the height we ship rather than the fraction it came from.
    height = math.floor(math.min(height, width / (profile.minAspectRatio :: number)))
    width = math.floor(math.min(width, height * profile.maxAspectRatio))
    return UDim2.fromOffset(width, height)
end
function windowSizing.fit(viewport: Vector2?, mode: layouts.Mode?): UDim2
    local profile = windowSizing.profile(mode)
    if not viewport or viewport.X < minPlausibleViewport or viewport.Y < minPlausibleViewport then
        return UDim2.fromOffset(profile.defaultSize.X, profile.defaultSize.Y)
    end
    local availableX = math.min(viewport.X * profile.maxOccupancyX, viewport.X - profile.marginFloorX)
    local availableY = availableHeight(profile, viewport.Y)
    if profile.minAspectRatio then
        return fitHorizontal(profile, availableX, availableY)
    end
    return fitVertical(profile, availableX, availableY)
end
return windowSizing
end
return __require(__nodes['Rayfield'])
end)()
if type(setthreadidentity) == 'function' then pcall(setthreadidentity, 8) end
-- --------
-- 2/3: HEADLESS MAX-EVOLVE ENGINE (v13.0)
-- --------
local __engOk, __engErr = xpcall(function()
	local STATE = __aioSTATE
-- Anime Pixel Legends — Max-Speed Progression & Evolution Engine
-- Built for Real executor (live-reload safe, standalone safe)
-- Eliminates 5s Story AutoDelay via instant Battle.OnClientEvent chaining,
-- automates all power multipliers (dupes, summons, gear, crests, pets, ramen,
-- tavern, claims, scrolls, skill tree) and auto-awakens fighters at Lv 60.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = pcall(function() return game:GetService("VirtualUser") end) and game:GetService("VirtualUser") or nil

local LocalPlayer = Players.LocalPlayer
local setIdentity = setthreadidentity

-- ============================================================================
-- CONFIGURATION (Edit and live-reload anytime!)
-- ============================================================================
local CONFIG = {
	Enabled = true,

	-- Battle & Speed
	AutoSettings = true,       -- Max battle speed, auto specials, disable cut-ins/shake/flash
	AutoBattle = true,         -- Zero-delay Story Push + Solo Raid / Boss-Stage Turbo Farm
	AutoSoloRaid = true,       -- When blocked on Story & Pwr>=24k, solo farm whichever raid pays the most per second (usually Normal, not the hardest!)
	AbyssPowerMargin = 1.6,    -- Only try Abyss at this multiple of the boss's real recommended power (Pwr 157k and 182k both lost to Rec 135k, ~40s each)
	SoloRaidInitialWins = 10,  -- Grab first 10 Solo Raids (raid10 + initial Tier-10 gear) once Pwr>=35k, then push Hard/Nightmare Story & Raid on walls!
	AutoLevel25Sprint = true,  -- While Account Lv < 25 (Solo Raids give 0 Account XP!), farm fastest Player-XP/sec Story stage to unlock CONTRACTQUEEN (+50k gems, +15k ore, +500 crests!)
	SprintTargetLevel = 25,
	AutoWaveMilestones = true, -- Briefly push Infinite Waves when an unclaimed wave milestone (W30/50/75/100) is easily stompable (+25.5k gems + 11 eggs + Beast Egg!)
	AutoSecretBoss = true,     -- Automatically accept Secret Boss spawns
	AutoBossRush = true,       -- Run Tailed Beast Boss Rush when off cooldown & TeamPower >= 75k (Lv 72-92 beasts)
	BossRushMinPower = 75000,  -- Min TeamPower before attempting Boss Rush (backs off +15% power / 15m on partial clear)
	AutoWorldBoss = true,      -- Auto-rejoin global World Boss while alive to push Loot Bag thresholds (500k -> 5M -> 25M!)
	WorldBossMaxBags = 3,      -- Max Loot Bag tier to chase automatically per 6h epoch (1=500k, 2=5M, 3=25M, 4=100M, 5=250M)
	WorldBossMaxHitsPerBag = 20, -- Skip next bag tier if estimated fights needed exceeds this (keeps early accounts fast)
	AutoArenaSeason = true,    -- Auto-spend Arena Season tickets (+bonus tickets) vs weakest opponent (+40 tokens/win!)
	AutoGuildBoss = true,      -- Auto-hit daily Guild Boss (3/3 attempts) for gboss10/gkill5, loot bags & guild activity!
	AutoPixelmas = true,       -- Claim daily Pixelmas Frost Shard quests (incl. 1 daily Krampus win!) & spin Frost Crystals
	FarmKrampus = false,       -- Override Solo Raid with Winter Krampus (direct Ore + Frost Shards + Frost Chimera/Winter Egg spins)
	KrampusDiff = 1,           -- 1=NORMAL (fast Shards/Ore), 2=NIGHTMARE (Ore + R4 + glacier_leash), 3=ABYSS
	FarmPreferBossStages = true, -- Replay X-5 boss stages (20x KillXp + 200-500 gems + scrolls + boss gear)
	PushRetryPowerGain = 0.06, -- Retry a blocked Story stage once TeamPower grows by +6%

	-- Claims, Codes & Freebies
	AutoClaim = true,          -- Daily, missions, bonus, ALL milestones (incl. Collection/Index!), group, offline, tutorial
	AutoCodes = true,          -- Auto-redeem active promo codes as soon as account level qualifies!
	PromoCodes = {
		{ code = "CONTRACTQUEEN", minLevel = 25 }, -- +50,000 Gems, +15,000 Ore, +500 Crest Tokens at Lv 25!
		{ code = "MERRYCHRISTMAS", minLevel = 25 }, -- +250,000 Gems, +25,000 Ore, +2,500 Crest Tokens at Lv 25!
		{ code = "PIXELMAS", minLevel = 25 },      -- +50,000 Gems, +15,000 Ore, +500 Crest Tokens at Lv 25!
	},
	AutoFreeSummon = true,     -- Claim daily Free x10 summon whenever ready

	-- Summoning (uses x50 batches = 2.5x faster than x10, skips all reveal animations)
	AutoSummon = true,         -- Roll gems automatically for Mythics/Legendaries + dupes
	SummonGemReserve = 0,      -- Never summon below this many gems (the engine already holds gems for evolutions and gear on its own)
	SummonBanner = nil,        -- nil = Standard banner (builds pity + craftable Mythic medals)
	SummonTier = "normal",     -- "normal" (100/pull), "gold" (1500/pull), "diamond" (7500/pull)
	WaitForNewMythic = true,   -- Standard banner: only pull while the featured Mythic is one we don't own yet
	AutoCraftMythic = true,    -- Auto-craft best unowned Mythic (or +1 on main Mythic) when mythicTokens >= 10

	-- Team & Evolution
	AutoApplyDupes = true,     -- Convert all dupes into +1..+5 Grade (+8% HP/ATK per grade)
	AutoBuildTeam = true,      -- Auto-slot strongest 4-fighter progression team
	AutoTeamSynergy = true,    -- Factor Passives.TeamUps (+30%..+55% ATK/SP duos/trios) into team selection
	KeepOneHealer = true,      -- Keep at most 1 healer in team for survivability on hard stages
	KeepOneTank = true,        -- Lock 1 ready primary Tank (taunt + barrier + DR) so 3-DPS comps never kick out Phantom Knight!
	AutoScrolls = true,        -- Feed S/M/L XP scrolls to push team to Lv 60 -> Lv 80
	AutoAwaken = true,         -- Evolve at Lv 60. Mythics: 650 ore medal, or 6,000 Awaken Stones once those open
	AwakenBenchToo = true,     -- Evolve EVERY owned fighter, cheapest first. While any are left, gems go to evolutions BEFORE summons
	AutoSkillTree = true,      -- Auto-spend Skill Tree points once fighters hit Lv 80

	-- Power Multipliers
	AutoPets = true,           -- Hatch Pet & Beast eggs, fuse non-shiny/non-S dupes, equip best pet
	AutoCharms = true,         -- Auto-open Charm Capsules (Magic Knights + Christmas) & equip best +% HP/ATK Charm on active pet
	AutoGear = true,           -- Equip best 2 gear pieces per active fighter, upgrade with gems
	AutoLimitBreak = true,     -- FREE +5 -> +10 gear Limit Break using duplicate copies (0 gems!)
	AutoReforgeGear = true,    -- Zero-risk Blacksmith Ore reforging on equipped Legendary/Mythic+ gear
	ReforgeTargetTier = "S",   -- Steps A-Grade across all worn gear first, then pushes to S-Grade; never downgrades!
	ReforgeOreReserve = 2000,  -- Keep 2,000 Ore reserved for Mythic Awakening Medal crafting (650 ore each)
	GearUpgradeMinRarity = 3,  -- Upgrade Epic (3) and higher (+1 max for Common if no Epic+ yet)
	GearUpgradeGemReserve = 11000, -- Always keep 11k gems reserved for Awakenings (10k Legendary)
	AutoSalvageGear = true,    -- Salvage weak unequipped unlocked gear when bag fills up (protects LB dupes!)
	AutoOpenBags = true,       -- Auto-open Guild Loot Bags & World Boss Loot Bags
	AutoCrests = true,         -- Upgrade-only crest rolling on active team fighters (auto-escalates R2 -> R3 -> R4 Mythic -> R5 Secret!)
	CrestTargetRarity = 5,     -- Target ceiling: 2=Epic, 3=Legendary, 4=Mythic, 5=Secret (upgrades team evenly!)
	CrestTokenReserve = 0,     -- Tokens to keep in reserve
	AutoRamen = true,          -- Auto-cook & eat best speed/ATK/gems meal buff
	AutoTavern = true,         -- Collect & dispatch bench fighters on Tavern bounties
	AutoGuild = true,          -- Daily Guild Check-In (+10 tokens), Quests, Milestones, Chest, Boss Loot
	AutoTokenShop = true,      -- Spend Guild/Arena tokens on 5x Large XP Scrolls -> Crests -> Eggs -> Ore
	AutoBondFocus = true,      -- Auto-rotate Bond focus for fastest +5k/+15k/+25k Gems, Crests, Eggs & Scrolls
	AutoCraftGear = true,      -- Craft highest-reached map Legendary gear when frags >= 150

	-- System
	AntiAfk = true,
	HideResultPopups = true,   -- Auto-hide StoryResult modal so screen stays clean
	AntiLagMode = "balanced",  -- "off" | "balanced" (no FX/nums/postFX, keeps units visible) | "ultra" (AFK: hides stage + 3D render)
	Disable3DRender = false,   -- Turn off hidden 3D viewport render (keeps all 2D UI & Slopix Hub 100% live!)
	FpsCap = 0,                -- 0 = Uncapped, or 15 / 30 / 60 / 120 / 240 via setfpscap
	VerboseLog = true,
}

-- ============================================================================
-- LIVE-RELOAD SAFE LIFECYCLE & PERSISTENT TELEMETRY
-- ============================================================================
local genv = getgenv and getgenv() or _G

-- If running standalone (outside Real live-reload), tear down previous instance
if not STATE then
	if type(genv.__aplMaxEvolveStop) == "function" then
		pcall(genv.__aplMaxEvolveStop)
	end
	local alive = true
	local conns = {}
	local cleanups = {}
	STATE = {
		alive = function() return alive end,
		connect = function(sig, fn)
			local c = sig:Connect(fn)
			table.insert(conns, c)
			return c
		end,
		onCleanup = function(fn)
			table.insert(cleanups, fn)
		end,
	}
	genv.__aplMaxEvolveStop = function()
		alive = false
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		for _, fn in ipairs(cleanups) do pcall(fn) end
	end
end

genv.__aplMaxEvolveGen = (genv.__aplMaxEvolveGen or 0) + 1
local MY_GEN = genv.__aplMaxEvolveGen
local stopped = false

local function isAlive()
	return not stopped and genv.__aplMaxEvolveGen == MY_GEN and (not STATE or STATE.alive())
end

local function isRunning()
	return isAlive() and CONFIG.Enabled
end

genv.__aplMaxEvolveConfig = CONFIG

genv.__aplMaxEvolveStats = genv.__aplMaxEvolveStats or {
	startedAt = os.clock(),
	stagesCleared = 0,
	stagesFailed = 0,
	evolutions = 0,
	dupesApplied = 0,
	summons = 0,
	scrollsUsed = 0,
	petsHatched = 0,
	petsFused = 0,
	gearUpgrades = 0,
	gearSalvaged = 0,
	crestRolls = 0,
	tavernSent = 0,
	tavernCollected = 0,
	failedPower = {},      -- ["diff_stage"] = teamPower when last failed
	clearTimes = {},       -- ["diff_stage"] = smoothed seconds per clear
	lastAction = "init",
	mode = "init",
}
local STATS = genv.__aplMaxEvolveStats

local function log(msg)
	STATS.lastAction = msg
	if CONFIG.VerboseLog then
		print("[APL-MAX] " .. msg)
	end
end

-- ============================================================================
-- GAME MODULES & REMOTES
-- ============================================================================
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = ReplicatedStorage:WaitForChild("Client")

local Net = require(Shared:WaitForChild("Net"))
local Defs = require(Shared:WaitForChild("Defs"))
local Balance = require(Shared:WaitForChild("Balance"))
local Meta = require(Shared:WaitForChild("Meta"))
local Story = require(Shared:WaitForChild("Story"))
local Equip = require(Shared:WaitForChild("Equip"))
local Pets = require(Shared:WaitForChild("Pets"))
local Crests = require(Shared:WaitForChild("Crests"))
local Ramen = require(Shared:WaitForChild("Ramen"))
local Tavern = require(Shared:WaitForChild("Tavern"))
local SkillTree = require(Shared:WaitForChild("SkillTree"))
local Bond = require(Shared:WaitForChild("Bond"))
local TokenShop = require(Shared:WaitForChild("TokenShop"))
local BossRush = require(Shared:WaitForChild("BossRush"))
local Raid = require(Shared:WaitForChild("Raid"))
local WorldBoss = require(Shared:WaitForChild("WorldBoss"))
local Passives = require(Shared:WaitForChild("Passives"))
local Elements = require(Shared:WaitForChild("Elements"))
local ServerClock = require(Shared:WaitForChild("ServerClock"))
local _arenaMod = Shared:FindFirstChild("ArenaSeason")
local ArenaSeason = (_arenaMod and select(2, pcall(require, _arenaMod))) or nil
local _pixelmasMod = Shared:FindFirstChild("Pixelmas")
local Pixelmas = (_pixelmasMod and select(2, pcall(require, _pixelmasMod))) or nil
local _pixelFxMod = Client:FindFirstChild("PixelEffects")
local PixelEffects = (_pixelFxMod and select(2, pcall(require, _pixelFxMod))) or nil
local _guildMod = Shared:FindFirstChild("Guild")
local Guild = (_guildMod and select(2, pcall(require, _guildMod))) or nil
-- Update 4 systems. Optional, so the engine still loads if the game renames or drops one
local function optionalShared(name)
	local mod = Shared:FindFirstChild(name)
	local ok, result = pcall(function() return mod and require(mod) end)
	return ok and type(result) == "table" and result or nil
end
local AwakenStones = optionalShared("AwakenStones")
local ItemIndex = optionalShared("ItemIndex")
local Releases = optionalShared("Releases")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local PlayerData = require(Client:WaitForChild("PlayerData"))
local _screensFolder = Client:FindFirstChild("Screens")
local _bannerMod = Client:FindFirstChild("BannerUI")
	or (_screensFolder and _screensFolder:FindFirstChild("BannerUI"))
	or Client:FindFirstChild("BannerScenes")
local BannerUI = (_bannerMod and select(2, pcall(require, _bannerMod))) or nil
local function getFeaturedNow()
	if type(BannerUI) == "table" and type(BannerUI.FeaturedNow) == "function" then
		local ok, v = pcall(BannerUI.FeaturedNow)
		if ok then return v end
	end
	if type(Defs) == "table" and type(Defs.FeaturedNow) == "function" then
		local ok, v = pcall(Defs.FeaturedNow)
		if ok then return v end
	end
	return nil
end

-- Remotes
local RF_Claim = Net.Func("Claim")
local RF_Tutorial = Net.Func("Tutorial")
local RF_Roll = Net.Func("Roll")
local RF_Level = Net.Func("Level")
local RF_Evolve = Net.Func("Evolve")
local RF_Story = Net.Func("Story")
local RF_Gear = Net.Func("Gear")
local RF_Pet = Net.Func("Pet")
local RF_Crest = Net.Func("Crest")
local RF_Ramen = Net.Func("Ramen")
local RF_Tavern = Net.Func("Tavern")
local RF_Skill = Net.Func("Skill")
local RF_Secret = Net.Func("Secret")
local RF_Rush = Net.Func("Rush")
local RF_Raid = Net.Func("Raid")
local RF_WorldBoss = Net.Func("WorldBoss")
local RF_Guild = Net.Func("Guild")
local RF_TokenShop = Net.Func("TokenShop")
local RF_Bond = Net.Func("Bond")
local RF_Code = Net.Func("Code")
local _okAr, RF_ArenaSeason = pcall(Net.Func, "ArenaSeason")
if not _okAr then RF_ArenaSeason = nil end
local _okPc, RF_PixelmasClaim = pcall(Net.Func, "PixelmasClaim")
if not _okPc then RF_PixelmasClaim = nil end
local _okPx, RF_PixelmasCrystal = pcall(Net.Func, "PixelmasCrystal")
if not _okPx then RF_PixelmasCrystal = nil end

local RE_Setting = Net.Event("Setting")
local RE_SetTeam = Net.Event("SetTeam")
local RE_Battle = Net.Event("Battle")
local _okIx, RE_IndexOpened = pcall(Net.Event, "IndexOpened")
if not _okIx then RE_IndexOpened = nil end

local function safeInvoke(rf, ...)
	if not rf then return nil, "missing remote" end
	local args = table.pack(...)
	local ok, res = pcall(function()
		return rf:InvokeServer(table.unpack(args, 1, args.n))
	end)
	if not ok then
		return nil, res
	end
	return res
end

local function safeInvokeMulti(rf, ...)
	if not rf then return false, "missing remote" end
	local args = table.pack(...)
	return pcall(function()
		return rf:InvokeServer(table.unpack(args, 1, args.n))
	end)
end

local function safeFire(re, ...)
	local args = table.pack(...)
	pcall(function()
		re:FireServer(table.unpack(args, 1, args.n))
	end)
end

local function getData()
	return PlayerData.Get() or {}
end

local function waitSync()
	pcall(PlayerData.WaitForReplyData)
end

-- ============================================================================
-- RUNTIME STATE
-- ============================================================================
local battleState = {
	inStory = false,
	inSecret = false,
	inRush = false,
	inRaid = false,
	inWorldBoss = false,
	inGuildBoss = false,
	inArena = false,
	inWavePush = false,
	waveTarget = nil,
	wavePeak = 0,
	wavePushStartedAt = 0,
	stage = nil,
	diff = nil,
	stageStartedAt = 0,
	lastEventAt = os.clock(),
	pendingStoryStart = false,
	lastStoryCallAt = 0,
	lastTeamChangeAt = 0,
}

local initialSetupDone = false
local tutorialChecked = false
local dupesBusy = false
local lastSummonAt = 0
local lastSummonWait = 0
local upgradingBusy = false
local battleStarting = false

-- ============================================================================
-- 1. MAX-SPEED SETTINGS + ANTI-LAG / FPS BOOST (2D-UI AWARE & REVERSIBLE)
-- ============================================================================
STATE._origPerf = STATE._origPerf or nil
local function snapshotOrigPerf()
	if STATE._origPerf then return STATE._origPerf end
	local post = {}
	for _, eff in ipairs(Lighting:GetChildren()) do
		if eff:IsA("PostEffect") then
			post[eff] = eff.Enabled
		end
	end
	STATE._origPerf = {
		globalShadows = Lighting.GlobalShadows,
		fogEnd = Lighting.FogEnd,
		envDiffuse = Lighting.EnvironmentDiffuseScale,
		envSpecular = Lighting.EnvironmentSpecularScale,
		post = post,
	}
	return STATE._origPerf
end

local lastAppliedLagKey = nil
local function applyFpsCap(cap)
	cap = tonumber(cap) or CONFIG.FpsCap or 0
	CONFIG.FpsCap = cap
	if type(setfpscap) == "function" then
		pcall(setfpscap, cap > 0 and cap or 0)
	end
end

local function applyAntiLag(mode)
	mode = string.lower(tostring(mode or CONFIG.AntiLagMode or "off"))
	if mode ~= "off" and mode ~= "balanced" and mode ~= "ultra" then
		mode = "balanced"
	end
	CONFIG.AntiLagMode = mode
	local orig = snapshotOrigPerf()
	local isOn = (mode == "balanced" or mode == "ultra")
	local isUltra = (mode == "ultra")

	-- 1. Lighting & PostEffects (reversible)
	pcall(function()
		Lighting.GlobalShadows = isOn and false or orig.globalShadows
		Lighting.FogEnd = isOn and 9e9 or orig.fogEnd
		Lighting.EnvironmentDiffuseScale = isOn and 0 or orig.envDiffuse
		Lighting.EnvironmentSpecularScale = isOn and 0 or orig.envSpecular
		for eff, wasOn in pairs(orig.post or {}) do
			if eff and eff.Parent then
				eff.Enabled = (not isOn) and wasOn or false
			end
		end
	end)

	-- 2. Low render quality when Anti-Lag is active
	if isOn then
		pcall(function()
			local r = settings() and settings().Rendering
			if r then r.QualityLevel = Enum.QualityLevel.Level01 end
		end)
	end

	-- 3. Native Anime Pixel Legends FX toggle (PixelEffects.SetOpts + layer visibility)
	if type(PixelEffects) == "table" then
		if type(PixelEffects.SetOpts) == "function" then
			if isOn then
				pcall(PixelEffects.SetOpts, { fx = 1, nums = false, flash = false, shake = false })
			else
				local opts = getData().opts or {}
				pcall(PixelEffects.SetOpts, {
					fx = opts.fx or 2,
					nums = opts.nums ~= false,
					flash = opts.flash ~= false,
					shake = opts.shake ~= false,
				})
			end
		end
		local layers = PixelEffects.Layers
		if type(layers) == "table" then
			for _, lname in ipairs({ "back", "front", "top", "dim", "cut" }) do
				local inst = layers[lname]
				if typeof(inst) == "Instance" and inst:IsA("GuiObject") then
					inst.Visible = not isOn
				end
			end
			if typeof(layers.units) == "Instance" and layers.units:IsA("GuiObject") then
				layers.units.Visible = not isUltra
			end
			if typeof(layers.shaker) == "Instance" and layers.shaker:IsA("GuiObject") then
				layers.shaker.Visible = not isUltra
			end
		end
	end

	-- 4. RollBrawl Stage background / CutLayer (safe UI-only toggle)
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local rb = pg and pg:FindFirstChild("RollBrawl")
		if not rb then return end
		local stage = rb:FindFirstChild("Stage")
		local bg = stage and stage:FindFirstChild("Background")
		if bg and bg:IsA("GuiObject") then
			bg.Visible = not isUltra
		end
		local cut = rb:FindFirstChild("CutLayer")
		if cut and cut:IsA("GuiObject") then
			cut.Visible = not isOn
		end
	end)

	-- 5. Disable hidden 3D viewport render (keeps all 2D UI & Slopix Hub 100% live!)
	pcall(function()
		if type(RunService.Set3dRenderingEnabled) == "function" then
			local off3d = isUltra or (CONFIG.Disable3DRender == true)
			RunService:Set3dRenderingEnabled(not off3d)
		end
	end)

	local lagKey = mode .. "_" .. tostring(CONFIG.Disable3DRender == true) .. "_" .. tostring(CONFIG.FpsCap or 0)
	if lagKey ~= lastAppliedLagKey then
		lastAppliedLagKey = lagKey
		applyFpsCap(CONFIG.FpsCap)
		log(string.format("Anti-Lag set to [%s] | 3D Render: %s | FPS Cap: %s",
			string.upper(mode),
			(isUltra or CONFIG.Disable3DRender == true) and "OFF" or "ON",
			((tonumber(CONFIG.FpsCap) or 0) > 0) and tostring(CONFIG.FpsCap) or "Uncapped"))
	end
end

local lastSettingSyncAt = 0
local function applyMaxSpeedSettings()
	applyAntiLag(CONFIG.AntiLagMode)
	if not CONFIG.AutoSettings then return end
	if os.clock() - lastSettingSyncAt < 8 then return end
	lastSettingSyncAt = os.clock()
	local pd = getData()
	local maxSpd = Defs.MaxSpeed(pd)
	if pd.speed ~= maxSpd then
		safeFire(RE_Setting, "speed", maxSpd)
		log("Battle speed set to " .. tostring(maxSpd) .. "x")
	end
	if pd.auto == false then
		safeFire(RE_Setting, "auto", true)
	end
	local opts = pd.opts or {}
	local lowFx = (CONFIG.AntiLagMode == "balanced" or CONFIG.AntiLagMode == "ultra")
	local desiredOpts = {
		cutin = false,
		shake = false,
		flash = false,
		skipSummon = true,
		hideSummon = true,
		sbAuto = CONFIG.AutoSecretBoss,
		rushAuto = true,
	}
	if lowFx then
		desiredOpts.fx = 1
		desiredOpts.nums = false
	end
	for k, v in pairs(desiredOpts) do
		if opts[k] ~= v then
			-- Server expects table { key, value } (verified from Client.UI / MoreUI!)
			safeFire(RE_Setting, "opt", { k, v })
		end
	end
end

-- ============================================================================
-- 2. CLAIMS, TUTORIAL & FREE DAILY x10 SUMMON
-- ============================================================================
local lastClaimAt = 0
local indexClaimTriedAt = {}
local function runClaims(force)
	if not CONFIG.AutoClaim then return end
	local now = os.clock()
	if not force and now - lastClaimAt < 12 then return end
	lastClaimAt = now

	local pd = getData()
	-- Tutorial completion bonus (500 gems) - check once per session
	if not tutorialChecked then
		tutorialChecked = true
		if pd.tut ~= nil and pd.tut ~= 0 and pd.tut ~= true and pd.tut ~= "done" then
			local r = safeInvoke(RF_Tutorial, "done")
			if type(r) == "table" and r.ok and (tonumber(r.gems) or 0) > 0 then
				log("Completed tutorial! +" .. tostring(r.gems) .. " gems")
				waitSync()
			end
		end
	end

	-- Claim all ready rewards (daily, missions, bonus, milestones)
	local rAll = safeInvoke(RF_Claim, "all")
	if type(rAll) == "table" and rAll.ok then
		log("Claimed all available rewards!")
		waitSync()
	end

	-- Explicitly claim ALL ready Milestones (including sec=="index" Collection rewards skipped by Claim("all")!)
	pd = getData()
	if type(Meta.Milestones) == "table" and Meta.MilestoneProgress then
		for _, m in ipairs(Meta.Milestones) do
			if not isAlive() then break end
			if m.id and not (pd.ms and pd.ms[m.id]) then
				local okProg, have = pcall(Meta.MilestoneProgress, pd, m)
				if okProg and type(have) == "number" and m.goal and have >= m.goal then
					local rMs = safeInvoke(RF_Claim, "milestone", m.id)
					if type(rMs) == "table" and rMs.ok then
						log(string.format("Claimed Milestone [%s]: %s (+%d gems%s%s)!",
							m.id, tostring(m.text or ""), tonumber(m.gems) or 0,
							(m.eggs and m.eggs > 0) and (", +" .. tostring(m.eggs) .. " eggs") or "",
							(m.beast and m.beast > 0) and (", +" .. tostring(m.beast) .. " BEAST EGG") or ""))
						waitSync()
						pd = getData()
					end
				end
			end
		end
	end

	-- Index rewards (gems, stones, Mythic tokens): the server pays them when that index page is opened
	if ItemIndex and RE_IndexOpened and type(ItemIndex.Order) == "table" and ItemIndex.IsRewardReady then
		for _, page in ipairs(ItemIndex.Order) do
			local okReady, ready = pcall(ItemIndex.IsRewardReady, getData(), page)
			if okReady and ready and now - (indexClaimTriedAt[page] or -math.huge) >= 60 then
				indexClaimTriedAt[page] = now
				safeFire(RE_IndexOpened, page)
				waitSync()
				log("Collected " .. page .. " index rewards!")
			end
		end
	end

	-- Auto-redeem active promo codes once account level qualifies
	if CONFIG.AutoCodes and type(CONFIG.PromoCodes) == "table" then
		STATS.codesDone = STATS.codesDone or {}
		pd = getData()
		local curLv = tonumber(pd.level) or 1
		for _, entry in ipairs(CONFIG.PromoCodes) do
			if entry.code and not STATS.codesDone[entry.code] and curLv >= (entry.minLevel or 1) then
				local rCode = safeInvoke(RF_Code, entry.code)
				if type(rCode) == "table" and rCode.ok then
					STATS.codesDone[entry.code] = true
					log("REDEEMED PROMO CODE " .. entry.code .. "!")
					waitSync()
				elseif type(rCode) == "table" and type(rCode.msg) == "string" then
					local low = string.lower(rCode.msg)
					if string.find(low, "already", 1, true) or string.find(low, "expired", 1, true) or string.find(low, "invalid", 1, true) then
						STATS.codesDone[entry.code] = true
					end
				end
			end
		end
	end

	-- Daily login fallback
	pd = getData()
	if type(pd.daily) == "table" and pd.daily.claimed == false then
		local r = safeInvoke(RF_Claim, "daily")
		if type(r) == "table" and r.ok then
			log("Claimed Daily Login!")
			waitSync()
		end
	end

	-- Offline & Group rewards (cheap check)
	safeInvoke(RF_Claim, "offline")
	safeInvoke(RF_Claim, "group")

	-- Free Daily x10 Summon
	if CONFIG.AutoFreeSummon then
		pd = getData()
		local srvNow = ServerClock.Now()
		local freeLeft = Defs.FreeLeft and Defs.FreeLeft(pd, srvNow)
			or (((pd.freeAt or 0) + (Defs.FreeEvery or 86400)) - srvNow)
		if freeLeft <= 0 then
			local feat = getFeaturedNow()
			local r = safeInvoke(RF_Roll, 10, nil, "free", feat, nil)
			if type(r) == "table" and r.ok then
				STATS.summons += 10
				log("Claimed FREE Daily x10 Summon!")
				waitSync()
			end
		end
	end
end

-- ============================================================================
-- 3. AUTO-APPLY ALL DUPES (+8% HP/ATK per grade up to +5)
-- ============================================================================
local function applyAllDupes()
	if not CONFIG.AutoApplyDupes or dupesBusy then return false end
	dupesBusy = true
	local ok, changed = pcall(function()
		local pd = getData()
		local dupes = pd.dupes
		if type(dupes) ~= "table" then return false end

		local didAny = false
		for key, count in pairs(dupes) do
			if not isAlive() then break end
			local curGrade = (pd.owned and tonumber(pd.owned[key])) or 0
			if (tonumber(count) or 0) > 0 and curGrade < Defs.MaxStars then
				local tries = 0
				while isAlive() and tries < 6 do
					tries += 1
					local r = safeInvoke(RF_Level, "dupe", key)
					if type(r) == "table" and r.ok then
						STATS.dupesApplied += 1
						didAny = true
						if (tonumber(r.stars) or 0) >= Defs.MaxStars then
							break
						end
					else
						break
					end
				end
			end
		end
		if didAny then
			waitSync()
			log("Applied dupes! Total grades upgraded: " .. tostring(STATS.dupesApplied))
		end
		return didAny
	end)
	dupesBusy = false
	return ok and changed == true
end

-- ============================================================================
-- 4. AUTO-SUMMON (x50 batches, skips reveal animations, dynamic Awaken reserve)
-- ============================================================================
local function scrollXpOwned(pd)
	local total = 0
	for _, sc in ipairs(Balance.Scrolls or {}) do
		total += ((pd.scrolls and tonumber(pd.scrolls[sc.id])) or 0) * sc.xp
	end
	return total
end

local function xpToLevel(pd, key, goal)
	local lv = Defs.LevelOf(pd, key)
	if lv >= goal then return 0 end
	local need = 0
	for l = lv, goal - 1 do need += Balance.XpToNext(l) end
	return math.max(0, need - ((type(pd.cxp) == "table" and tonumber(pd.cxp[key])) or 0))
end

-- Every owned fighter still waiting to evolve, in the order we should pay for them.
-- Lv 1 -> 60 is only ~8.5 Large Scrolls, so gems are the real limit: cheapest first gets the most evolutions per gem.
-- Second result = gems to hold back for the ones our scrolls can take to Lv 60 right now.
local function evolveQueue(pd)
	local queue, gemsHeld = {}, 0
	if not CONFIG.AutoAwaken then return queue, gemsHeld end
	local inTeam = {}
	for _, k in ipairs(pd.team or {}) do inTeam[k] = true end
	for key in pairs(pd.owned or {}) do
		local c = Defs.Chars[key]
		if c and not (pd.evo and pd.evo[key] == true) then
			local rar = c.born and 5 or (c.rarity or 1)
			-- Mythics always qualify (their medal costs ore, not gems), even with AwakenBenchToo off
			if CONFIG.AwakenBenchToo or inTeam[key] or rar >= 4 then
				local req = Defs.AwakenReq(key)
				table.insert(queue, {
					key = key,
					rar = rar,
					inTeam = inTeam[key] == true,
					gems = tonumber(req.gems) or 0,
					lv = Defs.LevelOf(pd, key),
					xp = xpToLevel(pd, key, req.level or 60),
				})
			end
		end
	end
	table.sort(queue, function(a, b)
		if a.inTeam ~= b.inTeam then return a.inTeam end
		if a.gems ~= b.gems then return a.gems < b.gems end
		if a.xp ~= b.xp then return a.xp < b.xp end
		return a.key < b.key
	end)
	local xpLeft = scrollXpOwned(pd)
	for _, t in ipairs(queue) do
		if t.xp <= xpLeft then
			xpLeft -= t.xp
			gemsHeld += t.gems
		end
	end
	return queue, gemsHeld
end

-- Awaken Stones still missing for the Mythics waiting on them. 0 until the game switches Mythics from medals to stones.
local function stonesShort(pd)
	if not (AwakenStones and AwakenStones.IsOpen()) then return 0 end
	local need = 0
	for key in pairs(pd.owned or {}) do
		if Defs.Chars[key] and not (pd.evo and pd.evo[key] == true) and not (Defs.IsSecret and Defs.IsSecret(key)) then
			need += tonumber(Defs.AwakenReq(key).stones) or 0
		end
	end
	return math.max(0, need - AwakenStones.Of(pd))
end

-- Gems one unit of XP is worth to us: nothing while the scroll stock already covers every level the roster needs.
local function xpGemWeight(pd)
	local need = 0
	for _, t in ipairs((evolveQueue(pd))) do need += t.xp end
	for _, k in ipairs(pd.team or {}) do
		local _, cap = Defs.LevelOf(pd, k)
		need += xpToLevel(pd, k, cap)
	end
	return (scrollXpOwned(pd) < need * 1.1) and 0.1 or 0
end

local function getDynamicGemReserve(pd, forSummon)
	-- Evolve-first: summons only get what's left after every fighter we can evolve now is paid for
	if forSummon and CONFIG.AwakenBenchToo then
		local _, gemsHeld = evolveQueue(pd)
		if gemsHeld > 0 then return gemsHeld end
	end
	-- Check real gem Awakening requirements via Defs.AwakenReq (Mythics use Ore Medals = 0 gems!)
	local maxNeedGems = 0
	local teamSet = {}
	for _, k in ipairs(pd.team or {}) do teamSet[k] = true end
	for k in pairs(pd.owned or {}) do
		local c = Defs.Chars[k]
		if c and not (pd.evo and pd.evo[k] == true) then
			local req = Defs.AwakenReq and Defs.AwakenReq(k)
			local reqGems = (type(req) == "table" and tonumber(req.gems)) or 0
			if reqGems > 0 then
				local rar = c.born and 5 or (c.rarity or 1)
				if rar >= 4 or teamSet[k] then
					maxNeedGems = math.max(maxNeedGems, reqGems)
				end
			end
		end
	end
	if maxNeedGems > 0 then
		return math.max(maxNeedGems, forSummon and 10000 or 10000)
	end
	-- No unawakened carries/Mythics need Gems right now!
	if not forSummon then
		return 500
	end
	-- Protect 2,500 gems for gear +5 upgrades when any worn R4+ piece is still < +5!
	for _, fk in ipairs(pd.team or {}) do
		for _, gid in ipairs((pd.equip and pd.equip[fk]) or {}) do
			local g = gid and gid ~= "" and pd.gear and pd.gear[gid]
			if g and (tonumber(g.r) or 1) >= 4 and (tonumber(g.l) or 0) < (Meta.GearMaxLevel or 5) then
				return 3000
			end
		end
	end
	-- When within 150 pulls of 5,000 Mythic Pity, push right through to pop the guaranteed Mythic!
	local mPity = (type(pd.pity) == "table" and tonumber(pd.pity.mythic)) or 0
	if mPity >= 4850 then
		return 500
	end
	return 2000
end

local function summonSpendable(pd)
	return (tonumber(pd.gems) or 0) - math.max(getDynamicGemReserve(pd, true), tonumber(CONFIG.SummonGemReserve) or 0)
end

-- A Mythic pulled on the Standard banner is always the featured one, and that rotates every 20 minutes.
-- So while a Mythic we already own is featured, even the 5,000-pull pity can only give a duplicate: save the gems.
local summonHoldFor = nil
local function isWaitingForNewMythic(pd)
	if not CONFIG.WaitForNewMythic or CONFIG.SummonBanner ~= nil then return false end
	local feat = getFeaturedNow()
	local pool = Defs.FeaturedPool and Defs.FeaturedPool.keys
	if type(feat) ~= "string" or type(pool) ~= "table" or not (pd.owned and pd.owned[feat] ~= nil) then
		summonHoldFor = nil
		return false
	end
	local missing = {}
	for _, key in ipairs(pool) do
		if pd.owned[key] == nil then table.insert(missing, key) end
	end
	if #missing == 0 then return false end
	if summonHoldFor ~= feat then
		summonHoldFor = feat
		log(string.format("Holding summons: %s is featured and already owned. Next up: %s. Waiting for: %s",
			feat, tostring(ReplicatedStorage:GetAttribute("FeaturedNext") or "?"), table.concat(missing, ", ")))
	end
	return true
end

local function runSummons()
	if not CONFIG.AutoSummon then return false end
	local pd = getData()
	if isWaitingForNewMythic(pd) then return false end
	local spendable = summonSpendable(pd)
	if spendable < 1000 then return false end

	local tierId = CONFIG.SummonTier or "normal"
	local tier = (Defs.TierById and Defs.TierById[tierId]) or (Defs.Tier and Defs.Tier(tierId)) or nil
	local bannerObj = nil
	if CONFIG.SummonBanner and Defs.BannerById then
		bannerObj = Defs.BannerById[CONFIG.SummonBanner]
	end

	local cost50 = Defs.SummonCost and Defs.SummonCost(pd, Defs.BigPulls or 50, nil, tier, bannerObj) or 5000
	local cost10 = Defs.SummonCost and Defs.SummonCost(pd, 10, nil, tier, bannerObj) or 1000

	local count = nil
	if spendable >= cost50 then
		count = Defs.BigPulls or 50
	elseif spendable >= cost10 then
		count = 10
	else
		return false
	end

	local now = os.clock()
	if now - lastSummonAt < lastSummonWait then
		return false
	end

	local feat = CONFIG.SummonBanner == nil and getFeaturedNow() or nil
	local tierId = CONFIG.SummonTier or "normal"

	lastSummonAt = os.clock()
	lastSummonWait = (Defs.SummonWait and Defs.SummonWait(count) or (count >= 50 and 2 or 1)) + 0.15

	local r = safeInvoke(RF_Roll, count, CONFIG.SummonBanner, nil, feat, tierId)
	if type(r) == "table" and r.ok then
		STATS.summons += count
		local bestName, bestRar = nil, 0
		if type(r.results) == "table" then
			for _, item in ipairs(r.results) do
				local c = Defs.Chars[item.key]
				local rar = c and (c.born and 5 or c.rarity) or 0
				if rar > bestRar then
					bestRar = rar
					bestName = c and c.name or item.key
				end
			end
		end
		waitSync()
		log(string.format("Summoned x%d! Best: %s (R%d) | Gems left: %d", count, tostring(bestName or "?"), bestRar, tonumber(getData().gems) or 0))
		return true
	elseif type(r) == "table" and type(r.msg) == "string" and string.find(string.lower(r.msg), "too fast", 1, true) then
		lastSummonWait = 2.2
	end
	return false
end

-- ============================================================================
-- 5. OPTIMAL TEAM BUILDER (Endgame Carries + Formation Order)
-- ============================================================================
local function effectiveRarity(key)
	local c = Defs.Chars[key]
	if not c then return 0 end
	if c.born and c.divine then return 6 end
	if c.born then return 5 end
	return c.rarity or 1
end

-- Score a hero apples-to-apples using exact Meta.Power(Meta.FighterStats) with gear stripped
-- (gear is freely movable) while KEEPING bound crests & bond (those stay locked to each fighter!).
-- Also keeps strong rarity preference so crestless R1-R3 fodder never steals slots from evolved R4s with crests.
local function heroCarryScore(pd, key)
	local c = Defs.Chars[key]
	if not c then return -1 end
	local lv = Defs.LevelOf(pd, key)
	local evo = (pd.evo and pd.evo[key] == true) and 1 or 0
	local rar = effectiveRarity(key)
	local cleanPd = table.clone(pd)
	cleanPd.equip = {}
	-- KEEP cleanPd.crests = pd.crests (crests are bound per fighter and cannot move!)
	local ok, basePwr = pcall(function()
		return Meta.Power(Meta.FighterStats(cleanPd, key))
	end)
	local pwr = (ok and tonumber(basePwr)) or 0
	local readyFactor = math.min(1, (lv / 60) * (lv / 60))
	local dpsRoleBonus = (c.role == "dps" or c.class == "ranged" or c.class == "fighter") and 1.03 or 1.0
	local rarTie = rar * 300 * readyFactor
	return pwr * dpsRoleBonus * (0.25 + 0.75 * readyFactor) + evo * 200 + rarTie
end

local function computeBestTeam(pd)
	local owned = pd.owned
	if type(owned) ~= "table" then return nil end

	local candidates = {}
	for key in pairs(owned) do
		if Defs.Chars[key] then
			table.insert(candidates, {
				key = key,
				class = Defs.Chars[key].class or "ranged",
				rar = effectiveRarity(key),
				score = heroCarryScore(pd, key),
			})
		end
	end
	if #candidates == 0 then return nil end

	table.sort(candidates, function(a, b)
		if a.score ~= b.score then return a.score > b.score end
		return a.key < b.key
	end)

	local teamSize = Defs.TeamSize or 4
	local chosen = {}
	local healerCount = 0
	local tankCount = 0
	local supportCount = 0

	-- Always reserve 1 slot for our strongest ready Healer (Revive + Cleanse + Heal keeps solo carries alive in Nightmare Raids & Hard 8-5/9-x!)
	if CONFIG.KeepOneHealer then
		for _, c in ipairs(candidates) do
			if c.class == "healer" and Defs.LevelOf(pd, c.key) >= 40 then
				table.insert(chosen, c)
				healerCount = 1
				break
			end
		end
	end

	-- Always reserve 1 slot for our strongest ready Tank (Taunt + Team Barrier + DR protects DPS in Nightmare/Abyss Raids!)
	if CONFIG.KeepOneTank then
		for _, c in ipairs(candidates) do
			if c.class == "tank" and Defs.LevelOf(pd, c.key) >= 40 and not table.find(chosen, c) then
				table.insert(chosen, c)
				tankCount = 1
				break
			end
		end
	end

	local inChosenInit = {}
	for _, c in ipairs(chosen) do inChosenInit[c.key] = true end

	for _, c in ipairs(candidates) do
		if #chosen >= teamSize then break end
		if inChosenInit[c.key] then continue end
		if c.class == "healer" then
			if CONFIG.KeepOneHealer and healerCount >= 1 then
				continue
			end
			healerCount += 1
		elseif c.class == "tank" then
			-- Cap at 1 Tank during primary pick so a 2nd Tank never crowds out DPS (prevents double-tank DPS collapse!)
			if tankCount >= 1 then
				continue
			end
			tankCount += 1
		elseif c.class == "support" then
			if supportCount >= 1 then
				continue
			end
			supportCount += 1
		end
		table.insert(chosen, c)
	end

	-- Fill remaining slots if filtered out too many (allows 2nd tank only when no DPS/support fills the slot)
	if #chosen < teamSize then
		local inTeam = {}
		for _, c in ipairs(chosen) do inTeam[c.key] = true end
		for _, c in ipairs(candidates) do
			if #chosen >= teamSize then break end
			if not inTeam[c.key] then
				table.insert(chosen, c)
				inTeam[c.key] = true
			end
		end
	end

	-- Also evaluate complete Passives.TeamUps combos among top owned heroes if enabled
	local function scoreTeamLineup(list)
		local total = 0
		local byKey = {}
		local memberSpecs = {}
		for _, c in ipairs(list) do
			total += c.score
			byKey[c.key] = c
			table.insert(memberSpecs, { key = c.key, evo = (pd.evo and pd.evo[c.key] == true) })
		end
		if CONFIG.AutoTeamSynergy and Passives.ActiveTeamUps then
			local ok, active = pcall(Passives.ActiveTeamUps, memberSpecs)
			if ok and type(active) == "table" then
				for _, m in ipairs(active) do
					local pair = m.t and m.t.pair
					local aura = m.t and m.t.aura
					local count = 0
					for k in pairs(m.keys or {}) do
						if byKey[k] then count += 1 end
					end
					if type(pair) == "table" and count >= 2 then
						local synMult = (pair.atk or 0) * 1.4 + (pair.sp or 0) * 0.7 + (pair.spd or 0) * 1.2
							+ (pair.crit or 0) * 0.9 + (pair.critDmg or 0) * 0.5 + (pair.dr or 0) * 0.6
							+ (pair.ls or 0) * 0.8 + (pair.hp or 0) * 0.3
						-- Scale synergy bonus proportionally to real Meta.Power (~10k-60k per unit) instead of the legacy 400k rarity scale
						total += synMult * 4500 * count
					end
					if type(aura) == "table" then
						local aMult = (aura.atk or 0) * 1.4 + (aura.spd or 0) * 1.2 + (aura.sp or 0) * 0.7
						total += aMult * 4500 * #list
					end
				end
			end
		end
		return total
	end

	if CONFIG.AutoTeamSynergy and type(Passives.TeamUps) == "table" and #chosen == teamSize then
		local bestScore = scoreTeamLineup(chosen)
		local candByKey = {}
		for _, c in ipairs(candidates) do candByKey[c.key] = c end
		-- Never drop a Mythic/Secret/Divine (rar >= 4) just to fit a Rare/Epic synergy
		local mustKeep = {}
		for _, c in ipairs(candidates) do
			if c.rar >= 4 and #mustKeep < teamSize then
				table.insert(mustKeep, c)
			end
		end

		for _, tu in ipairs(Passives.TeamUps) do
			local tuKeys = tu.keys
			if type(tuKeys) == "table" and #tuKeys >= 2 and #tuKeys <= teamSize then
				local allOwned = true
				local minRar = 99
				for _, k in ipairs(tuKeys) do
					local c = candByKey[k]
					if not c then allOwned = false; break end
					minRar = math.min(minRar, c.rar)
				end
				-- Only consider synergies of Legendary+ (r>=3) or containing a Mythic so we never drag Rares into endgame
				if allOwned and minRar >= 3 then
					local trial = {}
					local used = {}
					for _, k in ipairs(tuKeys) do
						table.insert(trial, candByKey[k])
						used[k] = true
					end
					for _, mk in ipairs(mustKeep) do
						if #trial >= teamSize then break end
						if not used[mk.key] then
							table.insert(trial, mk)
							used[mk.key] = true
						end
					end
					for _, c in ipairs(candidates) do
						if #trial >= teamSize then break end
						if not used[c.key] then
							table.insert(trial, c)
							used[c.key] = true
						end
					end
					if #trial == teamSize then
						local sc = scoreTeamLineup(trial)
						if sc > bestScore * 1.05 then
							bestScore = sc
							chosen = trial
						end
					end
				end
			end
		end
	end

	-- Order formation: Front 2 = tanks/fighters (highest HP first), Back 2 = ranged/support/healer
	local frontPriority = { tank = 1, fighter = 2, support = 3, ranged = 4, healer = 5 }
	table.sort(chosen, function(a, b)
		local pa = frontPriority[a.class] or 4
		local pb = frontPriority[b.class] or 4
		if pa ~= pb then return pa < pb end
		local sa = Meta.FighterStats(pd, a.key)
		local sb = Meta.FighterStats(pd, b.key)
		return (sa.hp or 0) > (sb.hp or 0)
	end)

	local keys = {}
	for _, c in ipairs(chosen) do
		table.insert(keys, c.key)
	end
	return keys
end

local function teamsEqual(a, b)
	if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then return false end
	for i = 1, #a do
		if a[i] ~= b[i] then return false end
	end
	return true
end

local function updateBestTeam(allowMidBattle)
	if not CONFIG.AutoBuildTeam then return false end
	if not allowMidBattle and (battleState.inStory or battleState.inRaid or battleState.inRush or battleState.inSecret or battleState.inWorldBoss) then return false end
	local pd = getData()
	local best = computeBestTeam(pd)
	if not best or #best == 0 then return false end
	if teamsEqual(pd.team, best) then return false end

	-- Avoid churning team more than once every 8s
	if os.clock() - battleState.lastTeamChangeAt < 8 then return false end
	battleState.lastTeamChangeAt = os.clock()

	safeFire(RE_SetTeam, best)
	task.wait(0.25)
	log("Updated optimal team -> [" .. table.concat(best, ", ") .. "]")
	return true
end

-- ============================================================================
-- 6. AUTO-PETS (Hatch, Safe Fuse, Equip Best)
-- ============================================================================
local function scorePet(pet)
	if type(pet) ~= "table" then return -1 end
	local def = Pets.Defs and Pets.Defs[pet.k]
	if not def then return -1 end
	local r = def.rarity or def.r or 1
	local stars = tonumber(pet.st) or 0
	local shiny = (pet.sh ~= nil and Pets.ShOn(pet.sh)) and 1.15 or 1.0
	local starMult = (1 + stars * (Pets.StarBonus or 0.1)) * shiny

	-- Compute true effective passive stat value (matches Pets.TeamBonus formula!)
	local baseStats = (type(def.passive) == "table" and type(def.passive.stats) == "table") and def.passive.stats or nil
	local rolls = type(pet.s) == "table" and pet.s or nil
	local statScore = 0
	if baseStats then
		local weights = { atk = 1.6, spd = 2.4, crit = 1.7, critDmg = 0.8, sp = 1.1, en = 1.3, ls = 1.2, dr = 0.9, hp = 0.45, dodge = 0.9 }
		for statKey, baseVal in pairs(baseStats) do
			if type(baseVal) == "number" then
				local rollVal = (rolls and tonumber(rolls[statKey])) or (type(pet.s) == "number" and pet.s) or 1.0
				local eff = baseVal * rollVal * starMult
				statScore += eff * (weights[statKey] or 1.0)
			end
		end
	else
		local avgRoll = 1.0
		if type(pet.s) == "number" then
			avgRoll = pet.s
		elseif rolls then
			local sum, n = 0, 0
			for _, v in pairs(rolls) do
				if type(v) == "number" then sum += v; n += 1 end
			end
			if n > 0 then avgRoll = sum / n end
		end
		statScore = 0.12 * avgRoll * starMult
	end

	-- Active ability value scales with rarity (AoE / team haste / Secret & Divine abilities)
	local abilityBonus = r * 0.08 + ((def.ability and def.ability.team) and 0.05 or 0) + ((def.role == "attack") and 0.03 or 0)
	return (statScore + abilityBonus) * 10000
end

local function fuseDupesInPetBag()
	local pd = getData()
	local didFuse = false
	if type(pd.petBag) ~= "table" then return false end
	local byKind = {}
	for id, pet in pairs(pd.petBag) do
		if type(pet) == "table" and pet.k then
			byKind[pet.k] = byKind[pet.k] or {}
			table.insert(byKind[pet.k], { id = id, pet = pet, score = scorePet(pet) })
		end
	end
	for _, list in pairs(byKind) do
		if #list >= 2 then
			table.sort(list, function(a, b) return a.score > b.score end)
			local base = list[1]
			if (tonumber(base.pet.st) or 0) < (Pets.MaxStars or 5) then
				for i = #list, 2, -1 do
					if not isAlive() then break end
					local cand = list[i]
					local gradeInfo = Pets.Grade and Pets.Grade(cand.pet.k, cand.pet.s)
					local isS = gradeInfo and gradeInfo.id == "S"
					local isShiny = cand.pet.sh ~= nil
					if not cand.pet.lk and not isShiny and not isS and cand.id ~= pd.petId then
						local r = safeInvoke(RF_Pet, "fuse", base.id, cand.id)
						if type(r) == "table" and r.ok then
							STATS.petsFused += 1
							didFuse = true
							if (tonumber(r.stars) or 0) >= (Pets.MaxStars or 5) then
								break
							end
						end
					end
				end
			end
		end
	end
	if didFuse then waitSync() end
	return didFuse
end

local function freePetBagRoom(needed)
	local pd = getData()
	local room = Pets.Room and Pets.Room(pd) or 10
	if room >= needed then return room end
	-- Step 1: Fuse duplicates first to reclaim slots cleanly
	fuseDupesInPetBag()
	pd = getData()
	room = Pets.Room and Pets.Room(pd) or 0
	if room >= needed then return room end
	-- Step 2: Safely sell lowest-rarity unlocked non-shiny non-equipped pets (R1/R2 only!)
	local sellable = {}
	for id, pet in pairs(pd.petBag or {}) do
		if type(pet) == "table" and id ~= pd.petId and not pet.lk and pet.sh == nil then
			local def = Pets.Defs and Pets.Defs[pet.k]
			local rar = def and (def.rarity or def.r or 1) or 1
			if rar <= 2 then
				table.insert(sellable, { id = id, rar = rar, score = scorePet(pet) })
			end
		end
	end
	table.sort(sellable, function(a, b)
		if a.rar ~= b.rar then return a.rar < b.rar end
		return a.score < b.score
	end)
	for _, entry in ipairs(sellable) do
		if room >= needed or not isAlive() then break end
		local r = safeInvoke(RF_Pet, "sell", entry.id)
		if type(r) == "table" and r.ok then
			room += 1
		end
	end
	waitSync()
	return Pets.Room and Pets.Room(getData()) or room
end

local function managePets()
	if not CONFIG.AutoPets then return false end
	local pd = getData()
	local changed = false

	-- Hatch Beast Eggs FIRST (guaranteed Mythic/Secret Tailed Beast!), then Winter Eggs, then Pet Eggs
	for _, kind in ipairs({ { field = "beastEggs", cmd = "beast" }, { field = "winterEggs", cmd = "winter_egg" }, { field = "petEggs", cmd = "hatch" } }) do
		pd = getData()
		local eggs = tonumber(pd[kind.field]) or 0
		local maxBatch = Pets.HatchMany or 10
		while isAlive() and eggs > 0 do
			local room = Pets.Room and Pets.Room(pd) or 10
			if room <= 0 then
				room = freePetBagRoom(math.min(eggs, 5))
				if room <= 0 then break end
			end
			local batch = math.min(eggs, room, maxBatch)
			local didHatch = false
			if kind.cmd == "winter_egg" then
				if not RF_PixelmasCrystal then break end
				local okCall, okRes, _, data = safeInvokeMulti(RF_PixelmasCrystal, "winter_egg", eggs, batch)
				didHatch = (okCall and okRes == true and (type(data) ~= "table" or data.results ~= nil or data.ok ~= false))
			else
				local r = safeInvoke(RF_Pet, kind.cmd, batch)
				didHatch = (type(r) == "table" and (r.ok or r.results))
			end
			if didHatch then
				STATS.petsHatched += batch
				changed = true
				log("Hatched x" .. tostring(batch) .. " " .. kind.cmd .. " egg(s)!")
				waitSync()
				pd = getData()
				eggs = tonumber(pd[kind.field]) or 0
			else
				break
			end
		end
	end

	-- Safe Auto-Fuse identical pets (keep highest roll/shiny as base, only fuse unlocked non-shiny non-S copies)
	if fuseDupesInPetBag() then
		changed = true
	end

	-- Sell surplus non-shiny unlocked R1-R3 duplicates ONLY when we already own a MAX +5 copy of that exact template (+2,000 gems from 5 spare Monkey Kings!)
	-- Never touches R4+ Mythic/Secret Beasts, Shinies, Locked, S-tier, or equipped pets!
	pd = getData()
	local maxedTemplate = {}
	for _, pet in pairs(pd.petBag or {}) do
		if type(pet) == "table" and pet.k and (tonumber(pet.st) or 0) >= (Pets.MaxStars or 5) then
			maxedTemplate[pet.k] = true
		end
	end
	local extraSell = {}
	for id, pet in pairs(pd.petBag or {}) do
		if type(pet) == "table" and id ~= pd.petId and not pet.lk and pet.sh == nil and maxedTemplate[pet.k] and (tonumber(pet.st) or 0) < (Pets.MaxStars or 5) then
			local def = Pets.Defs and Pets.Defs[pet.k]
			local rar = def and (def.rarity or def.r or 1) or 1
			local qual = (Pets.Quality and Pets.Quality(pet)) or 0
			if rar <= 3 and qual < 0.90 then
				table.insert(extraSell, id)
			end
		end
	end
	if #extraSell > 0 then
		local sold = 0
		for _, id in ipairs(extraSell) do
			if not isAlive() then break end
			local r = safeInvoke(RF_Pet, "sell", id)
			if type(r) == "table" and r.ok then
				sold += 1
				changed = true
			end
		end
		if sold > 0 then
			log("Sold " .. tostring(sold) .. " surplus pet dupe(s) of already-MAX +5 templates for Gems!")
			waitSync()
		end
	end

	-- Equip highest-power pet
	pd = getData()
	if type(pd.petBag) == "table" then
		local bestId, bestScore = nil, -1
		for id, pet in pairs(pd.petBag) do
			local sc = scorePet(pet)
			if sc > bestScore then
				bestScore = sc
				bestId = id
			end
		end
		if bestId and pd.petId ~= bestId then
			local r = safeInvoke(RF_Pet, "equip", bestId)
			if type(r) == "table" and r.ok then
				changed = true
				local pDef = Pets.Defs[pd.petBag[bestId].k]
				local pName = pDef and pDef.name or bestId
				local pRar = pDef and (pDef.rarity or pDef.r or 1) or 1
				log("Equipped best pet: " .. tostring(pName) .. " (R" .. tostring(pRar) .. ")")
				waitSync()
			end
		end
	end

	-- Auto-open Charm Capsules & equip highest +% HP/ATK Charm on the active pet
	if CONFIG.AutoCharms and type(Pets.Capsules) == "table" then
		for _, cap in ipairs(Pets.Capsules) do
			if cap and cap.id and not (Pets.CapsulePaused and Pets.CapsulePaused(cap.id)) then
				local capTries = 0
				while isAlive() and capTries < 10 do
					pd = getData()
					local have = (Pets.CapsuleCount and Pets.CapsuleCount(pd, cap.id)) or (cap.field and tonumber(pd[cap.field])) or 0
					if have <= 0 then break end
					local batch = math.min(have, 10)
					local r = safeInvoke(RF_Pet, "capsule", cap.id, batch)
					if type(r) == "table" and r.ok then
						changed = true
						capTries += 1
						local bestPullName, bestPullBoost = nil, -1
						for _, p in ipairs(type(r.pulls) == "table" and r.pulls or (r.pull and { r.pull } or {})) do
							local def = p and Pets.Skins and Pets.Skins[p.k]
							local b = (p and Pets.SkinBoostOf and Pets.SkinBoostOf(p.k)) or 0
							if b > bestPullBoost then
								bestPullBoost = b
								bestPullName = (def and def.name) or tostring(p and p.k or "?")
							end
						end
						log(string.format("Opened x%d %s -> best: %s (+%d%% HP/ATK)", batch, tostring(cap.name or cap.id), tostring(bestPullName or "ok"), math.floor(math.max(0, bestPullBoost) * 100 + 0.5)))
						waitSync()
						task.wait(0.35)
					else
						break
					end
				end
			end
		end

		pd = getData()
		if pd.petId and type(pd.petBag) == "table" and pd.petBag[pd.petId] then
			local curKey = (Pets.SkinOn and Pets.SkinOn(pd, pd.petId)) or (type(pd.petSkinOn) == "table" and pd.petSkinOn[pd.petId]) or nil
			local curBoost = (curKey and Pets.SkinBoostOf and Pets.SkinBoostOf(curKey)) or 0
			local bestKey, bestBoost, fromPetId = nil, curBoost, nil

			-- Check unequipped Charms in inventory first
			for _, sk in ipairs(Pets.SkinKeys or {}) do
				local cnt = (Pets.Eggs and Pets.Eggs(pd, "psk_" .. sk)) or 0
				if cnt > 0 then
					local b = (Pets.SkinBoostOf and Pets.SkinBoostOf(sk)) or 0
					if b > bestBoost + 0.0001 then
						bestBoost = b
						bestKey = sk
						fromPetId = nil
					end
				end
			end
			-- Also check if a bench pet holds a strictly stronger Charm (so pet swaps carry the best Charm!)
			if type(pd.petSkinOn) == "table" then
				for pid, sk in pairs(pd.petSkinOn) do
					if pid ~= pd.petId and type(sk) == "string" and sk ~= "" then
						local b = (Pets.SkinBoostOf and Pets.SkinBoostOf(sk)) or 0
						if b > bestBoost + 0.0001 then
							bestBoost = b
							bestKey = sk
							fromPetId = pid
						end
					end
				end
			end

			if bestKey then
				local ready = true
				if fromPetId then
					local rOff = safeInvoke(RF_Pet, "skinoff", fromPetId, nil)
					ready = (type(rOff) == "table" and rOff.ok)
					if ready then waitSync() end
				end
				if ready then
					local rOn = safeInvoke(RF_Pet, "skin", bestKey, pd.petId)
					if type(rOn) == "table" and rOn.ok then
						changed = true
						local def = Pets.Skins and Pets.Skins[bestKey]
						log(string.format("Equipped Pet Charm: %s (+%d%% HP/ATK)!", tostring(def and def.name or bestKey), math.floor(bestBoost * 100 + 0.5)))
						waitSync()
					end
				end
			end
		end
	end

	return changed
end

-- ============================================================================
-- 7. AUTO-GEAR (Equip Best-in-Slot, Upgrade with Ore, Safe Auto-Salvage)
-- ============================================================================
local function buildPotentialPiece(piece, dupeCounts)
	local curL = tonumber(piece.l) or 0
	local r = tonumber(piece.r) or 1
	if r >= 4 and curL < (Meta.GearBreakMax or 10) then
		local extraCopies = (type(dupeCounts) == "table" and piece.t) and math.max(0, (dupeCounts[piece.t] or 1) - 1) or 0
		local needPer = (Meta.BreakNeed and Meta.BreakNeed({ r = r, l = math.max(curL, 5) })) or 1
		local potentialLb = math.min(5, math.floor(extraCopies / math.max(1, needPer)))
		local potL = math.min(Meta.GearBreakMax or 10, math.max(curL, 5) + potentialLb)
		if potL > curL then
			return { t = piece.t, r = r, l = potL, s = piece.s }
		end
	end
	return piece
end

local function scoreGearPiece(piece, roleClass, dupeCounts)
	if type(piece) ~= "table" or not Equip.Is(piece) then return -1 end
	local curL = tonumber(piece.l) or 0
	local r = tonumber(piece.r) or 1
	local evalPiece = buildPotentialPiece(piece, dupeCounts)
	local vals = Equip.Value(evalPiece)
	if type(vals) ~= "table" then return 0 end

	local score = r * 240 + (evalPiece.l or curL) * 75 + curL * 35
	score += (vals.atk or 0) * 6.5
	score += (vals.hp or 0) * 0.25
	score += (vals.spd or 0) * 2600
	score += (vals.crit or 0) * 2200
	score += (vals.critDmg or 0) * 900
	score += (vals.en or 0) * 1800
	score += (vals.sp or 0) * 1600
	score += (vals.ls or 0) * 1500
	score += (vals.dr or 0) * (roleClass == "tank" and 2400 or 1000)
	score += (vals.dodge or 0) * 1100
	score += (vals.heal or 0) * (roleClass == "healer" and 2200 or 100)

	local def = Equip.Def(piece.t)
	if def and def.ability then
		score += r * 260
	end
	return score
end

-- Exact game-engine Meta.Power(Meta.FighterStats(...)) simulation respecting Balance.Caps, Crests, Passives, Role, & FREE +10 LB potential!
local function evalExactGearLoadoutScore(pd, simPd, simGear, simEquip, fighterKey, slotIds, dupeCounts)
	local saved = {}
	local activeSlots = {}
	local tieBonus = 0
	for i, gid in ipairs(slotIds) do
		local p = pd.gear and pd.gear[gid]
		if p and Equip.Is(p) then
			saved[gid] = simGear[gid]
			-- Score real current stats for R1-R4 so +0 dupes never displace +10 gear (and stay free in bag for FREE Limit Breaks!).
			-- Only project potential upgrades for R5+ Secret/Divine pieces that are worth leveling immediately.
			simGear[gid] = ((tonumber(p.r) or 1) >= 5) and buildPotentialPiece(p, dupeCounts) or p
			activeSlots[i] = gid
			local def = Equip.Def(p.t)
			tieBonus += (tonumber(p.l) or 0) * 8
			if def and def.ability and (tonumber(p.r) or 1) >= 5 then
				tieBonus += 900
			end
		end
	end
	simEquip[fighterKey] = activeSlots
	local ok, pwr = pcall(function()
		return Meta.Power(Meta.FighterStats(simPd, fighterKey))
	end)
	for gid, orig in pairs(saved) do
		simGear[gid] = orig
	end
	return (ok and tonumber(pwr) or 0) + tieBonus
end

local function manageGear()
	if not CONFIG.AutoGear then return false end
	local pd = getData()
	local gearBag = pd.gear
	if type(gearBag) ~= "table" or next(gearBag) == nil then return false end

	local team = pd.team or {}
	local changed = false
	local assignedIds = {}

	-- Count duplicate copies per template so potential FREE Limit Break (+6..+10) is factored into gear selection!
	local dupeCounts = {}
	for _, piece in pairs(gearBag) do
		if Equip.Is(piece) and piece.t then
			dupeCounts[piece.t] = (dupeCounts[piece.t] or 0) + 1
		end
	end

	-- Step 1: Equip exact-optimal 2 distinct-name pieces per active fighter via live Meta.Power(Meta.FighterStats) simulation!
	local equipOrder = table.clone(team)
	table.sort(equipOrder, function(a, b)
		return heroCarryScore(pd, a) > heroCarryScore(pd, b)
	end)

	for _, fighterKey in ipairs(equipOrder) do
		if not isAlive() then break end
		local c = Defs.Chars[fighterKey]
		local roleClass = c and c.class or "ranged"

		-- Deduplicate candidates by template (keeping the best unassigned copy per template: highest level + best quality roll)
		local bestByTemplate = {}
		for id, piece in pairs(gearBag) do
			if not assignedIds[id] and Equip.Is(piece) and piece.t then
				local q = (Equip.Quality and Equip.Quality(piece)) or 0
				local keyMetric = (tonumber(piece.r) or 1) * 100000 + (tonumber(piece.l) or 0) * 1000 + q * 100
				local prev = bestByTemplate[piece.t]
				if not prev or keyMetric > prev.metric then
					bestByTemplate[piece.t] = { id = id, piece = piece, name = Meta.GearName(piece), metric = keyMetric }
				end
			end
		end

		local simGear = table.clone(gearBag)
		local simEquip = table.clone(pd.equip or {})
		local simPd = table.clone(pd)
		simPd.gear = simGear
		simPd.equip = simEquip

		-- Greedily pick Slot 1 (accounting for Crest + Pet + Passive + Balance.Caps), then pick Slot 2 WITH Slot 1 already active!
		local desired = {}
		local usedNames = {}
		local chosenIds = {}
		local maxSlots = Meta.GearSlots or 2

		for _slot = 1, maxSlots do
			local bestEntry, bestScore = nil, -1
			for _, entry in pairs(bestByTemplate) do
				if not usedNames[entry.name] and not assignedIds[entry.id] then
					local testSlots = table.clone(chosenIds)
					table.insert(testSlots, entry.id)
					local sc = evalExactGearLoadoutScore(pd, simPd, simGear, simEquip, fighterKey, testSlots, dupeCounts)
					if sc > bestScore then
						bestScore = sc
						bestEntry = entry
					end
				end
			end
			if bestEntry then
				table.insert(desired, bestEntry)
				table.insert(chosenIds, bestEntry.id)
				usedNames[bestEntry.name] = true
				assignedIds[bestEntry.id] = true
			else
				break
			end
		end

		local curSlots = (pd.equip and pd.equip[fighterKey]) or {}
		local curIds = {}
		for _, gid in ipairs(curSlots) do
			if gid and gid ~= "" and gearBag[gid] then table.insert(curIds, gid) end
		end

		-- Check if current equipped set already matches desired set (in any slot order)
		local sameSet = (#curIds == #chosenIds)
		if sameSet then
			for _, cid in ipairs(chosenIds) do
				if not table.find(curIds, cid) then sameSet = false; break end
			end
		end

		if not sameSet and #desired > 0 then
			local curLoadoutScore = (#curIds > 0) and evalExactGearLoadoutScore(pd, simPd, simGear, simEquip, fighterKey, curIds, dupeCounts) or -1
			local newLoadoutScore = evalExactGearLoadoutScore(pd, simPd, simGear, simEquip, fighterKey, chosenIds, dupeCounts)
			-- Swap if any slot is empty OR new loadout beats current loadout by >1.5%
			if #curIds < #desired or newLoadoutScore > curLoadoutScore * 1.015 then
				-- Avoid overwriting a kept piece sitting in the opposite slot
				if #desired >= 2 and (curSlots[1] == desired[2].id or curSlots[2] == desired[1].id) then
					desired[1], desired[2] = desired[2], desired[1]
				end
				for slotIdx = 1, #desired do
					local targetId = desired[slotIdx].id
					local curId = curSlots[slotIdx]
					if curId ~= targetId then
						local otherSlot = (slotIdx == 1) and 2 or 1
						if curSlots[otherSlot] == targetId then
							continue
						end
						local r = safeInvoke(RF_Gear, "equip", fighterKey, slotIdx, targetId)
						if type(r) == "table" and r.ok then
							changed = true
							log(string.format("Equipped %s on %s [slot %d] (Loadout %.0f -> %.0f)", desired[slotIdx].name, fighterKey, slotIdx, curLoadoutScore, newLoadoutScore))
							waitSync()
							pd = getData()
							gearBag = pd.gear or {}
							curSlots = (pd.equip and pd.equip[fighterKey]) or {}
						end
					end
				end
			end
		end
	end

	-- Step 2: Upgrade equipped gear on active team (uses GEMS! Dynamically protects Awakening gems!)
	pd = getData()
	local gemReserve = getDynamicGemReserve(pd, false)

	-- Determine highest rarity worn so we don't waste gems on Common once Epic+ is worn
	local highestWornR = 1
	local wornList = {}
	for _, key in ipairs(pd.team or {}) do
		local slots = pd.equip and pd.equip[key]
		if type(slots) == "table" then
			for _, id in ipairs(slots) do
				local p = id and id ~= "" and pd.gear and pd.gear[id]
				if p and Equip.Is(p) then
					highestWornR = math.max(highestWornR, p.r or 1)
					table.insert(wornList, { id = id, p = p })
				end
			end
		end
	end

	local minR = math.min(CONFIG.GearUpgradeMinRarity or 3, highestWornR)
	table.sort(wornList, function(a, b)
		if (a.p.r or 1) ~= (b.p.r or 1) then return (a.p.r or 1) > (b.p.r or 1) end
		return (a.p.l or 0) < (b.p.l or 0)
	end)

	for _, item in ipairs(wornList) do
		if not isAlive() then break end
		local p = getData().gear and getData().gear[item.id]
		if p and (p.r or 1) >= minR then
			-- Cap low-rarity upgrades so gems are saved for Epic/Legendary/Mythic gear & Awakenings
			local rCap = (p.r or 1) <= 1 and 1 or ((p.r or 1) == 2 and 2 or (Meta.GearMaxLevel or 5))
			while isAlive() and (p.l or 0) < rCap do
				local curGems = tonumber(getData().gems) or 0
				local cost = Meta.UpgradeCost(p)
				if curGems - cost < gemReserve then
					break
				end
				local r = safeInvoke(RF_Gear, "upgrade", item.id)
				if type(r) == "table" and r.ok then
					STATS.gearUpgrades += 1
					changed = true
					waitSync()
					p = getData().gear and getData().gear[item.id]
					if not p then break end
				else
					break
				end
			end
		end
	end

	-- Step 2B: FREE Gear Limit Break (+5 -> +10 costs 0 gems, consumes array of Meta.BreakNeed(p) duplicate copies!)
	if CONFIG.AutoLimitBreak then
		pd = getData()
		for _, item in ipairs(wornList) do
			if not isAlive() then break end
			local p = pd.gear and pd.gear[item.id]
			if p and (p.r or 1) >= 3 and Meta.BreakStep(p) ~= nil then
				while isAlive() do
					pd = getData()
					p = pd.gear and pd.gear[item.id]
					if not p or Meta.BreakStep(p) == nil then break end
					local need = (Meta.BreakNeed and Meta.BreakNeed(p)) or 1
					local gemCost = (Meta.BreakCost and Meta.BreakCost(p)) or 0
					if gemCost > 0 and (tonumber(pd.gems) or 0) - gemCost < gemReserve then break end
					local dupes = Meta.BreakDupes(pd, item.id)
					if type(dupes) ~= "table" or #dupes < need then break end
					-- Sacrifice weakest unequipped copies first (lowest upgrade level, lowest quality)
					table.sort(dupes, function(a, b)
						local pa, pb = pd.gear and pd.gear[a], pd.gear and pd.gear[b]
						local la, lb = pa and (pa.l or 0) or 0, pb and (pb.l or 0) or 0
						if la ~= lb then return la < lb end
						local qa = pa and Equip.Quality and Equip.Quality(pa) or 0
						local qb = pb and Equip.Quality and Equip.Quality(pb) or 0
						return qa < qb
					end)
					local sacrifice = {}
					for idx = 1, need do
						table.insert(sacrifice, dupes[idx])
					end
					local r = safeInvoke(RF_Gear, "limit", item.id, sacrifice)
					if type(r) == "table" and r.ok then
						STATS.gearUpgrades += 1
						changed = true
						local newLv = (type(r.extra) == "table" and r.extra.l) or ((p.l or 5) + 1)
						log("FREE Limit Break: " .. Meta.GearName(p) .. " -> +" .. tostring(newLv) .. "!")
						waitSync()
					else
						break
					end
				end
			end
		end
	end

	-- Step 2C: Zero-Risk Blacksmith Ore Reforging on equipped Legendary/Mythic/Secret gear
	if CONFIG.AutoReforgeGear then
		pd = getData()
		-- First resolve any pending manual reforge cleanly
		if type(pd.smithPending) == "table" and pd.smithPending.id and pd.smithPending.s then
			local curP = pd.gear and pd.gear[pd.smithPending.id]
			local curQ = curP and Equip.Quality(curP) or 0
			local newQ = Equip.Quality({ t = curP and curP.t, r = curP and curP.r, l = curP and curP.l, s = pd.smithPending.s }) or 0
			safeInvoke(RF_Gear, (newQ > curQ) and "take" or "keep")
			waitSync()
			pd = getData()
		end

		-- Dynamic Ore reserve: hold 650 per Mythic still waiting on a medal (min 650 so a surprise pull awakens instantly!), spend excess pushing worn +10/+9 gear to S-Grade!
		-- Once Mythics cost Awaken Stones instead, no medal needs ore and the reserve drops to 0.
		local unawakeMythics = 0
		for k in pairs(pd.owned or {}) do
			if effectiveRarity(k) >= 4 and not (pd.evo and pd.evo[k] == true) and Defs.AwakenReq(k).medal then
				unawakeMythics += 1
			end
		end
		local oreReserve = (AwakenStones and AwakenStones.IsOpen()) and 0 or math.max(650, unawakeMythics * 650)
		local tierOrder = { D = 1, C = 2, B = 3, A = 4, S = 5, X = 6 }
		local targetTier = CONFIG.ReforgeTargetTier or "S"
		local targetRank = tierOrder[targetTier] or 5
		local reforgedCount = 0

		-- Sort worn gear: highest rarity first, then highest Limit Break level (+10/+9/+8...) so biggest pieces hit S-Grade first!
		local reforgeOrder = table.clone(wornList)
		table.sort(reforgeOrder, function(a, b)
			local pa, pb = pd.gear and pd.gear[a.id], pd.gear and pd.gear[b.id]
			local ra, rb = (pa and pa.r) or 1, (pb and pb.r) or 1
			if ra ~= rb then return ra > rb end
			return ((pa and pa.l) or 0) > ((pb and pb.l) or 0)
		end)

		-- Pass 1 gets every worn R4+ piece to A-Grade cheaply before Pass 2 pushes them to S-Grade!
		local anyBelowA = false
		for _, item in ipairs(reforgeOrder) do
			local p = pd.gear and pd.gear[item.id]
			if p and (p.r or 1) >= 4 then
				local g = Equip.Grade and Equip.Grade(p)
				if (tierOrder[g and g.id or "D"] or 1) < 4 then
					anyBelowA = true
					break
				end
			end
		end

		for _, item in ipairs(reforgeOrder) do
			if not isAlive() or reforgedCount >= 8 then break end
			pd = getData()
			local p = pd.gear and pd.gear[item.id]
			if p and (p.r or 1) >= 4 then
				local g = Equip.Grade and Equip.Grade(p)
				local curRank = tierOrder[g and g.id or "D"] or 1
				local wantTier = anyBelowA and "A" or (((p.r or 1) >= 5 and curRank >= 4) and "S" or targetTier)
				local wantRank = tierOrder[wantTier] or targetRank
				if curRank < wantRank then
					local costObj = Meta.ReforgeCostOf(p)
					local oreCost = costObj and costObj.ore or 50
					while isAlive() and reforgedCount < 8 do
						local curOre = tonumber(getData().ore) or 0
						if curOre - oreCost < oreReserve then break end
						local r = safeInvoke(RF_Gear, "autoreforge", { item.id, wantTier })
						reforgedCount += 1
						if type(r) == "table" and r.ok and type(r.extra) == "table" then
							changed = true
							if r.extra.hit or r.extra.out then
								if r.extra.hit then
									log("Reforged " .. Meta.GearName(p) .. " to " .. wantTier .. "-Grade!")
								end
								waitSync()
								break
							end
							task.wait(0.2)
						else
							break
						end
					end
				end
			end
		end
	end

	-- Step 3: Safe Auto-Salvage when bag is filling up (>= 55% full) — protects Limit Break dupes!
	if CONFIG.AutoSalvageGear then
		pd = getData()
		local bagCap = Meta.BagCap(pd)
		local count = 0
		for _ in pairs(pd.gear or {}) do count += 1 end

		-- Build set of equipped Epic+ piece templates below +10 so we don't salvage their Limit Break dupes
		local protectedForLB = {}
		if CONFIG.AutoLimitBreak then
			for _, key in ipairs(pd.team or {}) do
				for _, gid in ipairs((pd.equip and pd.equip[key]) or {}) do
					local p = gid and gid ~= "" and pd.gear and pd.gear[gid]
					if p and (p.r or 1) >= 3 and (p.l or 0) < (Meta.GearBreakMax or 10) and p.t then
						protectedForLB[p.t] = true
					end
				end
			end
		end

		if count >= math.floor(bagCap * 0.55) then
			local junk = {}
			for id, p in pairs(pd.gear or {}) do
				if type(p) == "table" and not p.lk and not Meta.Wearer(pd, id) then
					local r = tonumber(p.r) or 1
					if protectedForLB[p.t] then
						continue
					end
					local grade = Equip.Grade and Equip.Grade(p)
					local gId = grade and grade.id or "D"
					local def = Equip.Def(p.t)
					local isEarlyMap = def and (def.map == "shrine" or def.map == "leaf" or def.map == "marine" or def.map == "hollow" or def.map == "cathedral" or def.map == "city")
					-- Never salvage Mythic (5)+; salvage Common/Rare, weak Epic, and overflow early-map R4 Legendaries when bag >= 75% full
					if r <= 2
						or (r == 3 and gId ~= "S" and gId ~= "A")
						or (count >= bagCap - 10 and r == 3)
						or (count >= math.floor(bagCap * 0.75) and r == 4 and isEarlyMap and gId ~= "S" and gId ~= "X")
						or (count >= bagCap - 6 and r == 4 and gId ~= "S" and gId ~= "X") then
						table.insert(junk, id)
					end
				end
			end
			if #junk > 0 then
				local r = safeInvoke(RF_Gear, "salvagemany", junk)
				if type(r) == "table" and r.ok then
					STATS.gearSalvaged += #junk
					changed = true
					log("Salvaged " .. tostring(#junk) .. " weak gear pieces for Ore + Gems!")
					waitSync()
				end
			end
		end
	end

	return changed
end

-- ============================================================================
-- 8. AUTO-CRESTS (Upgrade-Only, Evenly Across Active Team)
-- ============================================================================
local function crestScore(crestId, roleClass)
	local def = Crests.Def(crestId)
	if not def then return -1 end
	local s = (def.r or 1) * 1000
	local st = def.stats or {}
	s += (st.atk or 0) * 500
	s += (st.spd or 0) * 600
	s += (st.sp or 0) * 350
	s += (st.en or 0) * 400
	s += (st.crit or 0) * 450
	s += (st.hp or 0) * (roleClass == "tank" and 450 or 200)
	s += (st.dr or 0) * (roleClass == "tank" and 550 or 250)
	s += (st.ls or 0) * 500
	s += (st.dodge or 0) * 300
	return s
end

local function resolvePendingCrest()
	local pd = getData()
	local pend = pd.crestPending
	if type(pend) ~= "table" or not pend.k or not pend.c then return false end
	local oldId = Crests.Of(pd, pend.k)
	local c = Defs.Chars[pend.k]
	local roleClass = c and c.class or "ranged"
	local newSc = crestScore(pend.c, roleClass)
	local oldSc = oldId and crestScore(oldId, roleClass) or -1

	local action = (newSc > oldSc) and "replace" or "keep"
	local r = safeInvoke(RF_Crest, action)
	if type(r) == "table" and r.ok then
		waitSync()
		if action == "replace" then
			local def = Crests.Def(pend.c)
			log("Upgraded crest on " .. pend.k .. " -> " .. tostring(def and def.name or pend.c))
		end
		return true
	end
	return false
end

local function manageCrests()
	if not CONFIG.AutoCrests then return false end
	resolvePendingCrest()

	local pd = getData()
	local tokens = tonumber(pd.crestTokens) or 0
	local reserve = CONFIG.CrestTokenReserve or 0
	if tokens <= reserve then return false end

	local team = pd.team or {}
	local targetCap = math.clamp(CONFIG.CrestTargetRarity or 3, 2, 5)
	local changed = false
	local maxRollsPerPass = 25 -- keep cycles responsive so battles never stall
	local rolled = 0

	while isAlive() and rolled < maxRollsPerPass do
		pd = getData()
		tokens = tonumber(pd.crestTokens) or 0
		if tokens <= reserve then break end

		-- Find active team fighter with the LOWEST current crest rarity below targetCap
		local pickKey, pickCurR = nil, 99
		for _, key in ipairs(team) do
			local curId = Crests.Of(pd, key)
			local curDef = curId and Crests.Def(curId)
			local curR = curDef and curDef.r or 0
			if curR < targetCap and curR < pickCurR then
				pickCurR = curR
				pickKey = key
			end
		end
		if not pickKey then break end

		local nextTargetR = math.min(targetCap, math.max(2, pickCurR + 1))
		local r = safeInvoke(RF_Crest, "auto", { pickKey, nextTargetR })
		rolled += 1
		STATS.crestRolls += 1

		if type(r) == "table" and r.ok and type(r.res) == "table" then
			local res = r.res
			if res.pending then
				local c = Defs.Chars[pickKey]
				local roleClass = c and c.class or "ranged"
				local newSc = crestScore(res.crest, roleClass)
				local oldSc = res.old and crestScore(res.old, roleClass) or -1
				local act = (newSc > oldSc) and "replace" or "keep"
				safeInvoke(RF_Crest, act)
				if act == "replace" then
					changed = true
					local def = Crests.Def(res.crest)
					log("Rolled & equipped crest on " .. pickKey .. ": " .. tostring(def and def.name or res.crest))
				end
				waitSync()
			elseif res.hit then
				changed = true
				local def = Crests.Def(res.crest)
				log("Equipped crest on " .. pickKey .. ": " .. tostring(def and def.name or res.crest))
				waitSync()
			elseif res.out then
				break
			end
		else
			-- Resolve any pending crest and stop this pass
			resolvePendingCrest()
			break
		end
		task.wait(0.12)
	end

	return changed
end

-- ============================================================================
-- 9. AUTO-RAMEN (Cook & Eat Best Speed / Power / Gem Meal Buff)
-- ============================================================================
local MEAL_PRIORITY = {
	"parfait",    -- +15% ATK/HP, +10% SPD, +25% GEMS
	"dragonbun",  -- +12% ATK, +12% HP
	"shavedice",  -- +8% ATK SPD, +10% ENERGY
	"firecurry",  -- +5% CRIT, +15% CRIT DMG
	"sushi",      -- +5% ATK, +5% HP
	"meatbone",   -- +6% ATK
	"taiyaki",    -- +10% GEMS
	"dango",      -- +3% ATK
	"onigiri",    -- +3% HP
	"ramen",      -- 0.5% HP/s regen
}

local function manageRamen()
	if not CONFIG.AutoRamen then return false end
	local pd = getData()
	local curMeal, leftSec = Ramen.Meal(pd)
	local curRank = 99
	if curMeal then
		local curId = type(curMeal) == "table" and curMeal.id or tostring(curMeal)
		for idx, id in ipairs(MEAL_PRIORITY) do
			if id == curId then curRank = idx; break end
		end
	end

	-- Find highest-priority meal we either already have in bag OR can cook right now
	local bestIdx, bestId = nil, nil
	for idx, mealId in ipairs(MEAL_PRIORITY) do
		local inBag = Ramen.Food and Ramen.Food(pd, mealId) or 0
		local maxCook = (inBag < 1 and Ramen.MaxCook) and (Ramen.MaxCook(pd, mealId) or 0) or 0
		if inBag >= 1 or maxCook >= 1 then
			bestIdx = idx
			bestId = mealId
			break
		end
	end
	if not bestId then return false end

	-- If a meal is already active with >3 min left, ONLY replace it if we unlocked a major tier upgrade (parfait/dragonbun/shavedice/firecurry, >=2 tiers better)!
	if curMeal and (leftSec or 0) > 180 then
		if not (bestIdx <= 4 and bestIdx <= curRank - 2) then
			return false
		end
	end

	local inBag = Ramen.Food and Ramen.Food(pd, bestId) or 0
	if inBag < 1 then
		local rCook = safeInvoke(RF_Ramen, "cook", bestId, 1)
		if type(rCook) == "table" and rCook.ok then
			waitSync()
			inBag = 1
		end
	end
	if inBag >= 1 then
		local rEat = safeInvoke(RF_Ramen, "eat", bestId, false)
		if type(rEat) == "table" and rEat.need == "replace" then
			rEat = safeInvoke(RF_Ramen, "eat", bestId, true)
		end
		if type(rEat) == "table" and rEat.ok then
			log("Ate Ramen buff: " .. bestId .. (curMeal and " (upgraded!)" or "!"))
			waitSync()
			return true
		end
	end
	return false
end

-- ============================================================================
-- 10. AUTO-TAVERN BOUNTIES (Passive Massive Gems / Ore / Eggs / Scrolls / XP)
-- ============================================================================
local function pickTavernParty(pd, quest, busySet)
	local pool = {}
	for key in pairs(pd.owned or {}) do
		if not busySet[key] and Defs.Chars[key] then
			table.insert(pool, key)
		end
	end
	if #pool < quest.size then return nil end

	-- Try greedy + randomized search to maximize Tavern.Met (reqs met + bonus + mult)
	local bestParty, bestScore = nil, -1

	local function evalParty(party)
		if #party ~= quest.size then return -1 end
		local ok, met = pcall(Tavern.Met, pd, quest, party)
		if not ok or type(met) ~= "table" or not met.full or not met.all then
			return -1
		end
		return (met.bonus and 10 or 0) + (met.mult or 0.5)
	end

	-- Build requirement-matching candidates first
	local reqMatches = {}
	for i, req in ipairs(quest.reqs or {}) do
		reqMatches[i] = {}
		for _, key in ipairs(pool) do
			if Tavern.Fits(req, key) then
				table.insert(reqMatches[i], key)
			end
		end
	end

	-- Sort pool to prefer rare/high-grade bench units (better tavern mult!)
	table.sort(pool, function(a, b)
		local ga = tonumber(pd.owned[a]) or 0
		local gb = tonumber(pd.owned[b]) or 0
		if ga ~= gb then return ga > gb end
		local ra = Defs.Chars[a] and Defs.Chars[a].rarity or 1
		local rb = Defs.Chars[b] and Defs.Chars[b].rarity or 1
		return ra < rb
	end)

	-- Construct valid candidate parties (up to 60 quick trials)
	local rng = Random.new(os.clock() * 1000)
	for trial = 1, 60 do
		local party = {}
		local used = {}
		local valid = true

		for i, req in ipairs(quest.reqs or {}) do
			local needN = req.n or 1
			local have = 0
			-- Count already picked that satisfy this req
			for _, k in ipairs(party) do
				if Tavern.Fits(req, k) then have += 1 end
			end
			local cands = reqMatches[i]
			while have < needN do
				if #party >= quest.size or #cands == 0 then
					valid = false
					break
				end
				local picked = nil
				if trial == 1 then
					for _, k in ipairs(cands) do
						if not used[k] then picked = k; break end
					end
				else
					for _ = 1, 10 do
						local k = cands[rng:NextInteger(1, #cands)]
						if not used[k] then picked = k; break end
					end
				end
				if not picked then
					valid = false
					break
				end
				used[picked] = true
				table.insert(party, picked)
				have += 1
			end
			if not valid then break end
		end

		if valid then
			-- Fill remaining slots
			for _, k in ipairs(pool) do
				if #party >= quest.size then break end
				if not used[k] then
					if trial == 1 or rng:NextNumber() < 0.5 then
						used[k] = true
						table.insert(party, k)
					end
				end
			end
			for _, k in ipairs(pool) do
				if #party >= quest.size then break end
				if not used[k] then
					used[k] = true
					table.insert(party, k)
				end
			end
			local sc = evalParty(party)
			if sc > bestScore then
				bestScore = sc
				bestParty = party
				if bestScore >= 11 then break end
			end
		end
	end

	return bestParty, bestScore
end

local lastTavernCheckAt = 0
local function manageTavern(force)
	if not CONFIG.AutoTavern then return false end
	local now = os.clock()
	if not force and now - lastTavernCheckAt < 30 then return false end
	lastTavernCheckAt = now

	local pd = getData()
	if type(pd.guild) ~= "string" or pd.guild == "" then
		if not STATS.noGuildLoggedAt or now - STATS.noGuildLoggedAt > 900 then
			STATS.noGuildLoggedAt = now
			log("NO GUILD: Tavern bounties (up to 445k gems per weekly board) and the Guild Boss are locked. Join or create a guild in-game!")
		end
		return false
	end
	local tav = pd.tav
	if type(tav) ~= "table" then return false end

	local srvNow = Tavern.Now()
	local changed = false

	-- 1. Collect any finished bounties (tav.run maps slot "s1".."s4" -> {at, h, f, i, ...})
	if type(tav.run) == "table" then
		for slot, run in pairs(tav.run) do
			if type(run) == "table" then
				local endsAt = (tonumber(run.at) or 0) + (tonumber(run.h) or 0) * 3600
				if endsAt > 0 and endsAt <= srvNow then
					local r = safeInvoke(RF_Tavern, "collect", slot)
					if type(r) == "table" and r.ok then
						STATS.tavernCollected += 1
						changed = true
						log("Collected Tavern bounty [" .. tostring(slot) .. "]!")
						waitSync()
					end
				end
			end
		end
	end

	pd = getData()
	tav = pd.tav or {}
	local day = Tavern.Day(srvNow)
	local rerolls = (tav.day == day) and (tonumber(tav.re) or 0) or 0
	local board = Tavern.Board(LocalPlayer.UserId, day, rerolls)

	-- Track active runs & busy fighters (exclude active team so we never lock our battle squad!)
	local runningCount = 0
	local busy = {}
	for _, k in ipairs(pd.team or {}) do busy[k] = true end

	local took = {}
	if tav.day == day and type(tav.took) == "table" then
		for k, v in pairs(tav.took) do
			if v then took[tonumber(k) or k] = true end
		end
	end
	if type(tav.run) == "table" then
		for _, run in pairs(tav.run) do
			if type(run) == "table" then
				runningCount += 1
				if run.i then took[tonumber(run.i) or run.i] = true end
				for _, fk in ipairs(run.f or run.p or run.party or {}) do
					busy[fk] = true
				end
			end
		end
	end

	local maxSlots = Defs.HasPass(pd, "vip") and (Tavern.VipSlots or 4) or (Tavern.Slots or 3)
	if runningCount >= maxSlots then return changed end

	-- MASSIVE WEEKLY DOUBLE-BOARD: Once all quests on Board #1 are sent (Tavern.AllSent), invoke FREE Tavern("reroll")
	-- to unlock a brand-new 2nd weekly board (+445k Gems, +5.6k Ore, +1 Beast Egg, +14 Eggs, +72.5k XP Scrolls)!
	local rawTook = (tav.day == day and type(tav.took) == "table") and tav.took or {}
	local allBoardSent = Tavern.AllSent and Tavern.AllSent(pd, rawTook) or false
	if allBoardSent and rerolls < (Tavern.MaxRerolls or 1) then
		local rerollCost = (rerolls < (Tavern.FreeRerolls or 1)) and 0 or (Tavern.RerollCost or 50)
		if (tonumber(pd.gems) or 0) >= rerollCost then
			local r = safeInvoke(RF_Tavern, "reroll")
			if type(r) == "table" and r.ok then
				changed = true
				log("Rerolled completed Tavern board for FREE 2nd weekly board (+445k Gems / +5.6k Ore / +1 Beast Egg / +72.5k XP)!")
				waitSync()
				pd = getData()
				tav = pd.tav or {}
				rerolls = (tav.day == day) and (tonumber(tav.re) or 0) or 0
				board = Tavern.Board(LocalPlayer.UserId, day, rerolls)
				took = {}
				if tav.day == day and type(tav.took) == "table" then
					for k, v in pairs(tav.took) do
						if v then took[tonumber(k) or k] = true end
					end
				end
			end
		end
	end

	-- Tavern.PayAll = true (every quest pays ALL THREE: gems + mats + food!), so run shortest durations first for fastest cashout & slot turnover!
	local openQuests = {}
	for _, q in ipairs(board) do
		if not took[q.idx] then
			if q.idx ~= Tavern.VipQuest or Defs.HasPass(pd, "vip") then
				table.insert(openQuests, q)
			end
		end
	end
	table.sort(openQuests, function(a, b)
		return (a.hours or 24) < (b.hours or 24)
	end)

	for _, q in ipairs(openQuests) do
		if runningCount >= maxSlots then break end
		local party = pickTavernParty(pd, q, busy)
		if party then
			local r = safeInvoke(RF_Tavern, "send", q.idx, party)
			if type(r) == "table" and r.ok then
				STATS.tavernSent += 1
				runningCount += 1
				changed = true
				for _, fk in ipairs(party) do busy[fk] = true end
				log("Sent Tavern bounty #" .. tostring(q.idx) .. " (" .. q.name .. " | " .. q.rk .. ", " .. q.hours .. "h)")
				waitSync()
			end
		end
	end

	return changed
end

-- ============================================================================
-- 11. AUTO-SCROLLS, AUTO-AWAKEN (EVOLVE) & AUTO-SKILL TREE
-- ============================================================================
local function tryAwakenFighter(key)
	if not CONFIG.AutoAwaken then return false end
	local pd = getData()
	if not (pd.owned and pd.owned[key] ~= nil) then return false end
	if pd.evo and pd.evo[key] == true then return false end

	local req = Defs.AwakenReq(key)
	local lv = Defs.LevelOf(pd, key)
	if lv < req.level then return false end

	-- If Mythic needs a craftable medal, craft it with Ore first!
	if req.medal then
		local haveMedals = (pd.medals and tonumber(pd.medals[key])) or 0
		if haveMedals < req.medal then
			local craftOre = Defs.MedalCraftCost(key)
			if craftOre and (tonumber(pd.ore) or 0) >= craftOre then
				local rCraft = safeInvoke(RF_Evolve, key, "craftmedal")
				if type(rCraft) == "table" and rCraft.ok then
					log("Crafted Awakening Medal for " .. key .. " (-" .. tostring(craftOre) .. " ore)")
					waitSync()
					pd = getData()
				else
					return false
				end
			else
				return false
			end
		end
	end

	local can = Defs.CanAwaken(pd, key)
	if not can then return false end

	local r = safeInvoke(RF_Evolve, key)
	if type(r) == "table" and r.ok then
		STATS.evolutions += 1
		log("AWAKENED / EVOLVED " .. string.upper(key) .. "! (Total evolutions: " .. tostring(STATS.evolutions) .. ")")
		waitSync()
		return true
	end
	return false
end

local function feedScrollsAndEvolvePass()
	local changed = false
	local pd = getData()

	-- 1. First awaken anyone already at Level 60, cheapest first. This includes bench Mythics that reached Lv 60
	-- while we were short on ore: they sit at their level cap, so the scroll step below never revisits them.
	for _, t in ipairs((evolveQueue(pd))) do
		if not isAlive() then break end
		if t.xp <= 0 and tryAwakenFighter(t.key) then changed = true end
	end

	-- 2. Feed XP Scrolls to active team carries (push closest-to-60 / highest-rarity unawakened first!)
	if CONFIG.AutoScrolls then
		pd = getData()
		local scrolls = pd.scrolls or {}
		local hasAny = ((scrolls.l or 0) + (scrolls.m or 0) + (scrolls.s or 0)) > 0
		if hasAny then
			local targets = {}
			for _, key in ipairs(pd.team or {}) do
				local lv, cap = Defs.LevelOf(pd, key)
				if lv < cap then
					local isAwake = (pd.evo and pd.evo[key] == true)
					table.insert(targets, {
						key = key,
						lv = lv,
						cap = cap,
						awake = isAwake,
						rar = effectiveRarity(key),
					})
				end
			end
			-- Also immediately level any owned Mythic/Secret on the bench to Lv 60 -> Awaken -> Lv 80 so they graduate straight into the main team!
			local inTeam = {}
			for _, k in ipairs(pd.team or {}) do inTeam[k] = true end
			for key in pairs(pd.owned or {}) do
				if not inTeam[key] and Defs.Chars[key] and effectiveRarity(key) >= 4 then
					local lv, cap = Defs.LevelOf(pd, key)
					if lv < cap then
						table.insert(targets, {
							key = key,
							lv = lv,
							cap = cap,
							awake = (pd.evo and pd.evo[key] == true),
							rar = effectiveRarity(key),
						})
					end
				end
			end
			-- ALWAYS max Secret/Divine carries (rar >= 5, pre-evolved born:true) FIRST, then push unawakened Mythics/team to Lv 60, then cap Lv 80!
			table.sort(targets, function(a, b)
				local aSec, bSec = a.rar >= 5, b.rar >= 5
				if aSec ~= bSec then return aSec end
				if a.awake ~= b.awake then return not a.awake end
				if a.rar ~= b.rar then return a.rar > b.rar end
				return a.lv > b.lv
			end)

			-- Once the team + Mythics/Secrets are capped, take the bench to Lv 60 in evolve-queue order (cheapest first)
			if #targets == 0 and CONFIG.AwakenBenchToo then
				for _, t in ipairs((evolveQueue(pd))) do
					if t.xp > 0 then
						table.insert(targets, { key = t.key, lv = t.lv, cap = 60, awake = false, rar = t.rar })
					end
				end
			end

			for _, t in ipairs(targets) do
				if not isAlive() then break end
				for _, sid in ipairs({ "l", "m", "s" }) do
					while isAlive() do
						pd = getData()
						local lv, cap = Defs.LevelOf(pd, t.key)
						if lv >= math.min(cap, t.cap or cap) then break end
						local have = (pd.scrolls and tonumber(pd.scrolls[sid])) or 0
						if have <= 0 then break end

						local batch = math.min(have, 10)
						local r = safeInvoke(RF_Level, "scroll", t.key, sid, batch)
						if type(r) == "table" and r.ok then
							STATS.scrollsUsed += (tonumber(r.used) or batch)
							changed = true
							waitSync()
							-- Check immediate awakening right as they hit Lv 60!
							if tryAwakenFighter(t.key) then
								changed = true
							end
						else
							break
						end
					end
				end
			end
		end
	end

	-- 3. Auto-spend Skill Tree points for any Lv 80 fighters (when server enables SkillTree)
	if CONFIG.AutoSkillTree and SkillTree.Enabled ~= false then
		pd = getData()
		for _, key in ipairs(pd.team or {}) do
			local free = SkillTree.Free and SkillTree.Free(pd, key) or 0
			if free > 0 then
				-- Branch 1 is primary DPS/Tank/Heal tree in SkillTree.Trees; fallback 2, 3
				for branch = 1, 3 do
					if free <= 0 then break end
					local r = safeInvoke(RF_Skill, "spend", key, branch)
					if type(r) == "table" and r.ok then
						changed = true
						log("Unlocked Skill Tree node (branch " .. tostring(branch) .. ") for " .. key)
						waitSync()
						free = SkillTree.Free and SkillTree.Free(getData(), key) or 0
					end
				end
			end
		end
	end

	return changed
end

-- The upgrade pass and the battle chain both call this; only one may spend scrolls and gems at a time
local feedBusy = false
local function feedScrollsAndEvolve()
	if feedBusy then return false end
	feedBusy = true
	local ok, res = xpcall(feedScrollsAndEvolvePass, debug.traceback)
	feedBusy = false
	if not ok then
		warn("[APL-MAX] feedScrollsAndEvolve error:\n" .. tostring(res))
		return false
	end
	return res
end

-- ============================================================================
-- 11B. AUTO-GUILD, TOKEN SHOP (30k XP SCROLL PACKS!), BOND FOCUS & GEAR CRAFT
-- ============================================================================
local lastGuildCheckAt = 0
local lastWbViewAt = 0
local shopSoldOutUntil = {}

local function manageGuildAndShop(force)
	local changed = false
	local pd = getData()

	-- 1. Guild Check-In, Quests, Milestones, Chest, Boss Loot
	if CONFIG.AutoGuild and type(pd.guild) == "string" and pd.guild ~= "" then
		local now = os.clock()
		if force or now - lastGuildCheckAt >= 45 then
			lastGuildCheckAt = now
			local view = safeInvoke(RF_Guild, "view")
			if type(view) == "table" and view.ok and type(view.guild) == "table" then
				if view.checked == false then
					local r = safeInvoke(RF_Guild, "checkin")
					if type(r) == "table" and r.ok then
						changed = true
						log("Guild Check-In claimed! (+50 Gems, +10 Guild Tokens)")
						waitSync()
					end
				end

				local g = view.guild
				if type(g.chest) == "table" and g.chest.claim == true then
					local r = safeInvoke(RF_Guild, "claim")
					if type(r) == "table" and r.ok then
						changed = true
						log("Opened Guild Chest!")
						waitSync()
					end
				end
				if type(g.boss) == "table" and g.boss.claim == true then
					local r = safeInvoke(RF_Guild, "bossclaim")
					if type(r) == "table" and r.ok then
						changed = true
						log("Claimed Guild Boss loot!")
						waitSync()
					end
				end
				if type(g.quests) == "table" and type(g.quests.list) == "table" then
					for _, q in ipairs(g.quests.list) do
						local isReady = type(q) == "table" and q.id and not q.got and not q.claimed
							and (q.ready == true or ((tonumber(q.have) or 0) >= (tonumber(q.goal) or 999999) and (tonumber(q.goal) or 0) > 0))
						if isReady then
							local r = safeInvoke(RF_Guild, "quest", q.id)
							if type(r) == "table" and r.ok then
								changed = true
								log("Claimed Guild Quest: " .. tostring(q.id) .. " (+Gems & Guild XP!)")
								waitSync()
							end
						end
					end
				end
				if type(g.milestones) == "table" then
					for _, m in ipairs(g.milestones) do
						local isReady = type(m) == "table" and m.id and not m.got and not m.claimed
							and (m.ready == true or ((tonumber(m.have) or 0) >= (tonumber(m.goal) or 999999) and (tonumber(m.goal) or 0) > 0))
						if isReady then
							local r = safeInvoke(RF_Guild, "milestone", m.id)
							if type(r) == "table" and r.ok then
								changed = true
								log("Claimed Guild Milestone: " .. tostring(m.id))
								waitSync()
							end
						end
					end
				end
			end
		end
	end

	-- Guild battle rewards (gems + stones for the best hit of the day / week), from the guild update on
	if CONFIG.AutoGuild and (pd.guild or "") ~= "" and Releases and Releases.HasStarted and Releases.HasStarted("GuildProgression")
		and os.clock() - (STATS.guildBattleClaimAt or -math.huge) >= 900 then
		STATS.guildBattleClaimAt = os.clock()
		for _, period in ipairs({ "day", "week" }) do
			local r = safeInvoke(RF_Guild, "battle", period)
			if type(r) == "table" and r.ok and type(r.msg) == "table" and r.msg.gems then
				changed = true
				log(string.format("Claimed guild battle reward (%s): +%s gems, +%s stones", period, tostring(r.msg.gems), tostring(r.msg.stones or 0)))
				waitSync()
			end
		end
	end

	-- 2. Token Shop (Guild Shop & Arena Shop: 5 Large XP Scrolls = 30k XP first!)
	if CONFIG.AutoTokenShop then
		local shopPlans = {
			{ shop = "guild", order = { "scroll", "crest", "egg", "ore" } },
			{ shop = "arena", order = { "scroll", "crest", "egg", "gems" } },
		}
		-- 1,500 stones a week per shop is a quarter of a Mythic, so save up for them first, unless we're short on XP
		-- and no Mythic is waiting (then scrolls evolve more).
		pd = getData()
		local wantStones = AwakenStones ~= nil and AwakenStones.IsOpen() and (stonesShort(pd) > 0 or xpGemWeight(pd) == 0)
		local now = os.clock()
		for _, plan in ipairs(shopPlans) do
			pd = getData()
			local coins = TokenShop.Coins and TokenShop.Coins(pd, plan.shop) or 0
			local savingForStones = false
			if wantStones then
				local stones = TokenShop.Item(plan.shop, "stones")
				local okLeft, left = pcall(function()
					local day = Meta.Day(Tavern.Now())
					return TokenShop.Left(pd, plan.shop, "stones", Guild.Week(day), day)
				end)
				if stones and okLeft and left > 0 then
					if coins >= stones.price then
						local r = safeInvoke(RF_TokenShop, "buy", plan.shop, "stones")
						if type(r) == "table" and r.ok then
							changed = true
							log("Bought from " .. plan.shop .. " shop: " .. tostring(stones.name))
							waitSync()
							pd = getData()
							coins = TokenShop.Coins(pd, plan.shop) or 0
						end
					else
						savingForStones = true
					end
				end
			end
			if coins >= 10 and not savingForStones then
				for _, itemId in ipairs(plan.order) do
					local item = TokenShop.Item and TokenShop.Item(plan.shop, itemId)
					local soldKey = plan.shop .. "_" .. itemId
					if item and coins >= item.price and (shopSoldOutUntil[soldKey] or 0) <= now then
						while isAlive() and coins >= item.price do
							local r = safeInvoke(RF_TokenShop, "buy", plan.shop, itemId)
							if type(r) == "table" and r.ok then
								changed = true
								log("Bought from " .. plan.shop .. " shop: " .. tostring(item.name))
								waitSync()
								pd = getData()
								coins = TokenShop.Coins and TokenShop.Coins(pd, plan.shop) or 0
							else
								-- Sold out for this week/day; back off for 10 mins
								shopSoldOutUntil[soldKey] = now + 600
								break
							end
						end
					end
				end
			end
		end
	end

	-- 3. Auto-Open Guild Loot Bags & World Boss Loot Bags
	if CONFIG.AutoOpenBags then
		local nowWb = os.clock()
		if force or nowWb - lastWbViewAt >= 180 then
			lastWbViewAt = nowWb
			local rView = safeInvoke(RF_WorldBoss, "view")
			if type(rView) == "table" and rView.ok and type(rView.paid) == "table" then
				waitSync()
			end
		end
		pd = getData()
		local gBags = tonumber(pd.lootBags) or 0
		while isAlive() and gBags > 0 do
			local r = safeInvoke(RF_Guild, "openbag")
			if type(r) == "table" and r.ok then
				changed = true
				log("Opened Guild Loot Bag!")
				waitSync()
				gBags = tonumber(getData().lootBags) or 0
			else
				break
			end
		end
		pd = getData()
		local wbBags = tonumber(pd.wbBags) or 0
		while isAlive() and wbBags > 0 do
			local r = safeInvoke(RF_WorldBoss, "openbag")
			if type(r) == "table" and r.ok then
				changed = true
				log("Opened World Boss Loot Bag! (+5k gems, +500 ore, +20 crests, +1 gear)")
				waitSync()
				wbBags = tonumber(getData().wbBags) or 0
			else
				break
			end
		end
	end

	return changed
end

local lastBondFocusAt = 0
local lastFocusedBondKey = nil
local function manageBondFocus()
	if not CONFIG.AutoBondFocus then return false end
	local now = os.clock()
	if now - lastBondFocusAt < 10 then return false end
	lastBondFocusAt = now

	local pd = getData()
	local team = pd.team or {}
	if #team == 0 then return false end
	-- Bond.Focus(pd, team) ONLY awards Bond XP to fighters inside pd.team!
	local curFocus = (Bond.Focus and Bond.Focus(pd, team)) or pd.bondOn or lastFocusedBondKey

	-- Pick active team fighter with highest reward-value per Bond XP needed (sweeps +5k, +50 crests, +15k, +5% stats, +25k gems!)
	local bestKey, bestRatio = nil, -1

	for _, key in ipairs(team) do
		if (pd.owned and pd.owned[key] ~= nil) and Defs.Chars[key] then
			local xp = Bond.Xp(pd, key)
			local lv = Bond.Level(xp)
			if lv < (Bond.Max or 10) then
				for targetLv = lv + 1, (Bond.Max or 10) do
					local rew = Bond.Rewards and Bond.Rewards[targetLv]
					local bon = Bond.BonusAt and Bond.BonusAt(targetLv)
					local prevBon = Bond.BonusAt and Bond.BonusAt(targetLv - 1)
					local newStatBuff = (type(bon) == "table" and (bon.atk or 0) > ((type(prevBon) == "table" and prevBon.atk) or 0))
					local val = 0
					if type(rew) == "table" then
						val += (tonumber(rew.gems) or 0)
						val += (tonumber(rew.tokens) or 0) * 90
						val += (tonumber(rew.eggs) or 0) * 1000
						if type(rew.scrolls) == "table" then
							val += (tonumber(rew.scrolls.l) or 0) * 600
						end
					end
					if newStatBuff then val += 14000 end
					if val > 0 then
						local needXp = math.max(1, (Bond.Need[targetLv] or 9999) - xp)
						local ratio = val / needXp
						if ratio > bestRatio then
							bestRatio = ratio
							bestKey = key
						end
						break
					end
				end
			end
		end
	end

	if bestKey and bestKey ~= curFocus then
		local r = safeInvoke(RF_Bond, "focus", bestKey)
		if type(r) == "table" and r.ok then
			lastFocusedBondKey = bestKey
			log("Bond focus -> " .. bestKey .. " (Lv " .. tostring(Bond.LevelOf(pd, bestKey)) .. ", " .. tostring(Bond.Xp(pd, bestKey)) .. " XP)")
			waitSync()
			return true
		end
	end
	return false
end

local lastCraftCheckAt = 0
local function manageBlacksmithCraft()
	if not CONFIG.AutoCraftGear and not CONFIG.AutoCraftMythic then return false end
	local now = os.clock()
	if now - lastCraftCheckAt < 15 then return false end
	lastCraftCheckAt = now

	local pd = getData()

	-- 1. Auto-craft Mythic with Mythic Tokens (10 tokens = ANY Mythic, or +1 on owned Mythic carry!)
	if CONFIG.AutoCraftMythic then
		local mTok = tonumber(pd.mythicTokens) or 0
		local mCost = Defs.MythicCraftCost or 10
		if mTok >= mCost then
			local bestKey, bestSc = nil, -1
			for _, key in ipairs(Defs.CharKeys or {}) do
				local c = Defs.Chars[key]
				if c and c.rarity == 4 and not c.born then
					local owned = pd.owned and pd.owned[key] ~= nil
					local totalStars = owned and ((tonumber(pd.owned[key]) or 0) + (tonumber(pd.dupes and pd.dupes[key]) or 0)) or 0
					if not owned or totalStars < (Defs.MaxStars or 5) then
						local simHp, simAtk = Defs.Stats(key, 80, true)
						-- Prefer strongest unowned Mythic first (for collection + team upgrade), then +1 on active team Mythic!
						local sc = (not owned and 1000000 or 0) + (table.find(pd.team or {}, key) and 500000 or 0) + simAtk * 10 + simHp * 0.2
						if sc > bestSc then
							bestSc = sc
							bestKey = key
						end
					end
				end
			end
			if bestKey then
				local r = safeInvoke(RF_Gear, "mythic", bestKey)
				if type(r) == "table" and r.ok then
					log("Crafted Mythic from " .. tostring(mCost) .. " Mythic Tokens: " .. bestKey .. "!")
					waitSync()
					return true
				end
			end
		end
	end

	if not CONFIG.AutoCraftGear then return false end
	local bagCap = Meta.BagCap(pd)
	local count = 0
	for _ in pairs(pd.gear or {}) do count += 1 end
	if count >= bagCap - 6 then return false end

	local legCost = (Meta.CraftFrags and Meta.CraftFrags[Equip.LEGENDARY]) or 150

	-- Track currently worn < +10 R4 pieces by map so we craft exact FREE Limit-Break dupes first!
	local wornNeedByMap = {}
	for _, fk in ipairs(pd.team or {}) do
		for _, gid in ipairs((pd.equip and pd.equip[fk]) or {}) do
			local p = gid and gid ~= "" and pd.gear and pd.gear[gid]
			if p and (tonumber(p.r) or 1) == Equip.LEGENDARY and (tonumber(p.l) or 0) < (Meta.GearBreakMax or 10) then
				local def = Equip.Def(p.t)
				if def and def.map then
					local curBest = wornNeedByMap[def.map]
					if not curBest or (tonumber(p.l) or 0) > curBest.l then
						wornNeedByMap[def.map] = { id = p.t, l = tonumber(p.l) or 0 }
					end
				end
			end
		end
	end

	-- Scan reached maps from highest tier downward; craft exact worn LB dupe first, else best DPS Legendary!
	for i = #Equip.MapOrder, 1, -1 do
		local mapId = Equip.MapOrder[i]
		if Meta.MapReached(pd, mapId) then
			local haveFrags = Meta.Frags(pd, mapId)
			if haveFrags >= legCost then
				local bestId = wornNeedByMap[mapId] and wornNeedByMap[mapId].id or nil
				if not bestId then
					local bestSc = -1
					for id, def in pairs(Equip.Defs) do
						if def.map == mapId and def.r == Equip.LEGENDARY then
							local sc = 0
							for _, st in ipairs(def.stats or {}) do
								if st == "atk" then sc += 3
								elseif st == "spd" or st == "crit" then sc += 2.5
								elseif st == "en" or st == "sp" or st == "critDmg" then sc += 2
								else sc += 1 end
							end
							if sc > bestSc then
								bestSc = sc
								bestId = id
							end
						end
					end
				end
				if bestId then
					local r = safeInvoke(RF_Gear, "craft", bestId)
					if type(r) == "table" and r.ok then
						log("Crafted Legendary gear from " .. mapId .. " frags: " .. tostring(Equip.Defs[bestId].name) .. (wornNeedByMap[mapId] and " (LB Dupe!)" or "!"))
						waitSync()
						return true
					end
				end
			end
		end
	end
	return false
end

local lastPixelmasAt = 0
local function isPixelmasOpen(srvNow)
	if not Pixelmas then return false end
	if type(Pixelmas.Enabled) == "table" and Pixelmas.Enabled.Value == false then return false end
	if type(Pixelmas.IsOpen) == "function" then
		local ok, v = pcall(Pixelmas.IsOpen, srvNow)
		if ok then return v == true end
	end
	if type(Pixelmas.EndAt) == "number" then
		return srvNow < Pixelmas.EndAt
	end
	return true
end

local function needsDailyKrampusWin(pd)
	if not CONFIG.AutoPixelmas or not Pixelmas or not Raid.KrampusEnabled or not Raid.KrampusEnabled.Value then
		return false
	end
	local srvNow = math.floor(ServerClock.Now())
	if not isPixelmasOpen(srvNow) then return false end
	local day = math.floor(srvNow / (Pixelmas.SecondsPerDay or 86400))
	if type(Pixelmas.Rows) ~= "function" then return false end
	local ok, rows = pcall(Pixelmas.Rows, pd.quest, pd.pixelmas, day)
	if not ok or type(rows) ~= "table" then return false end
	for _, row in ipairs(rows) do
		if row.stat == "krampus" and not row.claimed and (tonumber(row.progress) or 0) < (tonumber(row.goal) or 1) then
			return true
		end
	end
	return false
end

local function managePixelmas(force)
	if not CONFIG.AutoPixelmas or not Pixelmas or not RF_PixelmasClaim or not RF_PixelmasCrystal then return false end
	local now = os.clock()
	if not force and (now - lastPixelmasAt) < 15 then return false end
	lastPixelmasAt = now

	local srvNow = math.floor(ServerClock.Now())
	if not isPixelmasOpen(srvNow) then return false end
	local day = math.floor(srvNow / (Pixelmas.SecondsPerDay or 86400))
	local changed = false

	-- 1. Claim completed daily Pixelmas quests (slots 1..6, bonus slot 6 checked after 1..5!)
	local pd = getData()
	if type(Pixelmas.Rows) == "function" then
		for pass = 1, 2 do
			pd = getData()
			local okRows, rows = pcall(Pixelmas.Rows, pd.quest, pd.pixelmas, day)
			if not okRows or type(rows) ~= "table" then break end
			local claimedAny = false
			for slot, row in ipairs(rows) do
				if not row.claimed then
					local ready = (tonumber(row.progress) or 0) >= (tonumber(row.goal) or 999999)
					if row.stat == "bonus" and pass == 2 then
						local otherClaimed = 0
						for s2, r2 in ipairs(rows) do
							if s2 ~= slot and r2.claimed then otherClaimed += 1 end
						end
						ready = otherClaimed >= (tonumber(row.goal) or 5)
					end
					if ready then
						local okCall, okRes, msgOrErr, gained = safeInvokeMulti(RF_PixelmasClaim, day, slot)
						if okCall and okRes == true then
							changed = true
							claimedAny = true
							log(string.format("Pixelmas claimed [%s] (+%s Frost Shards)!", tostring(row.title or slot), tostring(gained or row.reward or "?")))
							waitSync()
							task.wait(0.55)
						elseif force then
							log(string.format("Pixelmas claim [%s] skipped: %s", tostring(row.title or slot), tostring(msgOrErr or "err")))
						end
					end
				end
			end
			if not claimedAny then break end
		end
	end

	-- 2. Auto-spin Frost Crystals whenever Shards >= CrystalPrice (200)
	local price = (type(Pixelmas.CrystalPrice) == "function" and Pixelmas.CrystalPrice()) or 200
	local spinCap = 0
	while isAlive() and spinCap < 20 do
		pd = getData()
		local pix = type(pd.pixelmas) == "table" and pd.pixelmas or {}
		local shards = tonumber(pix.shards) or 0
		local opened = tonumber(pix.opened) or 0
		if shards < price then break end
		local maxAfford = math.floor(shards / price)
		local count = (maxAfford >= 10 and 10) or (maxAfford >= 5 and 5) or 1
		local okCall, okRes, msgOrErr, rewards = safeInvokeMulti(RF_PixelmasCrystal, count, opened, nil, price)
		if okCall and okRes == true then
			changed = true
			spinCap += 1
			local names = {}
			if type(rewards) == "table" and type(Pixelmas.ResultRewards) == "table" then
				for _, idx in ipairs(rewards) do
					local rw = Pixelmas.ResultRewards[idx]
					table.insert(names, rw and tostring(rw.Name) or tostring(idx))
				end
			end
			log(string.format("Pixelmas Frost Crystal x%d -> %s", count, (#names > 0) and table.concat(names, ", ") or "ok!"))
			waitSync()
			task.wait(0.55)
		else
			if force then
				log("Pixelmas Crystal spin skipped: " .. tostring(msgOrErr or "err"))
			end
			break
		end
	end

	-- Hatch any newly spun Winter Eggs right away!
	if changed and (tonumber(getData().winterEggs) or 0) > 0 then
		managePets()
	end
	return changed
end

-- ============================================================================
-- FULL UPGRADE PASS (Called at startup & between stages)
-- ============================================================================
local function runUpgradePass(allowTeamChange, forceAll)
	if upgradingBusy or not isAlive() then return false end
	upgradingBusy = true
	local ok, didChange = xpcall(function()
		local any = false
		applyMaxSpeedSettings()
		runClaims(forceAll)
		if managePixelmas(forceAll) then any = true end
		if manageGuildAndShop(forceAll) then any = true end
		if manageBondFocus() then any = true end
		if manageBlacksmithCraft() then any = true end
		if manageGear() then any = true end
		if runSummons() then any = true end
		if applyAllDupes() then any = true end
		if managePets() then any = true end
		if updateBestTeam(allowTeamChange) then any = true end
		if feedScrollsAndEvolve() then any = true end
		if manageCrests() then any = true end
		if manageRamen() then any = true end
		if manageTavern(forceAll) then any = true end
		return any
	end, debug.traceback)
	upgradingBusy = false
	if not ok then
		warn("[APL-MAX] upgradePass error:\n" .. tostring(didChange))
		return false
	end
	return didChange == true
end

-- ============================================================================
-- 12. ZERO-DELAY SMART STORY PUSH + TURBO BOSS-STAGE FARM ENGINE
-- ============================================================================
local function hideStoryResultPopup()
	if not CONFIG.HideResultPopups then return end
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local rb = pg and pg:FindFirstChild("RollBrawl")
		if not rb then return end
		for _, name in ipairs({ "StoryResult", "RaidResult", "SeasonResult", "GuildBossResult" }) do
			local res = rb:FindFirstChild(name, true)
			if res and res:IsA("GuiObject") and res.Visible then
				res.Visible = false
			end
		end
	end)
end

STATS.failedRaidPower = STATS.failedRaidPower or {}
STATS.raidWinsByKey = STATS.raidWinsByKey or {}
STATS.raidTimes = STATS.raidTimes or {} -- ["diff_boss"] = { sec = smoothed clear seconds, pow = team power at the time }
STATS.raidFailedAt = STATS.raidFailedAt or {}
STATS.failedWavePower = STATS.failedWavePower or {}
STATS.failedRushPower = STATS.failedRushPower or 0
STATS.lastRushAttemptAt = STATS.lastRushAttemptAt or 0
STATS.raidsCleared = STATS.raidsCleared or 0
STATS.lastWbEpoch = STATS.lastWbEpoch or 0
STATS.arenaWins = STATS.arenaWins or 0
STATS.arenaLosses = STATS.arenaLosses or 0
STATS.gbossHits = STATS.gbossHits or 0
STATS.gbossTries = STATS.gbossTries
STATS.gbossDead = STATS.gbossDead or false
STATS.gbossViewAt = STATS.gbossViewAt or 0
STATS.gbossLastTryAt = STATS.gbossLastTryAt or 0
STATS.gbossNextResetAt = STATS.gbossNextResetAt or 0
local lastRaidStartAt = 0
local lastArenaTryAt = 0
local arenaSkipUntil = 0

local function pickStompableWaveMilestone(pd, teamPower)
	if not CONFIG.AutoWaveMilestones or type(Meta.Milestones) ~= "table" or not Balance.ExpectedPower then return nil end
	local bestWave = tonumber(pd.best) or 0
	for _, m in ipairs(Meta.Milestones) do
		if m.sec == "waves" and m.id and m.goal and not (pd.ms and pd.ms[m.id]) and bestWave < m.goal then
			local reqPwr = Balance.ExpectedPower(m.goal) or 999999
			local failedAt = STATS.failedWavePower[m.goal]
			if teamPower >= reqPwr * 1.15 and ((not failedAt) or teamPower >= failedAt * 1.15) then
				return m
			end
		end
	end
	return nil
end

local function salvageGems(rarity)
	local info = Meta.GearRarities and Meta.GearRarities[rarity]
	return info and info.salvage or 0
end

-- Average elemental multiplier our team hits this boss with (damage dealers count more)
local function elementEdge(pd, bk)
	local bossElem = Elements.Foes and Elements.Foes[bk]
	local sum, weight = 0, 0
	for _, k in ipairs(pd.team or {}) do
		local c = Defs.Chars[k]
		local w = (c and (c.class == "ranged" or c.class == "fighter")) and 1.3 or 0.7
		local elem = Elements.Chars and Elements.Chars[k]
		sum += w * ((bossElem and elem and Elements.Mult and Elements.Mult(elem, bossElem)) or 1)
		weight += w
	end
	return weight > 0 and sum / weight or 1
end

local function raidSeconds(pd, d, bk, teamPower)
	local seen = STATS.raidTimes[d .. "_" .. bk]
	local sec
	if seen then
		sec = seen.sec * math.min(1, seen.pow / math.max(1, teamPower))
	else
		sec = math.clamp(65 * Raid.Rec(bk, d) / math.max(1, teamPower * elementEdge(pd, bk)), 5, 150)
		local best = type(pd.pbs) == "table" and tonumber(pd.pbs["rd" .. d .. "_" .. bk])
		-- Personal bests are tenths of a second of battle time, so 2x speed halves them; +10% because a typical clear isn't a record
		if best then sec = math.min(sec, best / 10 / math.max(1, tonumber(pd.speed) or 1) * 1.1) end
	end
	return math.max((Raid.StartGap or 8) + 0.2, sec + 0.5)
end

-- Gems per second of one raid: clear gems + what its drops salvage for (+ scroll XP, only while we're short on XP)
local function raidRate(pd, d, bk, teamPower, xpWeight, stoneGems)
	local info, boss = Raid.Diffs[d], Raid.Bosses[bk]
	local dropSet = boss.set or boss.drops
	local limitedOnly = dropSet and Equip.DropsLimited and Equip.DropsLimited(dropSet, Equip.LEGENDARY) or false
	local value = info.gems or 0
	for i, pct in ipairs(info.odds or {}) do
		local rarity = i + 2 -- odds are listed Epic, Legendary, Mythic
		if not (limitedOnly and rarity == Equip.LEGENDARY) then
			value += pct / 100 * salvageGems(rarity)
		end
	end
	for id, n in pairs((Balance.ScrollRewards.raid or {})[d] or {}) do
		value += n * Balance.ScrollById[id].xp * xpWeight
	end
	if stoneGems and stoneGems > 0 then value += AwakenStones.ForRaid(d) * stoneGems end
	if d == #Raid.Diffs and not (pd.ms and pd.ms.abyss1) then
		value += 8000 -- one-off "Win an ABYSS raid" milestone
	end
	return value / raidSeconds(pd, d, bk, teamPower)
end

-- Returns difficulty, boss key, gems/sec (math.huge when the raid is wanted for something other than its rate)
local function pickSoloRaidTarget(pd, teamPower)
	if not CONFIG.AutoSoloRaid or teamPower < 24000 then return nil, nil, 0 end

	local function isBossReady(d, bk)
		local fKey = tostring(d) .. "_" .. tostring(bk)
		local failedAt = STATS.failedRaidPower[fKey] or STATS.failedRaidPower[d]
		if not failedAt then return true end
		-- Proven bosses (already beaten on this diff/boss) only take a short 2-minute RNG-wipe cooldown
		-- instead of permanent +10% power exile down to Normal!
		if (STATS.raidWinsByKey[fKey] or 0) >= 1 then
			return (os.clock() - (STATS.raidFailedAt[fKey] or 0)) >= 120
		end
		return teamPower >= failedAt * 1.06
	end

	-- Pixelmas daily bonus: grab 1 quick Krampus win when quest slot 2 is incomplete (+80 + 120 = +200 extra Shards!)
	-- OR full Krampus override when CONFIG.FarmKrampus is enabled (Ore + Frost Shards + glacier_leash).
	if Raid.KrampusEnabled and Raid.KrampusEnabled.Value and Raid.Bosses and Raid.Bosses.krampus then
		local srvNow = math.floor(ServerClock.Now())
		if isPixelmasOpen(srvNow) then
			if CONFIG.FarmKrampus then
				local maxD = math.clamp(tonumber(CONFIG.KrampusDiff) or 1, 1, #Raid.Diffs)
				for d = maxD, 1, -1 do
					local diffInfo = Raid.Diffs[d]
					local rec = diffInfo and diffInfo.rec or 999999
					if teamPower >= rec * 0.90 and isBossReady(d, "krampus") then
						return d, "krampus", math.huge
					end
				end
			elseif needsDailyKrampusWin(pd) and teamPower >= ((Raid.Diffs[1] and Raid.Diffs[1].rec) or 20000) and isBossReady(1, "krampus") then
				return 1, "krampus", math.huge
			end
		end
	end

	-- Check if any owned unawakened Mythic needs an Awakening Medal we can't already craft with Ore
	local neededMedalBoss = nil
	local haveOre = tonumber(pd.ore) or 0
	for key in pairs(pd.owned or {}) do
		if not (pd.evo and pd.evo[key]) and Defs.AwakenReq(key).medal and ((pd.medals and pd.medals[key]) or 0) < 1 then
			local craftOre = Defs.MedalCraftCost and Defs.MedalCraftCost(key) or nil
			if not craftOre or haveOre < craftOre then
				local bossKey = Defs.MedalBoss and Defs.MedalBoss(key)
				if bossKey and Raid.Bosses[bossKey] and table.find(Raid.List or {}, bossKey) then
					neededMedalBoss = bossKey
					break
				end
			end
		end
	end

	-- Take the best gems/sec, not the highest difficulty. Measured at Pwr 157k: Normal Arsenal Horror 33 gems/s,
	-- Nightmare 22, Abyss 0 (lost). Normal clears in ~9s, right at the server's 8s raid start gap.
	local xpWeight = xpGemWeight(pd)
	-- The arena shop prices a stone at about 11 gems. While a Mythic is waiting on stones they are what we're short of, so x10
	local stoneGems = 0
	if AwakenStones and AwakenStones.IsOpen() then stoneGems = stonesShort(pd) > 0 and 110 or 11 end
	local bestDiff, bestBoss, bestRate = nil, nil, 0
	for d = 1, #Raid.Diffs do
		for _, bk in ipairs(Raid.List or {}) do
			local needPower = Raid.Diffs[d].rec or math.huge
			if d == #Raid.Diffs and (STATS.raidWinsByKey[d .. "_" .. bk] or 0) < 1 then
				needPower = Raid.Rec(bk, d) * (CONFIG.AbyssPowerMargin or 1.6)
			end
			if teamPower >= needPower and isBossReady(d, bk) then
				local rate = raidRate(pd, d, bk, teamPower, xpWeight, stoneGems)
				-- Medals always drop, so a needed medal boss just wants its fastest clear
				if bk == neededMedalBoss then rate += 1e6 end
				if rate > bestRate then
					bestDiff, bestBoss, bestRate = d, bk, rate
				end
			end
		end
	end
	return bestDiff, bestBoss, bestRate
end

local function chooseNextStoryTarget()
	local pd = getData()
	local teamPower = Meta.TeamPower(pd)

	-- 1. Find the next uncleared Story stage (Push Mode)
	-- Skip any stage we literally just won in the last 10s so 0.08s chaining never replays a stage before PlayerData replicates!
	local pushDiff, pushStage = Story.Continue(pd)
	local prog = Story.Prog(pd, pushDiff)
	local skippedJustWon = false
	STATS.justCleared = STATS.justCleared or {}
	for _ = 1, 3 do
		local fk = tostring(pushDiff) .. "_" .. tostring(pushStage)
		local jc = STATS.justCleared[fk]
		if jc and (os.clock() - jc) < 10 and pushStage < (Story.Count or 45) then
			pushStage += 1
			skippedJustWon = true
		else
			break
		end
	end
	local alreadyCleared = (tonumber(prog[pushStage]) or 0) > 0

	if not alreadyCleared and (Story.Unlocked(prog, pushStage) or skippedJustWon) then
		local failKey = tostring(pushDiff) .. "_" .. tostring(pushStage)
		local failedAt = STATS.failedPower[failKey]
		local recPower = Story.RecPower(pushStage, pushDiff) or 0

		-- Push if we haven't failed it recently, OR our TeamPower grew enough since failing!
		local powerImproved = (not failedAt) or (teamPower >= failedAt * (1 + (CONFIG.PushRetryPowerGain or 0.06)))
		-- Also avoid slamming into a wildly out-of-league stage (>1.65x our power after 1st fail)
		if powerImproved and (not failedAt or teamPower >= recPower * 0.55) then
			STATS.mode = string.format("PUSH %s %s (Pwr %d / Rec %d)", Story.Diff(pushDiff).name, Story.Stage(pushStage).code, teamPower, recPower)
			return pushStage, pushDiff, true
		end
	end

	-- 2. Turbo-Farm Mode: Pick highest-value CLEARED stage we can stomp rapidly!
	-- When sprinting for Account Level 25 (CONTRACTQUEEN +50k gems/15k ore/500 crests), maximize Meta.KillXp / clearTime!
	local levelSprint = CONFIG.AutoLevel25Sprint and ((tonumber(pd.level) or 1) < (CONFIG.SprintTargetLevel or 25))
	local bestStage, bestDiff, bestScore = 1, 1, -1
	local xpWeight = xpGemWeight(pd)

	for diff = #Story.Diffs, 1, -1 do
		if Story.DiffUnlocked(pd, diff) then
			local dProg = Story.Prog(pd, diff)
			for st = Story.Count, 1, -1 do
				local stars = tonumber(dProg[st]) or 0
				if stars > 0 and Story.Unlocked(dProg, st) then
					local failKey = tostring(diff) .. "_" .. tostring(st)
					local failedAt = STATS.failedPower[failKey]
					if failedAt and teamPower < failedAt * 1.05 then
						continue
					end

					local info = Story.Stage(st)
					local rec = Story.RecPower(st, diff) or 1
					-- Only pick farm stages we can clear quickly (Rec <= 1.25x our power, or 3-starred!)
					if rec <= teamPower * 1.25 or (stars >= 3 and rec <= teamPower * 1.45) then
						local stageLv = Story.LevelOf(st, diff)
						-- Untimed stages: 3 waves take ~9s (boss stages ~11s) however strong we are. Guessing lower sends us touring every stage
						local powerRatio = rec / math.max(1, teamPower)
						local estTime = STATS.clearTimes[failKey] or (info.boss and (11 + 60 * powerRatio) or (9 + 45 * powerRatio))
						local valuePerSec
						if levelSprint then
							local fXp = Meta.KillXp("fodder", stageLv)
							local bXp = Meta.KillXp("boss", stageLv)
							local eXp = Meta.KillXp("elite", stageLv)
							local estPlayerXp = info.boss and (8 * fXp + bXp) or (info.elite and (8 * fXp + eXp) or (9 * fXp))
							valuePerSec = estPlayerXp / math.max(5, estTime)
						else
							-- Same unit as raidRate (gems/sec), so the two farms can be compared directly
							local value = Story.ReplayGems(st, diff) or 200
							local drops = Story.DropRates(diff, Story.World(st)) or Equip.DropRates
							local spawns = info.boss and { fodder = 6, elite = 2, boss = 1 } or { fodder = 8, elite = info.elite and 1 or 0 }
							for role, n in pairs(spawns) do
								for _, drop in ipairs(drops[role] or {}) do
									value += n * drop[2] * salvageGems(drop[1])
								end
							end
							local xp = Balance.KillXp(stageLv, "fodder") * (info.boss and 20 or (info.elite and 15 or 10))
							for id, n in pairs(Story.Scrolls(diff, false, info.boss) or {}) do
								xp += n * Balance.ScrollById[id].xp
							end
							local bossBonus = (CONFIG.FarmPreferBossStages and info.boss) and 1.1 or 1.0
							valuePerSec = (value + xp * xpWeight) * bossBonus / math.max(4, estTime)
						end

						if valuePerSec > bestScore then
							bestScore = valuePerSec
							bestStage = st
							bestDiff = diff
						end
					end
				end
			end
		end
	end

	STATS.mode = string.format("%s %s %s (Pwr %d)", levelSprint and "LV25 SPRINT" or "FARM", Story.Diff(bestDiff).name, Story.Stage(bestStage).code, teamPower)
	return bestStage, bestDiff, false, bestScore
end

local function startNextStoryBattle(delaySec)
	if not CONFIG.AutoBattle or not isAlive() then return end
	if battleStarting then return end
	battleStarting = true

	task.spawn(function()
		local ok, err = xpcall(function()
			if delaySec and delaySec > 0 then
				task.wait(delaySec)
			end
			if not isAlive() then return end
			if battleState.inSecret or battleState.inRush or battleState.inWorldBoss or battleState.inGuildBoss or battleState.inArena or battleState.inWavePush then return end

			-- Quick upgrade check between stages (only heavy ops every few seconds)
			if not upgradingBusy then
				local pd = getData()
				-- Fast checks: apply dupes, feed scrolls, awaken!
				if CONFIG.AutoApplyDupes and type(pd.dupes) == "table" and next(pd.dupes) ~= nil then
					applyAllDupes()
				end
				if CONFIG.AutoScrolls or CONFIG.AutoAwaken then
					feedScrollsAndEvolve()
				end
			end

			-- Opportunistic World Boss multi-hit push (damage stacks cumulatively while alive -> chase Bag #1/#2/#3!)
			if CONFIG.AutoWorldBoss then
				local srvNow = ServerClock.Now()
				if WorldBoss.Up(srvNow) then
					local ep = WorldBoss.Epoch(srvNow)
					if STATS.wbEpoch ~= ep then
						STATS.wbEpoch = ep
						STATS.wbHits = 0
						STATS.wbDead = false
						STATS.wbMine = 0
						STATS.wbViewAt = 0
						STATS.wbLastTryAt = 0
						STATS.wbHitSum = 0
						STATS.wbPrevMine = nil
					end
					if not STATS.wbDead and (os.clock() - (STATS.wbLastTryAt or 0)) >= 3 then
						local pdWb = getData()
						local localMine = (type(pdWb.wb) == "table" and tonumber(pdWb.wb.e) == ep) and (tonumber(pdWb.wb.dmg) or 0) or 0
						if localMine > (STATS.wbMine or 0) then
							STATS.wbMine = localMine
						end
						if (os.clock() - (STATS.wbViewAt or 0)) >= 20 or STATS.wbViewAt == 0 then
							STATS.wbViewAt = os.clock()
							local rView = safeInvoke(RF_WorldBoss, "view")
							if type(rView) == "table" and rView.ok then
								STATS.wbDead = (rView.dead == true)
								if tonumber(rView.mine) and tonumber(rView.mine) > (STATS.wbMine or 0) then
									STATS.wbMine = tonumber(rView.mine)
								end
							end
						end
						local mine = STATS.wbMine or 0
						-- Track average damage per run whenever mine jumps
						if STATS.wbPrevMine ~= nil and mine > STATS.wbPrevMine then
							STATS.wbHits = (STATS.wbHits or 0) + 1
							STATS.wbHitSum = (STATS.wbHitSum or 0) + (mine - STATS.wbPrevMine)
						elseif STATS.wbPrevMine == nil and mine > 0 then
							-- Mid-epoch reload: treat existing damage as at least 1 hit baseline
							STATS.wbHits = math.max(1, STATS.wbHits or 0)
							STATS.wbHitSum = math.max(mine, STATS.wbHitSum or 0)
						end
						STATS.wbPrevMine = mine

						local bagAt = WorldBoss.BagAt or { 500000, 5000000, 25000000 }
						local maxBags = math.min(#bagAt, tonumber(CONFIG.WorldBossMaxBags) or 3)
						local targetBag, targetDmg = nil, nil
						for bi = 1, maxBags do
							local req = tonumber(bagAt[bi]) or math.huge
							if mine < req then
								targetBag = bi
								targetDmg = req
								break
							end
						end

						if not STATS.wbDead and targetBag and targetDmg then
							local shouldHit = (mine == 0)
							local avgHit = ((STATS.wbHits or 0) > 0) and ((STATS.wbHitSum or mine) / STATS.wbHits) or 0
							if not shouldHit and avgHit > 0 then
								local needHits = math.ceil((targetDmg - mine) / avgHit)
								shouldHit = needHits <= (tonumber(CONFIG.WorldBossMaxHitsPerBag) or 20)
							end
							if shouldHit then
								STATS.wbLastTryAt = os.clock()
								safeInvoke(RF_Story, "leave")
								task.wait(0.15)
								local rWb = safeInvoke(RF_WorldBoss, "fight")
								if type(rWb) == "table" and rWb.ok then
									STATS.lastWbEpoch = ep
									battleState.inWorldBoss = true
									battleState.inStory = false
									battleState.stageStartedAt = os.clock()
									battleState.lastEventAt = os.clock()
									STATS.mode = string.format("WORLD BOSS -> Bag #%d (%.2fM / %.2fM)", targetBag, mine / 1e6, targetDmg / 1e6)
									log(string.format("Joined WORLD BOSS for Bag #%d! (%.2fM / %.2fM, avg %.2fM/hit)", targetBag, mine / 1e6, targetDmg / 1e6, avgHit / 1e6))
									return
								elseif type(rWb) == "table" and rWb.dead then
									STATS.wbDead = true
								end
							end
						end
					end
				end
			end

			-- Opportunistic Daily Guild Boss hits (uses all 3 daily attempts -> gboss10, gkill5, Guild Loot Bags & keeps guild active!)
			if CONFIG.AutoGuildBoss and RF_Guild and (os.clock() - (STATS.gbossLastTryAt or 0)) >= 8 then
				local pdGb = getData()
				if pdGb.guild and pdGb.guild ~= "" then
					local nowClock = os.clock()
					local viewDue = (STATS.gbossViewAt == 0)
						or (STATS.gbossNextResetAt > 0 and ServerClock.Now() >= STATS.gbossNextResetAt)
						or (not STATS.gbossDead and (STATS.gbossTries or 0) <= 0 and (nowClock - STATS.gbossViewAt) >= 900)
						or (STATS.gbossDead and (nowClock - STATS.gbossViewAt) >= 1800)
					if viewDue then
						STATS.gbossViewAt = nowClock
						local rView = safeInvoke(RF_Guild, "view")
						local b = (type(rView) == "table" and rView.ok and type(rView.guild) == "table") and rView.guild.boss or nil
						if type(b) == "table" then
							STATS.gbossTries = tonumber(b.tries) or 0
							STATS.gbossDead = (b.dead == true)
							STATS.gbossName = tostring(b.name or "Guild Boss")
							STATS.gbossTier = tonumber(b.tier) or 1
							if tonumber(b.left) and tonumber(b.left) > 0 then
								STATS.gbossNextResetAt = ServerClock.Now() + tonumber(b.left) + 10
							end
							if b.claim == true then
								local rCl = safeInvoke(RF_Guild, "bossclaim")
								if type(rCl) == "table" and rCl.ok then
									log("Claimed Guild Boss loot!")
									waitSync()
								end
							end
						else
							STATS.gbossTries = 0
						end
					end

					if not STATS.gbossDead and (STATS.gbossTries or 0) > 0 then
						STATS.gbossLastTryAt = nowClock
						safeInvoke(RF_Story, "leave")
						safeInvoke(RF_Raid, "leave")
						task.wait(0.2)
						local rGb = safeInvoke(RF_Guild, "bossstart")
						if type(rGb) == "table" and rGb.ok then
							STATS.gbossTries = math.max(0, (STATS.gbossTries or 1) - 1)
							battleState.inGuildBoss = true
							battleState.inStory = false
							battleState.stageStartedAt = os.clock()
							battleState.lastEventAt = os.clock()
							STATS.mode = string.format("GUILD BOSS T%d %s (%d tries left)", STATS.gbossTier or 1, STATS.gbossName or "Boss", STATS.gbossTries)
							log(string.format("Started GUILD BOSS T%d %s (attempts left after: %d)", STATS.gbossTier or 1, STATS.gbossName or "Boss", STATS.gbossTries))
							return
						else
							local msg = type(rGb) == "table" and tostring(rGb.msg) or "err"
							log("Guild Boss skipped: " .. msg)
							local low = string.lower(msg)
							if string.find(low, "attempt", 1, true) or string.find(low, "dead", 1, true) or string.find(low, "tomorrow", 1, true) or string.find(low, "no ", 1, true) then
								STATS.gbossTries = 0
							end
							STATS.gbossViewAt = nowClock
						end
					end
				end
			end

			-- Opportunistic Arena Season fights (uses free regenerating tickets + bonus tickets vs weakest opponent!)
			if CONFIG.AutoArenaSeason and ArenaSeason and RF_ArenaSeason then
				local srvNow = math.floor(ServerClock.Now())
				local arPd = getData()
				local arenaOn = (type(ArenaSeason.IsOn) == "function") and ArenaSeason.IsOn(srvNow) or false
				local lvOk = (type(ArenaSeason.LevelOk) == "function") and ArenaSeason.LevelOk(arPd) or false
				if arenaOn and lvOk and (os.clock() - lastArenaTryAt) >= 8 and os.clock() >= arenaSkipUntil then
					local _tk = (type(ArenaSeason.Tickets) == "function") and ArenaSeason.Tickets(arPd.ar, srvNow) or 0
					local tickets = tonumber(_tk) or 0
					local _bl = (type(ArenaSeason.BonusLeft) == "function") and ArenaSeason.BonusLeft(arPd.ar, srvNow) or 0
					local bonusLeft = tonumber(_bl) or 0
					local bonusStock = (type(arPd.ar) == "table" and tonumber(arPd.ar.bonus)) or 0
					if tickets > 0 or (bonusLeft > 0 and bonusStock > 0) then
						lastArenaTryAt = os.clock()
						safeInvoke(RF_Story, "leave")
						safeInvoke(RF_Raid, "leave")
						task.wait(0.2)
						local rFind = safeInvoke(RF_ArenaSeason, "find")
						if not (type(rFind) == "table" and rFind.ok and type(rFind.list) == "table") then
							safeInvoke(RF_ArenaSeason, "open")
							task.wait(0.15)
							rFind = safeInvoke(RF_ArenaSeason, "find")
						end
						if type(rFind) == "table" and rFind.ok and type(rFind.list) == "table" and #rFind.list > 0 then
							local myPow = tonumber(rFind.power) or Meta.TeamPower(arPd)
							local function pickWeakest(list)
								local bestOpp, bestPow = nil, math.huge
								for _, opp in ipairs(list) do
									if type(opp) == "table" and opp.userId ~= nil then
										local limit = ArenaSeason.SamePlayerFights or 3
										local fCount = (not opp.bot and type(ArenaSeason.FightsAgainst) == "function") and (ArenaSeason.FightsAgainst(arPd.ar, opp.userId, srvNow) or 0) or 0
										local op = tonumber(opp.power) or math.huge
										if fCount < limit and op < bestPow then
											bestPow = op
											bestOpp = opp
										end
									end
								end
								return bestOpp, bestPow
							end
							local bestOpp, bestPow = pickWeakest(rFind.list)
							-- Free refresh once if weakest opponent is much stronger than us
							if bestOpp and bestPow > myPow * 1.20 then
								local _rf = (type(ArenaSeason.Refreshes) == "function") and ArenaSeason.Refreshes(arPd.ar, srvNow) or 0
								local freeRef = tonumber(_rf) or 0
								if freeRef > 0 then
									local rRef = safeInvoke(RF_ArenaSeason, "refresh")
									if type(rRef) == "table" and rRef.ok and type(rRef.list) == "table" and #rRef.list > 0 then
										local cand, candPow = pickWeakest(rRef.list)
										if cand and candPow < bestPow then
											bestOpp, bestPow = cand, candPow
										end
									end
								end
							end
							if bestOpp and bestPow <= myPow * 1.25 then
								local rFight = safeInvoke(RF_ArenaSeason, "fight", bestOpp.userId)
								if type(rFight) == "table" and rFight.ok then
									battleState.inArena = true
									battleState.inStory = false
									battleState.stageStartedAt = os.clock()
									battleState.lastEventAt = os.clock()
									STATS.mode = string.format("ARENA vs %s (%d vs %d)", tostring(bestOpp.name or "foe"), myPow, bestPow)
									log(string.format("Started ARENA vs %s (Pwr %d vs %d, tickets left: %d%s)", tostring(bestOpp.name or "foe"), myPow, bestPow, math.max(0, tickets - 1), (tickets == 0 and " +bonus" or "")))
									return
								else
									log("Arena fight skipped: " .. tostring(type(rFight) == "table" and rFight.msg or "err"))
									arenaSkipUntil = os.clock() + 30
								end
							else
								-- Wait 2 minutes before refreshing again if opponents are all out of range
								arenaSkipUntil = os.clock() + 120
							end
						else
							arenaSkipUntil = os.clock() + 30
						end
					end
				end
			end

			-- Opportunistic Infinite Wave Milestone Push (W30/W50/W75/W100 when we completely outscale it!)
			if CONFIG.AutoWaveMilestones then
				local pdNow = getData()
				local myPow = Meta.TeamPower(pdNow)
				local waveMs = pickStompableWaveMilestone(pdNow, myPow)
				if waveMs then
					safeInvoke(RF_Story, "leave")
					battleState.inStory = false
					battleState.inWavePush = true
					battleState.waveTarget = waveMs.goal
					battleState.wavePeak = tonumber(pdNow.wave) or 0
					battleState.wavePushStartedAt = os.clock()
					battleState.lastEventAt = os.clock()
					STATS.mode = string.format("WAVE PUSH -> W%d (+%d gems, Pwr %d)", waveMs.goal, tonumber(waveMs.gems) or 0, myPow)
					log(string.format("Pushing Infinite Wave %d -> %d for Milestone [%s] (+%d gems, +%d eggs)!",
						tonumber(pdNow.best) or 0, waveMs.goal, waveMs.id, tonumber(waveMs.gems) or 0, tonumber(waveMs.eggs) or 0))
					return
				end
			end

			-- Opportunistic Boss Rush if strong enough & off cooldown (backs off on partial clear so it never loops!)
			if CONFIG.AutoBossRush and not BossRush.Locked then
				local pdNow = getData()
				local myPow = Meta.TeamPower(pdNow)
				local srvNow = ServerClock.Now()
				local lastClear = tonumber(pdNow.rushClearAt) or 0
				local rushReady = (srvNow - lastClear) >= (BossRush.Cooldown or 3600)
				local notOnFailBackoff = ((os.clock() - (STATS.lastRushAttemptAt or 0)) >= 900)
					and (myPow >= (STATS.failedRushPower or 0) * 1.15)
				if myPow >= (CONFIG.BossRushMinPower or 75000) and rushReady and notOnFailBackoff then
					safeInvoke(RF_Story, "leave")
					task.wait(0.15)
					local rRush = safeInvoke(RF_Rush, "start", "bijuu")
					if type(rRush) == "table" and rRush.ok then
						STATS.lastRushAttemptAt = os.clock()
						battleState.inRush = true
						battleState.inStory = false
						battleState.lastEventAt = os.clock()
						STATS.mode = string.format("BOSS RUSH (Pwr %d)", myPow)
						log("Started TAILED BEAST BOSS RUSH! (Pwr " .. tostring(myPow) .. ")")
						return
					end
				end
			end

			local stage, diff, isPush, storyRate = chooseNextStoryTarget()
			hideStoryResultPopup()

			-- SOLO RAID: runs whenever blocked on Story Push (FARM mode), OR for initial SoloRaidInitialWins — paused during Lv25 Sprint since Raids give 0 Account XP!
			local pdRaid = getData()
			local myPowRaid = Meta.TeamPower(pdRaid)
			local isLevelSprint = CONFIG.AutoLevel25Sprint and ((tonumber(pdRaid.level) or 1) < (CONFIG.SprintTargetLevel or 25))
			local needInitialRaids = ((tonumber(pdRaid.raidWins) or 0) < (CONFIG.SoloRaidInitialWins or 10) and myPowRaid >= 35000)
			if not isLevelSprint and (not isPush or needInitialRaids) and CONFIG.AutoSoloRaid then
				local myPow = myPowRaid
				local rDiff, rBoss, rRate = pickSoloRaidTarget(pdRaid, myPow)
				if rDiff and rBoss and (isPush or needInitialRaids or rRate >= (storyRate or 0)) then
					local gapLeft = (Raid.StartGap or 8) - (os.clock() - lastRaidStartAt)
					if gapLeft > 0 and gapLeft < 9 then
						task.wait(gapLeft + 0.1)
					end
					if not isAlive() then return end
					-- MUST leave Story first so server doesn't reject with "Finish your story stage / boss rush first"!
					safeInvoke(RF_Story, "leave")
					task.wait(0.15)
					local rCreate = safeInvoke(RF_Raid, "create", rDiff, rBoss)
					if not (type(rCreate) == "table" and rCreate.ok) then
						safeInvoke(RF_Raid, "leave")
						task.wait(0.15)
						rCreate = safeInvoke(RF_Raid, "create", rDiff, rBoss)
					end
					if type(rCreate) == "table" and rCreate.ok then
						local rStart = safeInvoke(RF_Raid, "start")
						if type(rStart) == "table" and rStart.ok then
							lastRaidStartAt = os.clock()
							battleState.inRaid = true
							battleState.inStory = false
							battleState.raidDiff = rDiff
							battleState.raidBoss = rBoss
							battleState.stageStartedAt = os.clock()
							battleState.lastEventAt = os.clock()
							STATS.mode = string.format("SOLO RAID %s %s (Pwr %d)", Raid.Diffs[rDiff].name, Raid.Bosses[rBoss].name, myPow)
							log("Started SOLO RAID " .. Raid.Diffs[rDiff].name .. " vs " .. Raid.Bosses[rBoss].name .. " (Pwr " .. tostring(myPow) .. ")")
							return
						else
							log("Solo Raid start failed: " .. tostring(type(rStart) == "table" and rStart.msg or "err"))
							safeInvoke(RF_Raid, "leave")
						end
					else
						log("Solo Raid create failed: " .. tostring(type(rCreate) == "table" and rCreate.msg or "err"))
					end
				end
			end

			battleState.lastStoryCallAt = os.clock()
			local r = safeInvoke(RF_Story, "start", stage, diff)
			if type(r) == "table" and r.ok then
				battleState.inStory = true
				battleState.stage = stage
				battleState.diff = diff
				battleState.stageStartedAt = os.clock()
				battleState.lastEventAt = os.clock()
				hideStoryResultPopup()
				log(string.format("Started %s %s [%s] (Pwr %d)", Story.Diff(diff).name, Story.Stage(stage).code, isPush and "PUSH" or "FARM", Meta.TeamPower(getData())))
			else
				local msg = type(r) == "table" and tostring(r.msg) or "err"
				-- If bag full, salvage immediately and retry!
				if string.find(string.lower(msg), "bag", 1, true) or string.find(string.lower(msg), "gear", 1, true) then
					manageGear()
				end
			end
		end, debug.traceback)
		battleStarting = false
		if not ok then
			warn("[APL-MAX] startNextStoryBattle error:\n" .. tostring(err))
		end
	end)
end

-- ============================================================================
-- BATTLE EVENT LISTENER (ZERO-DELAY INSTANT CHAINING!)
-- ============================================================================
STATE.connect(RE_Battle.OnClientEvent, function(eventName, payload)
	if not isAlive() then return end
	battleState.lastEventAt = os.clock()

	if eventName == "storyend" and type(payload) == "table" then
		battleState.inStory = false
		local st = tonumber(payload.stage) or battleState.stage
		local df = tonumber(payload.diff) or battleState.diff or 1
		local elapsed = math.max(1, os.clock() - (battleState.stageStartedAt or os.clock()))
		local key = tostring(df) .. "_" .. tostring(st)

		if payload.win then
			STATS.stagesCleared += 1
			STATS.failedPower[key] = nil
			STATS.justCleared = STATS.justCleared or {}
			STATS.justCleared[key] = os.clock()
			local prev = STATS.clearTimes[key]
			STATS.clearTimes[key] = prev and (prev * 0.6 + elapsed * 0.4) or elapsed
			log(string.format("WIN %s %s in %.1fs (stars:%s) | Total clears: %d", Story.Diff(df).name, Story.Stage(st) and Story.Stage(st).code or tostring(st), elapsed, tostring(payload.stars or "?"), STATS.stagesCleared))
		else
			STATS.stagesFailed += 1
			local curPwr = Meta.TeamPower(getData())
			STATS.failedPower[key] = curPwr
			log(string.format("WALL %s %s at Pwr %d -> switching to Turbo-Farm until stronger", Story.Diff(df).name, Story.Stage(st) and Story.Stage(st).code or tostring(st), curPwr))
		end

		hideStoryResultPopup()

		-- INSTANTLY chain next stage (0.08s instead of 5.0s Story.AutoDelay!)
		if CONFIG.AutoBattle then
			startNextStoryBattle(0.08)
		end

	elseif eventName == "raidend" and type(payload) == "table" then
		battleState.inRaid = false
		local rDiff = tonumber(payload.diff) or battleState.raidDiff or 1
		local rBoss = battleState.raidBoss or "unknown"
		local fKey = tostring(rDiff) .. "_" .. tostring(rBoss)
		local bossName = (Raid.Bosses[rBoss] and Raid.Bosses[rBoss].name) or tostring(rBoss)
		local elapsed = math.max(1, os.clock() - (battleState.stageStartedAt or os.clock()))
		if payload.result == "win" then
			STATS.raidsCleared = (STATS.raidsCleared or 0) + 1
			STATS.raidWinsByKey[fKey] = (STATS.raidWinsByKey[fKey] or 0) + 1
			STATS.failedRaidPower[fKey] = nil
			STATS.failedRaidPower[rDiff] = nil
			STATS.raidFailedAt[fKey] = nil
			local seen = STATS.raidTimes[fKey]
			STATS.raidTimes[fKey] = { sec = seen and (seen.sec * 0.6 + elapsed * 0.4) or elapsed, pow = Meta.TeamPower(getData()) }
			log(string.format("RAID WIN (%s %s) in %.1fs! | Total raids: %d", Raid.Diffs[rDiff] and Raid.Diffs[rDiff].name or tostring(rDiff), bossName, elapsed, STATS.raidsCleared))
		else
			local curPwr = Meta.TeamPower(getData())
			STATS.failedRaidPower[fKey] = curPwr
			STATS.raidFailedAt[fKey] = os.clock()
			log(string.format("RAID WALL (%s %s) at Pwr %d -> falling back to next boss/diff", Raid.Diffs[rDiff] and Raid.Diffs[rDiff].name or tostring(rDiff), bossName, curPwr))
		end
		hideStoryResultPopup()
		if CONFIG.AutoBattle then
			task.spawn(function()
				safeInvoke(RF_Raid, "back")
				startNextStoryBattle(0.2)
			end)
		end

	elseif eventName == "secret" then
		if CONFIG.AutoSecretBoss then
			task.spawn(function()
				local r = safeInvoke(RF_Secret, "fight")
				if type(r) == "table" and r.ok then
					battleState.inSecret = true
					log("Accepted SECRET BOSS fight!")
				end
			end)
		end

	elseif eventName == "secretend" then
		battleState.inSecret = false
		if CONFIG.AutoBattle then
			startNextStoryBattle(0.25)
		end

	elseif eventName == "rushwin" then
		task.spawn(function()
			safeInvoke(RF_Rush, "continue")
		end)

	elseif eventName == "rushend" then
		battleState.inRush = false
		local pdR = getData()
		if (tonumber(pdR.rushClearAt) or 0) == 0 or (ServerClock.Now() - (tonumber(pdR.rushClearAt) or 0)) > 60 then
			STATS.failedRushPower = Meta.TeamPower(pdR)
			STATS.lastRushAttemptAt = os.clock()
		end
		if CONFIG.AutoBattle then
			task.spawn(function()
				safeInvoke(RF_Rush, "leave")
				startNextStoryBattle(0.25)
			end)
		end

	elseif eventName == "arenaend" and type(payload) == "table" then
		battleState.inArena = false
		local elapsed = math.max(1, os.clock() - (battleState.stageStartedAt or os.clock()))
		if payload.result == "win" or payload.win == true then
			STATS.arenaWins = (STATS.arenaWins or 0) + 1
			log(string.format("ARENA WIN in %.1fs! (+%s tokens | W:%d L:%d)", elapsed, tostring(payload.tokens or payload.tok or (ArenaSeason and ArenaSeason.WinTokensNow and ArenaSeason.WinTokensNow(ServerClock.Now())) or "?"), STATS.arenaWins, STATS.arenaLosses or 0))
		else
			STATS.arenaLosses = (STATS.arenaLosses or 0) + 1
			arenaSkipUntil = os.clock() + 120
			log(string.format("ARENA LOSS in %.1fs (backing off 2m | W:%d L:%d)", elapsed, STATS.arenaWins or 0, STATS.arenaLosses))
		end
		if CONFIG.AutoBattle then
			hideStoryResultPopup()
			task.spawn(function()
				if RF_ArenaSeason then safeInvoke(RF_ArenaSeason, "leave", nil) end
				hideStoryResultPopup()
				startNextStoryBattle(0.25)
			end)
		end

	elseif eventName == "gbossend" and type(payload) == "table" then
		battleState.inGuildBoss = false
		if payload.world then
			battleState.inWorldBoss = false
			STATS.wbViewAt = 0
		end
		local elapsed = math.max(1, os.clock() - (battleState.stageStartedAt or os.clock()))
		local dmg = tonumber(payload.dmg or payload.damage) or 0
		if not payload.world and not payload.dummy then
			STATS.gbossHits = (STATS.gbossHits or 0) + 1
			STATS.gbossViewAt = 0 -- refresh tries/dead/claim on next check
			log(string.format("GUILD BOSS HIT #%d done in %.1fs! (dmg: %s | dead: %s)", STATS.gbossHits, elapsed, dmg > 0 and tostring(math.floor(dmg)) or "?", tostring(payload.dead == true)))
		end
		hideStoryResultPopup()
		if CONFIG.AutoBattle then
			startNextStoryBattle(0.35)
		end

	elseif eventName == "worldboss" and type(payload) == "table" then
		if payload.done or payload.ended or payload.paid or payload.dead or payload.over then
			battleState.inWorldBoss = false
			STATS.wbViewAt = 0
			if payload.dead then STATS.wbDead = true end
			if CONFIG.AutoBattle then
				startNextStoryBattle(0.35)
			end
		end

	elseif (eventName == "state" or eventName == "wave") and type(payload) == "table" then
		battleState.inStory = (payload.story ~= nil and payload.story ~= false)
		battleState.inSecret = (payload.secret ~= nil and payload.secret ~= false)
		battleState.inRush = (payload.rush ~= nil and payload.rush ~= false)
		battleState.inRaid = (payload.raid ~= nil and payload.raid ~= false)
		battleState.inArena = (payload.arena ~= nil and payload.arena ~= false)
		if payload.worldboss ~= nil or payload.wb ~= nil then
			battleState.inWorldBoss = (payload.worldboss ~= nil and payload.worldboss ~= false) or (payload.wb ~= nil and payload.wb ~= false)
		elseif battleState.inWorldBoss and (battleState.inStory or battleState.inRaid or (os.clock() - (battleState.stageStartedAt or 0) > 12 and payload.wave ~= nil)) then
			battleState.inWorldBoss = false
		end
		if battleState.inStory then
			hideStoryResultPopup()
		end
		-- Track Infinite Wave Milestone push completion or wipe
		if battleState.inWavePush and not battleState.inStory and not battleState.inRaid and not battleState.inRush and not battleState.inSecret then
			local curW = tonumber(payload.wave) or tonumber(getData().wave) or 0
			local bestW = tonumber(getData().best) or 0
			if curW > (battleState.wavePeak or 0) then
				battleState.wavePeak = curW
			end
			if battleState.waveTarget and bestW >= battleState.waveTarget then
				log("Cleared Infinite Wave " .. tostring(bestW) .. "! Claiming milestone...")
				battleState.inWavePush = false
				battleState.waveTarget = nil
				task.spawn(function()
					runClaims(true)
					startNextStoryBattle(0.2)
				end)
			elseif battleState.wavePeak >= 10 and curW > 0 and curW < battleState.wavePeak - 2 and (os.clock() - (battleState.wavePushStartedAt or 0)) > 15 then
				local curPwr = Meta.TeamPower(getData())
				if battleState.waveTarget then
					STATS.failedWavePower[battleState.waveTarget] = curPwr
				end
				log("Infinite Wave push wiped at W" .. tostring(battleState.wavePeak) .. " -> resuming Story/Raid")
				battleState.inWavePush = false
				battleState.waveTarget = nil
				startNextStoryBattle(0.2)
			end
		end
	elseif eventName == "cleared" and type(payload) == "table" then
		if payload.story then
			battleState.inStory = true
		end
	end
end)

-- ============================================================================
-- ANTI-AFK PROTECTION
-- ============================================================================
if CONFIG.AntiAfk and VirtualUser then
	STATE.connect(LocalPlayer.Idled, function()
		if not isAlive() then return end
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
end

-- ============================================================================
-- BACKGROUND MAINTENANCE, SUMMONING & BATTLE WATCHDOG LOOPS
-- ============================================================================
-- Loop 1: Continuous High-Speed Summoning & Upgrades (runs while fighting!)
task.spawn(function()
	if setIdentity then pcall(setIdentity, 8) end
	log("=== ANIME PIXEL LEGENDS MAX-SPEED EVOLUTION ENGINE STARTED ===")

	-- Initial full power explosion pass BEFORE entering Story
	runUpgradePass(true, true)

	-- Drain spendable gems in rapid x50 batches right at start if AutoSummon is on
	if CONFIG.AutoSummon then
		local batchCap, idleTries = 0, 0
		while isAlive() and batchCap < 20 and idleTries < 12 do
			local didRoll = runSummons()
			if not didRoll then
				if summonSpendable(getData()) < 1000 or isWaitingForNewMythic(getData()) then break end
				idleTries += 1
				task.wait(0.35)
			else
				batchCap += 1
				applyAllDupes()
				task.wait(0.2)
			end
		end
		-- Rebuild team & apply gear/crests/scrolls with all newly pulled Mythics/Legendaries!
		runUpgradePass(true, true)
	end

	-- Kick off Story Push / Turbo-Farm immediately!
	initialSetupDone = true
	if CONFIG.AutoBattle then
		startNextStoryBattle(0.1)
	end

	-- Continuous maintenance loop (upgrades, claims, gear, crests, pets, ramen, tavern, evolves)
	while isAlive() do
		task.wait(3.0)
		if not isAlive() then break end
		if not CONFIG.Enabled then continue end

		-- Rapidly spend any surplus gems above reserve in x50/x10 chunks
		if CONFIG.AutoSummon then
			if summonSpendable(getData()) >= 5000 and runSummons() then
				applyAllDupes()
			end
		end

		-- Full upgrade pass (only swaps team when not mid-battle so we don't interrupt a clear)
		runUpgradePass(not (battleState.inStory or battleState.inRaid or battleState.inRush or battleState.inSecret or battleState.inWorldBoss or battleState.inGuildBoss or battleState.inArena), false)
	end
end)

-- Loop 2: Battle Watchdog (ensures 100% uptime & zero stalls!)
task.spawn(function()
	if setIdentity then pcall(setIdentity, 8) end
	while isAlive() do
		task.wait(4.0)
		if not isAlive() then break end
		if not CONFIG.Enabled then continue end

		hideStoryResultPopup()

		if initialSetupDone and CONFIG.AutoBattle and not battleStarting then
			local sinceEvent = os.clock() - battleState.lastEventAt
			local sinceCall = os.clock() - battleState.lastStoryCallAt

			-- Safety recovery if Raid, WorldBoss, or WavePush ever hangs without an end event
			if battleState.inRaid and sinceEvent > 45 then
				battleState.inRaid = false
				safeInvoke(RF_Raid, "back")
				startNextStoryBattle(0.2)
			elseif battleState.inWorldBoss and (sinceEvent > 45 or (os.clock() - (battleState.stageStartedAt or 0)) > (WorldBoss.Limit or 300) + 20) then
				battleState.inWorldBoss = false
				startNextStoryBattle(0.2)
			elseif battleState.inGuildBoss and (sinceEvent > 45 or (os.clock() - (battleState.stageStartedAt or 0)) > (((Guild and Guild.BossTime) or 60) + 25)) then
				battleState.inGuildBoss = false
				STATS.gbossViewAt = 0
				startNextStoryBattle(0.2)
			elseif battleState.inArena and (sinceEvent > 45 or (os.clock() - (battleState.stageStartedAt or 0)) > (((ArenaSeason and ArenaSeason.TimeLimit) or 60) + 20)) then
				battleState.inArena = false
				if RF_ArenaSeason then safeInvoke(RF_ArenaSeason, "leave", nil) end
				startNextStoryBattle(0.2)
			elseif battleState.inWavePush then
				local pdW = getData()
				local bestW = tonumber(pdW.best) or 0
				if (battleState.waveTarget and bestW >= battleState.waveTarget) or sinceEvent > 35 then
					battleState.inWavePush = false
					battleState.waveTarget = nil
					runClaims(true)
					startNextStoryBattle(0.2)
				end
			elseif not battleState.inSecret and not battleState.inRush and not battleState.inRaid and not battleState.inWorldBoss and not battleState.inGuildBoss and not battleState.inArena then
				-- If we dropped back to Infinite or stalled for >28s, immediately launch Story/Raid!
				if (not battleState.inStory and sinceCall > 8) or (sinceEvent > 28 and sinceCall > 12) then
					battleState.inStory = false
					startNextStoryBattle(0.1)
				end
			end
		end
	end
end)

STATE.onCleanup(function()
	stopped = true
	pcall(function()
		if type(RunService.Set3dRenderingEnabled) == "function" then
			RunService:Set3dRenderingEnabled(true)
		end
	end)
	log("Stopped cleanly.")
end)

genv.__aplMaxEvolveActions = {
	runUpgradePass = function(allowTeam, forceAll) return runUpgradePass(allowTeam ~= false, forceAll == true) end,
	runClaims = function(force) return runClaims(force ~= false) end,
	runSummons = runSummons,
	applyAllDupes = applyAllDupes,
	updateBestTeam = function() return updateBestTeam(true) end,
	managePets = managePets,
	manageGear = manageGear,
	manageBlacksmithCraft = manageBlacksmithCraft,
	manageCrests = manageCrests,
	manageRamen = manageRamen,
	manageTavern = function(force) return manageTavern(force ~= false) end,
	manageGuildAndShop = function(force) return manageGuildAndShop(force ~= false) end,
	managePixelmas = function(force) return managePixelmas(force ~= false) end,
	applyAntiLag = applyAntiLag,
	applyFpsCap = applyFpsCap,
	manageBondFocus = manageBondFocus,
	feedScrollsAndEvolve = feedScrollsAndEvolve,
	startNextBattle = function() return startNextStoryBattle(0.05) end,
	clearFailedCaches = function()
		STATS.failedPower = {}
		STATS.failedRaidPower = {}
		STATS.failedWavePower = {}
		STATS.failedRushPower = 0
		STATS.lastRushAttemptAt = 0
		arenaSkipUntil = 0
		log("Cleared all failed-stage/raid/arena backoff caches!")
	end,
	getSnapshot = function()
		local pd = getData()
		local night, hard, evoCount = 0, 0, 0
		for _, v in ipairs(pd.storyNight or {}) do if v and v > 0 then night += 1 end end
		for _, v in ipairs(pd.storyHard or {}) do if v and v > 0 then hard += 1 end end
		for k in pairs(pd.owned or {}) do if pd.evo and pd.evo[k] then evoCount += 1 end end
		local teamNames = {}
		for _, k in ipairs(pd.team or {}) do table.insert(teamNames, k) end
		local mythics = {}
		for k in pairs(pd.owned or {}) do
			local c = Defs.Chars[k]
			if c and (c.rarity >= 4 or c.born) then
				table.insert(mythics, k .. " (Lv" .. tostring(Defs.LevelOf(pd, k)) .. ((pd.evo and pd.evo[k]) and "*" or "") .. ")")
			end
		end
		table.sort(mythics)
		local srvNow = math.floor(ServerClock.Now())
		local tavParts = {}
		for slot, r in pairs((pd.tav and pd.tav.run) or {}) do
			local leftMin = math.floor(math.max(0, (tonumber(r.at) or 0) + (tonumber(r.h) or 0) * 3600 - srvNow) / 60)
			table.insert(tavParts, slot .. "(" .. tostring(r.h) .. "h): " .. tostring(leftMin) .. "m")
		end
		table.sort(tavParts)
		local hasGuild = type(pd.guild) == "string" and pd.guild ~= ""
		local queue = evolveQueue(pd)
		local evoGems = 0
		for _, t in ipairs(queue) do evoGems += t.gems end
		return {
			power = Meta.TeamPower and Meta.TeamPower(pd) or 0,
			level = tonumber(pd.level) or 1,
			gems = tonumber(pd.gems) or 0,
			ore = tonumber(pd.ore) or 0,
			rolls = tonumber(pd.rolls) or 0,
			pity = (type(pd.pity) == "table" and tonumber(pd.pity.mythic)) or 0,
			raidWins = tonumber(pd.raidWins) or 0,
			abyssWins = tonumber(pd.abyssWins) or 0,
			evoCount = evoCount,
			evoLeft = #queue,
			evoGems = evoGems,
			hard = hard,
			night = night,
			bestWave = tonumber(pd.best) or 0,
			crestTokens = tonumber(pd.crestTokens) or 0,
			crestPity = tonumber(pd.crestPity) or 0,
			team = table.concat(teamNames, ", "),
			mythics = table.concat(mythics, ", "),
			tavern = (#tavParts > 0) and table.concat(tavParts, " | ") or (hasGuild and "Idle" or "NO GUILD"),
			wbMin = WorldBoss.NextIn and math.floor(math.max(0, WorldBoss.NextIn(srvNow)) / 60) or -1,
			wbUp = WorldBoss.Up and WorldBoss.Up(srvNow) or false,
			arenaTickets = (ArenaSeason and type(ArenaSeason.Tickets) == "function") and (tonumber((ArenaSeason.Tickets(pd.ar, srvNow))) or 0) or 0,
			arenaCoins = (TokenShop and type(TokenShop.Coins) == "function") and (tonumber(TokenShop.Coins(pd, "arena")) or 0) or 0,
			pixelmasShards = (type(pd.pixelmas) == "table" and tonumber(pd.pixelmas.shards)) or 0,
			winterEggs = tonumber(pd.winterEggs) or 0,
			mode = tostring(STATS.mode or "idle"),
			lastAction = tostring(STATS.lastAction or "init"),
			enabled = CONFIG.Enabled,
		}
	end,
}

return {
	stats = STATS,
	config = CONFIG,
	actions = genv.__aplMaxEvolveActions,
}

end, debug.traceback)
if not __engOk then
	warn('[APL-AIO] Engine startup error: ' .. tostring(__engErr))
	return { ok = false, stage = 'engine', error = tostring(__engErr) }
end
if type(setthreadidentity) == 'function' then pcall(setthreadidentity, 8) end

-- Brief beat so PlayerData snapshot & hooks are ready before the UI builds
task.wait(0.25)

-- --------
-- 3/3: RAYFIELD GEN2+ COCKPIT UI (v2.0)
-- --------
local __uiOk, __uiRes = xpcall(function()
	local STATE = __aioSTATE
-- Anime Pixel Legends — Rayfield Gen2+ Control Cockpit (v2.0)
-- Uses custom offline fork: APLMaxEvolve/rayfield-plus.luau (83ms load, zero HttpGet lag)
-- Features: 880x560 layout, bottom-right live drag-resize grip (double-click resets),
-- tab:SetBadge() live sidebar counters, active left accent bar, window:SetSubtitle/SetOpacity,
-- custom 'midnight' theme, session rate tracker, and full live Roster/Gear/Pet inspector.
local genv = getgenv and getgenv() or _G
local function ensureIdentity()
	if setthreadidentity then pcall(setthreadidentity, 8) end
end
ensureIdentity()
-- Tear down any previous menu instance cleanly
if type(genv.__aplMaxEvolveUIDestroy) == "function" then
	pcall(genv.__aplMaxEvolveUIDestroy)
	genv.__aplMaxEvolveUIDestroy = nil
end
local CONFIG = genv.__aplMaxEvolveConfig
local ACTIONS = genv.__aplMaxEvolveActions
if type(CONFIG) ~= "table" or type(ACTIONS) ~= "table" then
	warn("[APL-UI] Engine hooks not found! Run apl-max-evolve.luau (v13.0+) first, then reload this menu.")
	return { ok = false, reason = "missing_engine" }
end
-- Use embedded custom Rayfield Gen2+ fork (zero external files or HttpGet required)
local Rayfield = __EMBEDDED_RAYFIELD
local usingCustom = true
-- Optional read-only game module handles for the Roster & Inspect tab
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Client = ReplicatedStorage:FindFirstChild("Client")
local function tryReq(parent, name)
	if not parent then return nil end
	local child = parent:FindFirstChild(name)
	if not child then return nil end
	local ok, mod = pcall(require, child)
	ensureIdentity()
	return ok and mod or nil
end
local PlayerData = tryReq(Client, "PlayerData")
local Defs = tryReq(Shared, "Defs")
local Equip = tryReq(Shared, "Equip")
local Pets = tryReq(Shared, "Pets")
local Crests = tryReq(Shared, "Crests")
local Meta = tryReq(Shared, "Meta")
local Net = tryReq(Shared, "Net")
local function fmtNum(n)
	n = math.floor(tonumber(n) or 0)
	local neg = n < 0
	local s = tostring(math.abs(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return neg and ("-" .. out) or out
end
local function fmtShort(n)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if abs >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(math.floor(n))
end
local function fmtDuration(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then return string.format("%dh %02dm", h, m) end
	return string.format("%dm %02ds", m, s)
end
local function safeSnap()
	local ok, snap = pcall(ACTIONS.getSnapshot)
	ensureIdentity()
	if ok and type(snap) == "table" then return snap end
	return nil
end
local function buildRosterReport()
	if not PlayerData or not Defs then
		return {
			team = "PlayerData unavailable",
			bench = "-",
			pets = "-",
			inv = "-",
		}
	end
	local ok, res = pcall(function()
		local pd = PlayerData.Get()
		if type(pd) ~= "table" then return nil end
		local inTeam = {}
		local teamLines = {}
		for i, k in ipairs(pd.team or {}) do
			inTeam[k] = true
			local c = Defs.Chars and Defs.Chars[k]
			local name = (c and c.name) or k
			local lv = Defs.LevelOf and Defs.LevelOf(pd, k) or 1
			local evo = (pd.evo and pd.evo[k]) and "*" or ""
			local pwr = (Meta and Meta.FighterStats and Meta.Power) and math.floor(Meta.Power(Meta.FighterStats(pd, k))) or 0
			local bRaw = pd.bond and pd.bond[k]
			local bondPts = type(bRaw) == "table" and (tonumber(bRaw.pts) or 0) or (tonumber(bRaw) or 0)
			local cid = pd.crests and pd.crests[k]
			local crDef = (cid and Crests and Crests.Defs) and Crests.Defs[cid] or nil
			local crName = (crDef and crDef.name) or (cid and tostring(cid) or "None")
			local gParts = {}
			local eqMap = pd.equip and pd.equip[k]
			if type(eqMap) == "table" then
				for _, gid in pairs(eqMap) do
					local g = pd.gear and pd.gear[gid]
					if type(g) == "table" then
						local gd = (Equip and Equip.Def) and Equip.Def(g.t) or nil
						local gName = (gd and gd.name) or tostring(g.t)
						local gr = (Equip and Equip.Grade) and Equip.Grade(g) or nil
						local grId = (type(gr) == "table" and gr.id) or "?"
						table.insert(gParts, gName .. " +" .. tostring(g.l or 0) .. " " .. tostring(grId))
					end
				end
			end
			table.insert(teamLines, string.format(
				"%d. %s (Lv%d%s)  •  Pwr %s  •  Bond %s\n   Crest: %s  |  Gear: %s",
				i, name, lv, evo, fmtNum(pwr), fmtNum(bondPts), crName,
				(#gParts > 0) and table.concat(gParts, "  /  ") or "None"
			))
		end
		local benchLines = {}
		for k in pairs(pd.owned or {}) do
			if not inTeam[k] then
				local c = Defs.Chars and Defs.Chars[k]
				if c and ((c.rarity or 0) >= 4 or c.born) then
					local lv = Defs.LevelOf and Defs.LevelOf(pd, k) or 1
					local evo = (pd.evo and pd.evo[k]) and "*" or ""
					local pwr = (Meta and Meta.FighterStats and Meta.Power) and math.floor(Meta.Power(Meta.FighterStats(pd, k))) or 0
					table.insert(benchLines, string.format("• %s (Lv%d%s)  •  Pwr %s", c.name or k, lv, evo, fmtNum(pwr)))
				end
			end
		end
		table.sort(benchLines)
		local petLines = {}
		for pid, p in pairs(pd.petBag or {}) do
			if type(p) == "table" then
				local pdef = (Pets and Pets.Def) and Pets.Def(p.k) or nil
				local rar = (pdef and pdef.rarity) or 0
				local eq = (pd.petId == pid)
				if rar >= 4 or eq then
					local gr = (Pets and Pets.Grade) and select(2, pcall(Pets.Grade, p)) or nil
					local grStr = (type(gr) == "table" and gr.id) or (type(gr) == "string" and gr) or ""
					local sh = (p.sh == true) and " [SHINY]" or ""
					local eqTag = eq and " [EQUIPPED]" or ""
					local st = tonumber(p.st) or 0
					local stStr = st > 0 and (" +" .. tostring(st)) or ""
					table.insert(petLines, string.format("• %s%s%s%s%s", (pdef and pdef.name) or tostring(p.k), stStr, grStr ~= "" and (" " .. grStr) or "", sh, eqTag))
				end
			end
		end
		table.sort(petLines)
		local sc = pd.scrolls or {}
		local invLines = {
			string.format("XP Scrolls:  S=%d  |  M=%d  |  L=%d", tonumber(sc.s) or 0, tonumber(sc.m) or 0, tonumber(sc.l) or 0),
			string.format("Eggs:  Pet Eggs=%d  |  Beast Eggs=%d  |  Winter Eggs=%d  |  Elem Keys=%d  |  Caps=%d/%d", tonumber(pd.petEggs) or 0, tonumber(pd.beastEggs) or 0, tonumber(pd.winterEggs) or 0, tonumber(pd.elemKeys) or 0, tonumber(pd.capSpins) or 0, tonumber(pd.christmasCapsules) or 0),
			string.format("Bags:  Guild Loot=%d  |  World Boss=%d  |  Revives=%d", tonumber(pd.lootBags) or 0, tonumber(pd.wbBags) or 0, tonumber(pd.reviveTokens) or 0),
			string.format("Tokens:  Mythic=%d  |  Crest=%d (Pity %d)  |  Frost Shards=%d", tonumber(pd.mythicTokens) or 0, tonumber(pd.crestTokens) or 0, tonumber(pd.crestPity) or 0, (type(pd.pixelmas) == "table" and tonumber(pd.pixelmas.shards)) or 0),
		}
		return {
			team = (#teamLines > 0) and table.concat(teamLines, "\n") or "Empty team",
			bench = (#benchLines > 0) and table.concat(benchLines, "\n") or "No high-rarity bench fighters",
			pets = (#petLines > 0) and table.concat(petLines, "\n") or "No R4+ pets yet",
			inv = table.concat(invLines, "\n"),
		}
	end)
	ensureIdentity()
	if ok and type(res) == "table" then return res end
	return { team = "Read error", bench = "-", pets = "-", inv = "-" }
end
local uiAlive = true
local MY_UI_GEN = (genv.__aplMaxEvolveUIGen or 0) + 1
genv.__aplMaxEvolveUIGen = MY_UI_GEN
local function __buildCockpit()
local initSnap = safeSnap() or {}
local session = {
	startedAt = os.clock(),
	startPower = tonumber(initSnap.power) or 0,
	startGems = tonumber(initSnap.gems) or 0,
	startRaids = tonumber(initSnap.raidWins) or 0,
	startRolls = tonumber(initSnap.rolls) or 0,
	startEvos = tonumber(initSnap.evoCount) or 0,
}
local window = Rayfield:CreateWindow({
	name = "Slopix Hub",
	subtitle = "Anime Pixel Legends",
	sidebarLayout = true,
	windowSize = Vector2.new(880, 560),
	theme = "midnight",
	opacity = 0.04,
	showName = "Slopix Hub",
	tagAlignment = "right",
	profile = "Pwr " .. fmtNum(initSnap.power) .. " • Lv " .. tostring(initSnap.level or 1),
	configuration = {
		autoSave = false,
		autoLoad = false,
		fileName = "APLMaxEvolveUI",
	},
})
ensureIdentity()
if setthreadidentity then pcall(setthreadidentity, 8) end
local function destroyMenu()
	if not uiAlive then return end
	uiAlive = false
	pcall(function()
		if not window.unloaded then window:Unload() end
	end)
end
genv.__aplMaxEvolveUIDestroy = destroyMenu
if STATE and type(STATE.onCleanup) == "function" then
	STATE.onCleanup(function()
		if genv.__aplMaxEvolveUIGen == MY_UI_GEN then destroyMenu() end
	end)
end
local function runAction(label, fn)
	if type(fn) ~= "function" then
		window:Notify({ title = "Unavailable", content = label .. " is not exported.", duration = 4 })
		return
	end
	task.spawn(function()
		ensureIdentity()
		local ok, err = pcall(fn)
		ensureIdentity()
		if ok then
			window:Toast({ title = label, subtitle = "Done" })
		else
			window:Notify({ title = label .. " failed", content = tostring(err), duration = 5 })
		end
	end)
end
local function bindToggle(parent, name, key, description)
	return parent:CreateToggle({
		name = name,
		description = description,
		value = CONFIG[key] == true,
		forgetState = true,
		callback = function(val)
			CONFIG[key] = (val == true)
		end,
	})
end
local function bindSlider(parent, name, key, minVal, maxVal, increment, suffix, description, scale)
	scale = scale or 1
	local cur = math.clamp((tonumber(CONFIG[key]) or 0) * scale, minVal, maxVal)
	return parent:CreateSlider({
		name = name,
		description = description,
		range = { minVal, maxVal },
		increment = increment,
		value = cur,
		suffix = suffix or "",
		forgetState = true,
		callback = function(val)
			CONFIG[key] = val / scale
		end,
	})
end
local liveTag = window:CreateTag({
	text = CONFIG.Enabled and "ACTIVE" or "PAUSED",
	color = CONFIG.Enabled and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36),
})
local function syncStatusTag(enabled)
	pcall(function()
		liveTag:Set({
			text = enabled and "ACTIVE" or "PAUSED",
			color = enabled and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36),
		})
	end)
end
local function setTabBadge(tab, text, color)
	if tab and type(tab.SetBadge) == "function" then
		pcall(tab.SetBadge, tab, text, color)
	end
end
-- ========
-- SIDEBAR: OVERVIEW -> DASHBOARD
-- ========
window:CreateSection({ name = "Overview" })
local dashTab = window:CreateTab({
	name = "Dashboard",
	badge = CONFIG.Enabled and "ON" or "OFF",
	badgeColor = CONFIG.Enabled and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36),
})
ensureIdentity()
local enabledToggle = dashTab:CreateToggle({
	name = "Engine Enabled",
	description = "Live pause/resume. Drag bottom-right grip to resize (double-click resets).",
	value = CONFIG.Enabled == true,
	forgetState = true,
	callback = function(val)
		CONFIG.Enabled = (val == true)
		syncStatusTag(CONFIG.Enabled)
		setTabBadge(dashTab, CONFIG.Enabled and "ON" or "OFF", CONFIG.Enabled and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36))
		window:Toast({
			title = CONFIG.Enabled and "Engine Resumed" or "Engine Paused",
			subtitle = CONFIG.Enabled and "Turbo loops active" or "Idle until re-enabled",
		})
	end,
})
-- ALL 4 KPI rolling stat cards on ONE single row at 880px wide!
local statRow = dashTab:CreateGroup({ direction = "row" })
local statPower = statRow:CreateStat({
	name = "Power",
	value = tonumber(initSnap.power) or 0,
	compact = true,
	changeMode = "absolute",
	changeBaseline = "previous",
})
local statGems = statRow:CreateStat({
	name = "Gems",
	value = tonumber(initSnap.gems) or 0,
	compact = true,
	changeMode = "absolute",
	changeBaseline = "previous",
})
local statOre = statRow:CreateStat({
	name = "Ore",
	value = tonumber(initSnap.ore) or 0,
	compact = true,
	changeMode = "absolute",
	changeBaseline = "previous",
})
local statRaids = statRow:CreateStat({
	name = "Raids",
	value = tonumber(initSnap.raidWins) or 0,
	compact = true,
	changeMode = "absolute",
	changeBaseline = "previous",
})
-- Progress bars side-by-side in a 2-column grid
local progGrid = dashTab:CreateGroup({ direction = "row" })
local pityCol = progGrid:CreateGroup({ direction = "column" })
local pityProg = pityCol:CreateProgress({
	name = "Mythic Pity",
	range = { 0, 5000 },
	value = tonumber(initSnap.pity) or 0,
	text = fmtNum(initSnap.pity) .. " / 5,000",
})
local nightCol = progGrid:CreateGroup({ direction = "column" })
local nightProg = nightCol:CreateProgress({
	name = "Nightmare Story",
	range = { 0, 45 },
	value = tonumber(initSnap.night) or 0,
	text = tostring(tonumber(initSnap.night) or 0) .. " / 45",
})
-- Compact live cockpit overview + session rate tracker
local statusText = dashTab:CreateText({
	name = "Live Cockpit & Session Rates",
	text = "Gathering live telemetry...",
})
-- Live scrolling activity feed
local activityConsole = dashTab:CreateConsole({
	name = "Recent Engine Activity",
	height = 88,
	follow = true,
	maxLines = 100,
	text = "[Slopix Hub] Connected to Anime Pixel Legends engine.",
})
-- 4 Quick Actions on ONE row
local quickRow = dashTab:CreateGroup({ direction = "row" })
quickRow:CreateButton({
	name = "Upgrade Pass",
	callback = function()
		runAction("Upgrade Pass", function() ACTIONS.runUpgradePass(true, true) end)
	end,
})
quickRow:CreateButton({
	name = "Claim All",
	callback = function()
		runAction("Claim All", function() ACTIONS.runClaims(true) end)
	end,
})
quickRow:CreateButton({
	name = "Kick Battle",
	callback = function()
		runAction("Kick Battle", ACTIONS.startNextBattle)
	end,
})
quickRow:CreateButton({
	name = "Clear Backoff",
	callback = function()
		runAction("Clear Backoff", ACTIONS.clearFailedCaches)
	end,
})
-- ========
-- SIDEBAR: INSPECT -> ROSTER & GEAR
-- ========
local rosterTab = window:CreateTab({
	name = "Roster & Gear",
	badge = "LIVE",
	badgeColor = Color3.fromRGB(129, 140, 248),
})
ensureIdentity()
local rosterTeamText = rosterTab:CreateText({ name = "Active Progression Team", text = "Loading..." })
local rosterBenchText = rosterTab:CreateText({ name = "Bench High-Rarity Fighters", text = "Loading..." })
local rosterPetsText = rosterTab:CreateText({ name = "Mythic Beast Pets (R4+) & Equipped", text = "Loading..." })
local rosterInvText = rosterTab:CreateText({ name = "Scrolls, Eggs, Bags & Tokens", text = "Loading..." })
local rosterBtnRow = rosterTab:CreateGroup({ direction = "row" })
rosterBtnRow:CreateButton({
	name = "Refresh Inspect",
	callback = function()
		runAction("Inspect Refreshed", function()
			local rep = buildRosterReport()
			rosterTeamText:Set(rep.team)
			rosterBenchText:Set(rep.bench)
			rosterPetsText:Set(rep.pets)
			rosterInvText:Set(rep.inv)
		end)
	end,
})
rosterBtnRow:CreateButton({
	name = "Try Guild Boss",
	callback = function()
		runAction("Guild Boss Start", function()
			if Net and Net.Func then
				Net.Func("Guild"):InvokeServer("bossstart")
			else
				error("Net.Func('Guild') unavailable")
			end
		end)
	end,
})
rosterBtnRow:CreateButton({
	name = "Copy Snapshot",
	callback = function()
		if type(setclipboard) ~= "function" then
			window:Notify({ title = "Clipboard", content = "setclipboard not available.", duration = 3 })
			return
		end
		local snap = safeSnap() or {}
		local rep = buildRosterReport()
		local txt = string.format(
			"APL Stats | Pwr %s | Lv %s | Gems %s | Ore %s | Raids %s | NM %s/45 | Wave %s | Pity %s/5000 | Evos %s\nTeam:\n%s\nInv:\n%s",
			fmtNum(snap.power), tostring(snap.level), fmtNum(snap.gems), fmtNum(snap.ore),
			fmtNum(snap.raidWins), tostring(snap.night), tostring(snap.bestWave), fmtNum(snap.pity),
			tostring(snap.evoCount), rep.team, rep.inv
		)
		setclipboard(txt)
		window:Toast({ title = "Copied!", subtitle = "Stats snapshot on clipboard" })
	end,
})
-- ========
-- SIDEBAR: AUTOMATION -> COMBAT, SUMMON & TEAM, GEAR & EXTRAS
-- ========
window:CreateSection({ name = "Automation" })
local combatTab = window:CreateTab({
	name = "Combat",
	badge = "AUTO",
	badgeColor = Color3.fromRGB(56, 189, 248),
})
ensureIdentity()
combatTab:CreateSection({ name = "Core Loop", collapsible = true })
bindToggle(combatTab, "Auto Battle", "AutoBattle", "Zero-delay Story Push + Solo Raid turbo chaining.")
bindToggle(combatTab, "Auto Solo Raid", "AutoSoloRaid", "When Story is blocked, farm whichever raid pays the most gems/sec.")
bindToggle(combatTab, "Prefer X-5 Boss Stages", "FarmPreferBossStages", "Replay boss stages for 20x KillXp, gems, scrolls & gear.")
bindToggle(combatTab, "Auto Battle Settings", "AutoSettings", "Max speed, auto specials, hide cut-ins/shake/flash.")
bindToggle(combatTab, "Lv 25 Sprint Mode", "AutoLevel25Sprint", "Prioritize Story XP/sec while Account Lv < 25.")
combatTab:CreateSection({ name = "Modes & Events", collapsible = true })
bindToggle(combatTab, "Auto Wave Milestones", "AutoWaveMilestones", "Push Infinite Waves for unclaimed milestone rewards.")
bindToggle(combatTab, "Auto Boss Rush", "AutoBossRush", "Run Tailed Beast Boss Rush when off cooldown & ready.")
bindToggle(combatTab, "Auto World Boss", "AutoWorldBoss", "Auto-join global World Boss every 6h for Loot Bags.")
bindToggle(combatTab, "Auto Guild Boss", "AutoGuildBoss", "Use all 3 daily Guild Boss hits for loot, gboss10 & gkill5.")
bindToggle(combatTab, "Auto Arena Season", "AutoArenaSeason", "Spend Arena tickets vs weakest opponent (+40 tokens/win).")
bindToggle(combatTab, "Farm Krampus (Pixelmas)", "FarmKrampus", "Override Solo Raid with Krampus (direct Ore + Frost Shards).")
bindToggle(combatTab, "Auto Secret Boss", "AutoSecretBoss", "Automatically accept Secret Boss spawns.")
local krampusOpts = {
	"1 - Normal (Fast Shards/Ore)",
	"2 - Nightmare (Ore + R4)",
	"3 - Abyss",
}
combatTab:CreateDropdown({
	name = "Krampus Difficulty",
	description = "Difficulty used when Farm Krampus is enabled.",
	options = krampusOpts,
	value = krampusOpts[math.clamp(tonumber(CONFIG.KrampusDiff) or 1, 1, 3)],
	forgetState = true,
	callback = function(selected)
		local d = tonumber(tostring(selected):match("^(%d)"))
		if d then CONFIG.KrampusDiff = math.clamp(d, 1, 3) end
	end,
})
combatTab:CreateSection({ name = "Combat Tuning", collapsible = true })
bindSlider(combatTab, "Boss Rush Min Power", "BossRushMinPower", 25000, 300000, 5000, "", "Minimum TeamPower before attempting Boss Rush.")
bindSlider(combatTab, "Solo Raid Initial Wins", "SoloRaidInitialWins", 0, 50, 1, " wins", "Initial Solo Raid wins before Story priority.")
bindSlider(combatTab, "Retry Power Gain", "PushRetryPowerGain", 2, 25, 1, "%", "Power growth needed to retry a blocked Story stage.", 100)
combatTab:CreateDivider({ spacing = 6 })
combatTab:CreateButton({
	name = "Kick Next Battle Now",
	callback = function() runAction("Start Next Battle", ACTIONS.startNextBattle) end,
})
local teamTab = window:CreateTab({
	name = "Summon & Team",
	badge = fmtShort(initSnap.pity),
	badgeColor = Color3.fromRGB(192, 132, 252),
})
ensureIdentity()
teamTab:CreateSection({ name = "Summoning", collapsible = true })
bindToggle(teamTab, "Auto Summon (x50)", "AutoSummon", "Fast x50 batches on the best per-gem value banner.")
bindToggle(teamTab, "Auto Free Summon", "AutoFreeSummon", "Claim daily Free x10 summon whenever ready.")
bindToggle(teamTab, "Wait For New Mythic", "WaitForNewMythic", "Only summon while the featured Mythic is one you don't own. It rotates every 20 min.")
bindToggle(teamTab, "Auto Craft Mythic", "AutoCraftMythic", "Craft best unowned Mythic or +1 main at 10 tokens.")
teamTab:CreateDropdown({
	name = "Summon Tier",
	description = "Standard 'normal' gives best Mythic pity & Secret odds per gem.",
	options = { "normal", "gold", "diamond" },
	value = tostring(CONFIG.SummonTier or "normal"),
	forgetState = true,
	callback = function(selected)
		if type(selected) == "string" and selected ~= "" then CONFIG.SummonTier = selected end
	end,
})
bindSlider(teamTab, "Summon Gem Reserve", "SummonGemReserve", 0, 50000, 500, " gems", "Never summon below this. Gems for pending evolutions are held automatically.")
teamTab:CreateSection({ name = "Roster & Evolution", collapsible = true })
bindToggle(teamTab, "Auto Apply Dupes", "AutoApplyDupes", "Convert dupes into +1..+5 Grade upgrades.")
bindToggle(teamTab, "Auto Build Team", "AutoBuildTeam", "Slot strongest 4-fighter progression team automatically.")
bindToggle(teamTab, "Team-Up Synergy", "AutoTeamSynergy", "Factor Passives.TeamUps bonuses into team scoring.")
bindToggle(teamTab, "Keep One Healer", "KeepOneHealer", "Keep 1 healer in team & cap primary tanks at 1.")
bindToggle(teamTab, "Auto Feed Scrolls", "AutoScrolls", "Prioritize Secrets/Divines, then team to Lv 60 -> Lv 80.")
bindToggle(teamTab, "Auto Awaken", "AutoAwaken", "Evolve at Lv 60. Mythics use a 650 Ore medal, or Awaken Stones once they open.")
bindToggle(teamTab, "Awaken Bench Too", "AwakenBenchToo", "Evolve every owned fighter, cheapest first. Evolutions get gems before summons.")
bindToggle(teamTab, "Auto Skill Tree", "AutoSkillTree", "Auto-spend Skill Tree points once fighters hit Lv 80.")
teamTab:CreateDivider({ spacing = 6 })
local teamBtnRow = teamTab:CreateGroup({ direction = "row" })
teamBtnRow:CreateButton({ name = "Summon Batch", callback = function() runAction("Summon Batch", ACTIONS.runSummons) end })
teamBtnRow:CreateButton({ name = "Scrolls & Evolve", callback = function() runAction("Feed Scrolls & Evolve", ACTIONS.feedScrollsAndEvolve) end })
teamBtnRow:CreateButton({
	name = "Rebuild Team",
	callback = function()
		runAction("Rebuild Team", function()
			ACTIONS.applyAllDupes()
			ACTIONS.updateBestTeam()
		end)
	end,
})
local gearTab = window:CreateTab({
	name = "Gear & Extras",
	badge = "OK",
	badgeColor = Color3.fromRGB(251, 191, 36),
})
ensureIdentity()
gearTab:CreateSection({ name = "Gear & Blacksmith", collapsible = true })
bindToggle(gearTab, "Auto Gear Optimizer", "AutoGear", "Equip best 2 pieces per fighter & upgrade with gems.")
bindToggle(gearTab, "Auto Limit Break", "AutoLimitBreak", "FREE +5 -> +10 gear Limit Break using dupe copies.")
bindToggle(gearTab, "Auto Reforge Gear", "AutoReforgeGear", "Zero-risk Ore reforging (A across team -> S push).")
bindToggle(gearTab, "Auto Salvage Gear", "AutoSalvageGear", "Salvage weak unlocked bag gear (protects LB dupes).")
bindToggle(gearTab, "Auto Craft Gear", "AutoCraftGear", "Craft highest-reached map Legendary gear at 150 frags.")
gearTab:CreateDropdown({
	name = "Reforge Target Tier",
	description = "Target tier ceiling for Blacksmith Ore reforging.",
	options = { "B", "A", "S" },
	value = tostring(CONFIG.ReforgeTargetTier or "S"),
	forgetState = true,
	callback = function(selected)
		if type(selected) == "string" and selected ~= "" then CONFIG.ReforgeTargetTier = selected end
	end,
})
bindSlider(gearTab, "Gear Gem Reserve", "GearUpgradeGemReserve", 0, 30000, 500, " gems", "Reserve gems for Awakenings before gear upgrades.")
bindSlider(gearTab, "Reforge Ore Reserve", "ReforgeOreReserve", 0, 5000, 100, " ore", "Base Ore reserve (dynamic 650-Ore check still applies).")
gearTab:CreateSection({ name = "Multipliers & Daily", collapsible = true })
bindToggle(gearTab, "Auto Pets", "AutoPets", "Hatch eggs, fuse dupes & sell surplus R1-R3 MAX+5.")
bindToggle(gearTab, "Auto Pet Charms", "AutoCharms", "Open Charm Capsules & equip highest +% HP/ATK Charm.")
bindToggle(gearTab, "Auto Crests", "AutoCrests", "Upgrade-only crest rolling up to Target Rarity.")
bindSlider(gearTab, "Crest Target Rarity", "CrestTargetRarity", 2, 5, 1, "", "2=Epic, 3=Legendary, 4=Mythic, 5=Secret.")
bindToggle(gearTab, "Auto Ramen Buffs", "AutoRamen", "Keep best ATK/Speed/Gem meal buff active.")
bindToggle(gearTab, "Auto Tavern", "AutoTavern", "Collect bounties, free reroll & dispatch shortest first.")
bindToggle(gearTab, "Auto Guild", "AutoGuild", "Daily check-in, quests, milestones & chest.")
bindToggle(gearTab, "Auto Token Shop", "AutoTokenShop", "Spend tokens on XP Scrolls -> Crests -> Eggs -> Ore.")
bindToggle(gearTab, "Auto Bond Focus", "AutoBondFocus", "Rotate Bond focus for fastest gem/crest milestones.")
bindToggle(gearTab, "Auto Open Bags", "AutoOpenBags", "Open Guild & World Boss Loot Bags automatically.")
bindToggle(gearTab, "Auto Pixelmas (Claims + Spins)", "AutoPixelmas", "Claim daily Frost Shard quests (incl. 1 Krampus) & spin Crystals.")
bindToggle(gearTab, "Auto Claims", "AutoClaim", "Daily, missions, bonus, milestones, offline & group.")
bindToggle(gearTab, "Auto Promo Codes", "AutoCodes", "Auto-redeem configured promo codes when eligible.")
gearTab:CreateDivider({ spacing = 6 })
local gearBtnRow1 = gearTab:CreateGroup({ direction = "row" })
gearBtnRow1:CreateButton({ name = "Optimize Gear", callback = function() runAction("Optimize Gear", ACTIONS.manageGear) end })
gearBtnRow1:CreateButton({ name = "Craft Gear", callback = function() runAction("Craft Gear", ACTIONS.manageBlacksmithCraft) end })
gearBtnRow1:CreateButton({ name = "Manage Pets", callback = function() runAction("Manage Pets", ACTIONS.managePets) end })
local gearBtnRow2 = gearTab:CreateGroup({ direction = "row" })
gearBtnRow2:CreateButton({ name = "Roll Crests", callback = function() runAction("Manage Crests", ACTIONS.manageCrests) end })
gearBtnRow2:CreateButton({ name = "Check Tavern", callback = function() runAction("Check Tavern", function() ACTIONS.manageTavern(true) end) end })
gearBtnRow2:CreateButton({ name = "Guild & Shop", callback = function() runAction("Guild & Shop", function() ACTIONS.manageGuildAndShop(true) end) end })
gearBtnRow2:CreateButton({ name = "Run Pixelmas", callback = function() runAction("Pixelmas Pass", function() if ACTIONS.managePixelmas then ACTIONS.managePixelmas(true) end end) end })
-- ========
-- SIDEBAR: INTERFACE -> SETTINGS
-- ========
window:CreateSection({ name = "Interface" })
local settingsTab = window:CreateTab({ name = "Settings" })
ensureIdentity()
settingsTab:CreateSection({ name = "Engine System" })
bindToggle(settingsTab, "Anti-AFK", "AntiAfk", "Prevent idle disconnect during long farming sessions.")
bindToggle(settingsTab, "Hide Result Popups", "HideResultPopups", "Auto-dismiss StoryResult modals to keep the screen clean.")
bindToggle(settingsTab, "Verbose Console Logs", "VerboseLog", "Print [APL-MAX] action lines to the developer console.")
settingsTab:CreateSection({ name = "Anti-Lag & FPS Boost" })
settingsTab:CreateDropdown({
	name = "Anti-Lag Mode",
	description = "balanced = hides FX/nums/postFX (keeps fighters). ultra = hides stage & 3D render for AFK.",
	options = { "off", "balanced", "ultra" },
	value = tostring(CONFIG.AntiLagMode or "balanced"),
	forgetState = true,
	callback = function(selected)
		if type(selected) == "string" and selected ~= "" then
			CONFIG.AntiLagMode = selected
			if type(ACTIONS.applyAntiLag) == "function" then
				pcall(ACTIONS.applyAntiLag, selected)
			end
			window:Toast({ title = "Anti-Lag", subtitle = "Mode: " .. string.upper(selected) })
		end
	end,
})
settingsTab:CreateToggle({
	name = "Disable 3D Viewport (AFK)",
	description = "Turns off hidden 3D background render (2D game & Slopix Hub stay 100% live).",
	value = CONFIG.Disable3DRender == true,
	forgetState = true,
	callback = function(val)
		CONFIG.Disable3DRender = (val == true)
		if type(ACTIONS.applyAntiLag) == "function" then
			pcall(ACTIONS.applyAntiLag, CONFIG.AntiLagMode)
		end
	end,
})
local fpsCapLabels = { "Uncapped", "240 FPS", "120 FPS", "60 FPS", "30 FPS", "15 FPS" }
local curCap = tonumber(CONFIG.FpsCap) or 0
local curCapLabel = (curCap > 0) and (tostring(curCap) .. " FPS") or "Uncapped"
settingsTab:CreateDropdown({
	name = "FPS Cap",
	description = "Limit frame rate for cooler CPU/GPU during long AFK runs.",
	options = fpsCapLabels,
	value = curCapLabel,
	forgetState = true,
	callback = function(selected)
		local n = tonumber(tostring(selected):match("^(%d+)")) or 0
		CONFIG.FpsCap = n
		if type(ACTIONS.applyFpsCap) == "function" then
			pcall(ACTIONS.applyFpsCap, n)
		end
		window:Toast({ title = "FPS Cap", subtitle = (n > 0) and (tostring(n) .. " FPS") or "Uncapped" })
	end,
})
settingsTab:CreateSection({ name = "Appearance & Layout" })
settingsTab:CreateDropdown({
	name = "Menu Theme",
	description = "Live-tweens every surface across the interface.",
	options = { "midnight", "cobalt", "default", "ember", "amethyst", "frost", "rose" },
	value = "midnight",
	forgetState = true,
	callback = function(selected)
		if type(selected) == "string" and selected ~= "" then
			pcall(function() window:ChangeTheme(selected) end)
		end
	end,
})
if type(window.SetOpacity) == "function" then
	settingsTab:CreateSlider({
		name = "Glass Translucency",
		description = "See battles clearly behind the cockpit (0% = solid).",
		range = { 0, 40 },
		increment = 2,
		value = 4,
		suffix = "%",
		forgetState = true,
		callback = function(val)
			pcall(function() window:SetOpacity((tonumber(val) or 0) / 100) end)
		end,
	})
end
settingsTab:CreateKeybind({
	name = "Toggle Menu Key",
	description = "Show or hide the cockpit window.",
	value = Enum.KeyCode.RightControl,
	forgetState = true,
	callback = function()
		pcall(function() window:ToggleHide() end)
	end,
})
local menuBtnRow = settingsTab:CreateGroup({ direction = "row" })
if type(window.ResetSize) == "function" then
	menuBtnRow:CreateButton({
		name = "Reset Size (880×560)",
		callback = function()
			pcall(function() window:ResetSize() end)
			window:Toast({ title = "Window Reset", subtitle = "880 × 560" })
		end,
	})
end
menuBtnRow:CreateButton({
	name = "Hide Menu",
	callback = function() pcall(function() window:Hide() end) end,
})
menuBtnRow:CreateButton({
	name = "Unload Menu",
	callback = function() destroyMenu() end,
})
settingsTab:CreateText({
	name = "Build Info",
	text = "All-in-One Standalone Build (Engine + Custom Rayfield Gen2+ Cockpit).\n"
		.. "Zero external files or downloads required — safe to share as a single file.\n"
		.. "Includes 880×560 default, corner drag-resize (double-click resets), "
		.. "active accent bars, live tab badges, glass translucency, and midnight theme.\n"
		.. "Unloading this menu leaves the background farm running cleanly.",
})
-- ========
-- LIVE TELEMETRY REFRESH LOOP (every 2s; Roster every 6s)
-- ========
local lastLoggedAction = ""
local tickCount = 0
local loggedErrs = {}
local function tryUI(label, fn)
	ensureIdentity()
	local ok, err = pcall(fn)
	if not ok and not loggedErrs[label] then
		loggedErrs[label] = true
		warn("[APL-UI] " .. label .. " error: " .. tostring(err))
	end
end
local function refreshTelemetry()
	local snap = safeSnap()
	if not snap then return end
	tickCount += 1
	ensureIdentity()
	local elapsed = math.max(1, os.clock() - session.startedAt)
	local hrs = elapsed / 3600
	local dPower = (tonumber(snap.power) or 0) - session.startPower
	local dGems = (tonumber(snap.gems) or 0) - session.startGems
	local dRaids = (tonumber(snap.raidWins) or 0) - session.startRaids
	local dRolls = (tonumber(snap.rolls) or 0) - session.startRolls
	local dEvos = (tonumber(snap.evoCount) or 0) - session.startEvos
	local raidsPerHr = (elapsed >= 30) and math.floor(dRaids / hrs) or 0
	local rollsPerHr = (elapsed >= 60) and (dRolls / hrs) or 0
	local pityLeft = math.max(0, 5000 - (tonumber(snap.pity) or 0))
	local pityEtaStr = (rollsPerHr > 10) and fmtDuration((pityLeft / rollsPerHr) * 3600) or "calc..."
	tryUI("header", function()
		local enabled = snap.enabled == true
		syncStatusTag(enabled)
		setTabBadge(dashTab, enabled and "ON" or "OFF", enabled and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36))
		if enabledToggle and enabledToggle.value ~= enabled then
			enabledToggle:Set(enabled, true)
		end
		local modeShort = tostring(snap.mode or "idle"):gsub("%s*%(Pwr %d+%)", "")
		window:SetProfile("Pwr " .. fmtNum(snap.power) .. " • Lv " .. tostring(snap.level or 1))
		-- Smart sidebar badges
		local mUpper = tostring(snap.mode or ""):upper()
		if snap.wbUp then
			setTabBadge(combatTab, "WB!", Color3.fromRGB(248, 113, 113))
		elseif mUpper:find("RAID") then
			setTabBadge(combatTab, "RAID", Color3.fromRGB(56, 189, 248))
		elseif mUpper:find("ARENA") then
			setTabBadge(combatTab, "ARENA", Color3.fromRGB(251, 191, 36))
		elseif mUpper:find("RUSH") then
			setTabBadge(combatTab, "RUSH", Color3.fromRGB(251, 146, 60))
		elseif mUpper:find("WAVE") then
			setTabBadge(combatTab, "WAVE", Color3.fromRGB(167, 139, 250))
		else
			setTabBadge(combatTab, "PUSH", Color3.fromRGB(52, 211, 153))
		end
		local pity = tonumber(snap.pity) or 0
		setTabBadge(teamTab, fmtShort(pity), pity >= 4000 and Color3.fromRGB(251, 191, 36) or Color3.fromRGB(192, 132, 252))
		local tavStr = tostring(snap.tavern or "Idle")
		local tavCount = 0
		for _ in tavStr:gmatch("s%d") do tavCount += 1 end
		setTabBadge(gearTab, tavCount > 0 and ("TAV " .. tavCount) or "IDLE", tavCount > 0 and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(148, 163, 184))
		setTabBadge(rosterTab, tostring(snap.evoCount or 0) .. " EVO", Color3.fromRGB(129, 140, 248))
	end)
	tryUI("stats", function()
		statPower:Set(tonumber(snap.power) or 0)
		statGems:Set(tonumber(snap.gems) or 0)
		statOre:Set(tonumber(snap.ore) or 0)
		statRaids:Set(tonumber(snap.raidWins) or 0)
	end)
	tryUI("progress", function()
		local pity = tonumber(snap.pity) or 0
		pityProg:Set(pity)
		pityProg:SetText(fmtNum(pity) .. " / 5,000")
		local night = tonumber(snap.night) or 0
		nightProg:Set(night)
		nightProg:SetText(tostring(night) .. " / 45")
	end)
	tryUI("statusText", function()
		local wbStr = snap.wbUp and "ACTIVE NOW!" or ((tonumber(snap.wbMin) or -1) >= 0 and (tostring(snap.wbMin) .. "m") or "?")
		local pwrSign = dPower >= 0 and "+" or ""
		local gemSign = dGems >= 0 and "+" or ""
		local modeShort = tostring(snap.mode or "idle"):gsub("%s*%(Pwr %d+%)", "")
		local lines = {
			string.format("Mode: %s  •  Up %s  •  Pwr %s%s  •  Gems %s%s  •  +%d Raids (%d/hr)",
				modeShort, fmtDuration(elapsed), pwrSign, fmtNum(dPower), gemSign, fmtNum(dGems), dRaids, raidsPerHr),
			string.format("Lv %d  •  Hard %d/45  •  Wave %d  •  Evos %d (%d left, %s gems)  •  +%d Rolls  •  Pity ETA %s  •  Crests %s (%d)",
				tonumber(snap.level) or 1, tonumber(snap.hard) or 0, tonumber(snap.bestWave) or 0,
				tonumber(snap.evoCount) or 0, tonumber(snap.evoLeft) or 0, fmtShort(snap.evoGems), dRolls, pityEtaStr, fmtNum(snap.crestTokens), tonumber(snap.crestPity) or 0),
			"Team: " .. (snap.team ~= "" and tostring(snap.team) or "-") .. "  •  Tav: " .. tostring(snap.tavern or "Idle") .. "  •  WB: " .. wbStr
				.. string.format("  •  Arena: %dtix/%dtok  •  Shards: %s", tonumber(snap.arenaTickets) or 0, tonumber(snap.arenaCoins) or 0, fmtNum(snap.pixelmasShards)),
		}
		statusText:Set(table.concat(lines, "\n"))
	end)
	local act = tostring(snap.lastAction or "")
	if act ~= "" and act ~= lastLoggedAction then
		lastLoggedAction = act
		tryUI("console", function()
			activityConsole:Append("[" .. os.date("%H:%M:%S") .. "] " .. act)
		end)
	end
	-- Refresh full Roster/Gear/Pet inspector on startup and every 6s
	if tickCount == 1 or tickCount % 3 == 0 then
		tryUI("roster", function()
			local rep = buildRosterReport()
			rosterTeamText:Set(rep.team)
			rosterBenchText:Set(rep.bench)
			rosterPetsText:Set(rep.pets)
			rosterInvText:Set(rep.inv)
		end)
	end
end
task.spawn(function()
	ensureIdentity()
	refreshTelemetry()
	while uiAlive and not window.unloaded and genv.__aplMaxEvolveUIGen == MY_UI_GEN and (not STATE or STATE.alive()) do
		task.wait(2.0)
		if not uiAlive or window.unloaded then break end
		refreshTelemetry()
	end
end)
window:Toast({
	title = "Slopix Hub",
	subtitle = "Anime Pixel Legends • Ready",
})
return {
	ok = true,
	customSource = usingCustom,
	library = usingCustom and "Rayfield Gen2+" or "Rayfield Gen2",
}
end
local __ok, __res = xpcall(__buildCockpit, debug.traceback)
if not __ok then
	warn("[APL-UI-TB] " .. tostring(__res))
	return { ok = false, trace = tostring(__res) }
end
return __res
end, debug.traceback)
if not __uiOk then
	warn('[APL-AIO] UI startup error: ' .. tostring(__uiRes))
	return { ok = false, stage = 'ui', error = tostring(__uiRes) }
end
return {
	ok = true,
	build = 'all-in-one',
	version = 'v12.8 + Cockpit v2.0',
}
