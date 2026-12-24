--[[
	HANX HUB - vd.lua AUTO UPDATE (simpel, tanpa notifikasi)
	- Ambil vd.lua paling baru dari GitHub, lalu loadstring.
	- Pakai commit sha dari GitHub API biar tidak kena cache raw.
	- Support file obfuscate (ada pengaman math.ldexp).
]]

local URL = "https://raw.githubusercontent.com/hannnanzaa-sys/asddd/refs/heads/main/vd.lua"

-- Pengaman untuk file obfuscate.
if not math.ldexp then
	math.ldexp = function(m, e) return m * 2 ^ e end
end

local bust = "?t=" .. tostring(os.time()) .. "_" .. tostring(math.random(100000, 999999))

local function fetchLatest()
	-- Ambil commit sha terbaru vd.lua lewat GitHub API.
	local ok, sha = pcall(function()
		local info = game:HttpGet("https://api.github.com/repos/hannnanzaa-sys/asddd/commits?per_page=1&path=vd.lua&t=" .. bust)
		if type(info) == "string" then
			return info:match('"sha"%s*:%s*"(%x+)"')
		end
	end)
	if ok and type(sha) == "string" and #sha >= 7 then
		local ok2, body = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/hannnanzaa-sys/asddd/" .. sha .. "/vd.lua" .. bust)
		end)
		if ok2 and type(body) == "string" and #body > 100 then
			return body
		end
	end
	-- Cadangan: ambil langsung dari main.
	return game:HttpGet(URL .. bust)
end

local source = fetchLatest()
loadstring(source, "=hanxhub")()
