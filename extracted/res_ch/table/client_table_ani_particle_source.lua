CSV.tables.client_table_ani_particle_source={
[1000]={1000,'ccbResources/ani_particle/par_jiuguan01.plist','【念兽】念兽招募粒子01',},
[1001]={1001,'ccbResources/ani_particle/par_jiuguan02.plist','【念兽】念兽招募粒子02',},
[1002]={1002,'ccbResources/ani_particle/par_suipian01.plist','【酒馆】念写招募粒子01',},
[1003]={1003,'ccbResources/ani_particle/par_suipian02.plist','【酒馆】念写招募粒子02',},
}
local tbl = CSV.tables.client_table_ani_particle_source
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		plist=curTable[2],
		des=curTable[3],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
