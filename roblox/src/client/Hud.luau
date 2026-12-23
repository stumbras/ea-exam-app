-- Hud.luau
-- One open panel at a time. The radio and pad button ask if a panel is open.

local Hud = {}

local open: { [string]: boolean } = {}
local closers: { [string]: () -> () } = {}
local listeners: { (boolean) -> () } = {}

local function any(): boolean
	for _, on in open do
		if on then
			return true
		end
	end
	return false
end

local function ping()
	local blocked = any()
	for _, fn in listeners do
		fn(blocked)
	end
end

function Hud.set(name: string, isOpen: boolean)
	if isOpen then
		open[name] = true
	else
		open[name] = nil
	end
	ping()
end

function Hud.bind(name: string, close: () -> ())
	closers[name] = close
end

function Hud.claim(name: string)
	for other, close in closers do
		if other ~= name and open[other] then
			close()
		end
	end
	Hud.set(name, true)
end

function Hud.close(name: string)
	local close = closers[name]
	if close then
		close()
	end
end

function Hud.listen(fn: (boolean) -> ())
	table.insert(listeners, fn)
	fn(any())
end

return Hud
