local env=setmetatable({},{__index=_G}); env._G=env
env.StaticPopupDialogs={}; env.UNKNOWNOBJECT="Unknown"; env.UNKNOWN="Unknown"
env.wipe=function(t) for k in pairs(t) do t[k]=nil end return t end
env.time,env.date=function() return 1000000 end,os.date
env.GetRealmName=function() return "Realm" end
local unit="Unknown"; env.UnitFullName=function() return unit,nil end
env.CreateFrame=function() return setmetatable({},{__index=function() return function() end end}) end
local LV={modules={},RegisterEvent=function() end,RegisterOptionalEvent=function() end,Print=function() end}
for _,p in ipairs{"Core/Constants.lua","Core/Util.lua","Core/Migration.lua","Core/Store.lua","Core/Guild.lua","Core/Seasons.lua","Events/Loot.lua","UI/Widgets.lua","UI/MainFrame.lua","UI/HistoryMeters.lua"} do setfenv(assert(loadfile(p)),env)("PopLoot",LV) end
local function eq(a,b,l) assert(a==b,l..": "..tostring(a).." vs "..tostring(b)) end
eq(LV.Util:UnitFullName("raid1"),"","unknown unit"); unit="Bob"; eq(LV.Util:UnitFullName("raid1"),"Bob-Realm","real unit")
env.PopLootDB={g={G={d={n={"Main-Realm","Alt-Realm","Unknown-Realm"},i={"item:5"},s={"BossA"}},
 o={[2]={tag="alt",main=1}}, gr={[1]={},[2]={},[3]={}},
 r={r1={id="r1",st=900000,team="main",p={[1]=1,[3]=1},late={[3]=1},kills={{ts=900100,e=7,b=1,p={1,3}}}}},
 l={{id="a",sid="r1",ts=900110,itemID=5,e=7,src="boss",p=1},{id="b",sid="r1",ts=900160,itemID=5,e=0,src="roll",p=1,did=16},
    {id="c",sid="r1",ts=900160,itemID=6,e=0,src="roll",p=1},{id="d",sid="r1",ts=900000,itemID=6,e=0,src="boss",p=3,did=15},{id="e",sid="r1",ts=900000,itemID=6,e=0,src="bonus",p=1}}}}}
LV.Store:Initialize(); local rec=LV.Store:GuildRecord("G"); local r=rec.r.r1
eq(r.p[3],nil,"unknown here removed"); eq(r.late[3],nil,"unknown late removed"); eq(#r.kills[1].p,1,"kill list"); eq(r.p[1],1,"real kept"); eq(#rec.l,5,"loot kept")
local U=LV.UI
eq(U:LootBossDifficultyDisplay("G",rec.l[2]),"(M) BossA","roll boss"); eq(U:LootBossDisplay("G",rec.l[3]),"","roll without evidence")
eq(U:LootBossDifficultyDisplay("G",rec.l[4]),"(H) Trash","trash"); eq(U:LootBossDisplay("G",rec.l[5]),"","bonus")
eq(U:RaidTypeLabel({reason="auto_scheduled"}),"Scheduled","type"); eq(U:RaidTypeLabel({reason=""}),"Raid","type blank")
LV.Seasons.RaidMatchesRange=function() return true end; U.SelectedSeasonFilter=function() return "all" end
local shown; U.ShowMeterPlayerDetail=function(_,_,row) shown=row end
U:ShowPlayerDetailForName("G",2,"main")
eq(shown.id,2,"alt id"); eq(shown.name,"Alt","alt name"); eq(shown.attended,1,"alt attended"); eq(shown.attendanceMain,"Main","alt main"); eq(#shown.nights,1,"alt nights")
print("PASS: placeholder names, trash and roll bosses, raid types and alt attendance")
U.meterDetailHidden = { here = true }
local visible = U:VisibleMeterNights({ nights = { { status = "here" }, { status = "bench" }, { status = "late" }, { status = "noshow" }, {} } })
eq(#visible, 3, "Hiding Here also hides Standby"); eq(visible[1].status, "late", "Late nights stay visible")
U.meterDetailHidden = nil
print("PASS: player raid nights filter by attendance type")
local stats = U:MeterDetailStats({ eligibleRaids = 24, attended = 21, here = 18, late = 3, out = 0, noshow = 3 }, 24)
eq(stats[1].value, "88%", "Attendance box matches the attendance percentage"); eq(stats[2].value, "75%", "Here box")
eq(stats[3].value, "13%", "Late box"); eq(stats[4].value, "0%", "Out box"); eq(stats[5].count, 3, "NoShow count")
eq(stats[3].color == stats[5].color and stats[4].color ~= stats[5].color, true, "Box colors follow the percentage")
eq(U:MeterDetailStats({ attended = 0 }, 0)[1].value, "-", "Players without raids show a dash")
print("PASS: player attendance boxes")
local function attendColor(attended) return U:MeterDetailStats({ eligibleRaids = 100, attended = attended, late = 5, noshow = 50 }, 100) end
local green = attendColor(86)[1].color
local yellow, red = attendColor(86)[3].color, attendColor(86)[5].color
eq(attendColor(100)[1].color, green, "100% is green"); eq(green ~= yellow and green ~= red, true, "86% is green")
eq(attendColor(85)[1].color, yellow, "85% is yellow"); eq(attendColor(70)[1].color, yellow, "70% is yellow")
eq(attendColor(69)[1].color, red, "69% is red")
print("PASS: attendance color cutoffs")
rec.cfg.teams = { { id = "main", name = "Main", ro = { [1] = { t = "raider" } } } }
-- A missed raid is a NoShow for guild members, not for pugs or a raid still running.
rec.r.r2 = { id = "r2", st = 950000, team = "main", p = { [4] = 1 }, b = {}, late = {}, out = {}, noshow = {}, kills = {} }
rec.r.r3 = { id = "r3", st = 960000, team = "main", p = { [4] = 1 }, b = {}, late = {}, out = {}, noshow = {}, kills = {} }
rec.d.n[4] = "Visitor-Realm"; rec.o[1] = { tag = "guild" }; rec.o[4] = { tag = "pug" }; rec.cur = "r3"
rec.r.r1.p[4] = nil; rec.r.r0 = { id = "r0", st = 890000, team = "main", p = {}, b = {}, late = {}, out = {}, noshow = {}, kills = {} }
local byName = {}
for _, row in ipairs((U:AttendanceMeterRows("G", rec, "all", "all", true))) do byName[row.name] = row end
local function statuses(row) local out = {} for _, n in ipairs(row.nights) do out[#out + 1] = n.status end return table.concat(out, ",") end
eq(statuses(byName.Main), "empty,noshow,here,prejoin", "Missed raid becomes NoShow")
eq(byName.Main.noshow, 1, "Missed raid is counted once")
eq(statuses(byName.Visitor), "here,here,empty,empty", "Pugs are never marked NoShow for missing a raid")
eq(next(rec.r.r2.noshow), nil, "Saved attendance is not changed")
print("PASS: missed raids show as NoShow for guild members only")
local S = LV.Store
local team = { id = "main", name = "Main", ro = { [1] = { t = "helper", p = "tank" } } }
rec.cfg.teams = { team }
local function mainNights()
    for _, row in ipairs((U:AttendanceMeterRows("G", rec, "all", "all", true))) do
        if row.name == "Main" then return (statuses(row)) end
    end
end
local MISSED, UNMARKED = "empty,noshow,here,prejoin", "empty,empty,here,prejoin"
eq(mainNights(), UNMARKED, "Helpers are not expected by default")
for _, kind in ipairs({ "raider", "trial", "helper", "social" }) do
    team.ro[1].t = kind
    team.ns = nil; S:SetNoShowType(team, kind, true)
    eq(mainNights(), MISSED, kind .. " gets NoShow when selected")
    S:SetNoShowType(team, kind, false)
    eq(mainNights(), UNMARKED, kind .. " stays Not marked when not selected")
end
team.ns = nil
S:SetNoShowType(team, "raider", false); S:SetNoShowType(team, "trial", false)
eq(team.ns, "none", "Nobody can be selected"); eq(next(S:NoShowTypes(team)), nil, "Nobody means nobody")
eq(next(S:NoShowTypes(S:GlobalPugTeam())), nil, "Pugs raids never mark NoShow")
print("PASS: each team chooses who gets a NoShow")
-- Coming off the roster stops tracking; raids missed before that still count.
local function mainRow()
    for _, row in ipairs((U:AttendanceMeterRows("G", rec, "all", "all", true))) do
        if row.name == "Main" then return row end
    end
end
team.ns = nil; rec.cur = nil
S:SetTeamRosterPlayer("G", "main", 1, "raider", "tank")
eq(statuses(mainRow()), "noshow,noshow,here,prejoin", "Rostered raider misses two raids"); eq(mainRow().eligibleRaids, 3, "Three eligible raids")
env.time = function() return 955000 end
eq(S:RemoveTeamRosterPlayer("G", "main", 1), true, "Removed from the roster")
eq(statuses(mainRow()), "noshow,here,prejoin", "Only the raid missed before removal counts")
eq(mainRow().eligibleRaids, 2, "Later raids are not eligible"); eq(mainRow().noshow, 1, "One NoShow kept")
S:NormalizeTeams(rec); eq(rec.cfg.teams[1].rx[1].at, 955000, "Removal date survives a reload")
S:SetTeamRosterPlayer("G", "main", 1, "raider", "tank")
eq(statuses(mainRow()), "noshow,noshow,here,prejoin", "Adding them back resumes tracking"); eq(team.rx and team.rx[1], nil, "Removal date cleared")
team.ro = { [2] = { t = "raider" } }
eq(statuses(mainRow()), "noshow,noshow,here,prejoin", "A rostered alt counts for its main")
team.ro = {}; team.rx = nil
eq(statuses(mainRow()), "here,prejoin", "Never rostered: missed raids do not count")
team.ro = { [1] = { t = "trial" }, [2] = { t = "raider" } }
local noteRemovals = S:ReplaceTeamRoster("G", "main"); S:SetTeamRosterPlayer("G", "main", 2, "raider"); noteRemovals()
eq(team.rx[1].t, "trial", "Synced or imported rosters note who was dropped"); eq(team.rx[2], nil, "Kept players are not noted")
print("PASS: removing someone from the roster stops tracking them")
