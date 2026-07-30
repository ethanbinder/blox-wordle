--!strict
-- Curated Roblox-themed answer pool. Every word is exactly 5 letters and also
-- present in ValidGuesses (enforced by tests/run.luau). Order here is NOT the
-- daily order — the server shuffles deterministically with DAILY_SHUFFLE_SEED.

local ANSWERS = {
	-- Currency, economy & trading
	"robux", -- the currency
	"trade", -- limited trading
	"snipe", -- sniping underpriced limiteds
	"coins", -- in-game currencies everywhere
	"scams", -- watch out for "free robux"
	"promo", -- promo codes
	"codes", -- game codes for freebies
	"devex", -- Developer Exchange

	-- Memorabilia & catalog
	"visor", -- the classic blue visor
	"halos", -- Royale High halos
	"valks", -- Valkyrie helms
	"crown", -- catalog crowns
	"wings", -- catalog wings
	"sword", -- the classic linked sword
	"knife", -- Murder Mystery 2 knives
	"shirt", -- classic shirts
	"pants", -- classic pants
	"faces", -- classic face collection
	"chill", -- the Chill face
	"merch", -- Roblox merch
	"badge", -- game badges
	"gears", -- classic gear items

	-- Avatars & identity
	"bacon", -- bacon hair
	"noobs", -- yellow-and-blue legends
	"guest", -- RIP guests
	"torso", -- avatar body part
	"rthro", -- the Rthro avatar style
	"emote", -- avatar emotes
	"skins", -- game skins

	-- Building & creation
	"brick", -- it all started with bricks
	"studs", -- the classic stud texture
	"parts", -- everything is Parts
	"union", -- solid modeling unions
	"model", -- free models
	"decal", -- decals
	"block", -- blocky builds
	"build", -- building games
	"place", -- every game is a Place
	"spawn", -- spawn points
	"plaza", -- hangout plazas

	-- Top games & genres
	"adopt", -- Adopt Me!
	"piggy", -- Piggy
	"doors", -- DOORS
	"tower", -- Tower of Hell
	"blade", -- Blade Ball
	"royal", -- Royale High
	"rival", -- Rivals
	"fruit", -- Blox Fruits
	"pizza", -- Work at a Pizza Place
	"meeps", -- MeepCity pets
	"anime", -- anime games
	"obbys", -- obstacle courses
	"arena", -- arena battlers
	"carts", -- classic cart rides
	"vibes", -- vibe games
	"hotel", -- hotel roleplays & horror

	-- Community & culture
	"bloxy", -- the Bloxy Awards
	"admin", -- admin commands
	"oofed", -- the legendary oof
	"laggy", -- blame the lag
	"fling", -- getting flung off the map
	"reset", -- reset character
	"group", -- Roblox groups
	"clans", -- old-school clans
	"forum", -- RIP the forums
	"event", -- platform events
	"lobby", -- game lobbies
	"quest", -- daily quests
	"level", -- leveling up
	"games", -- millions of experiences
}

return table.freeze(ANSWERS)
