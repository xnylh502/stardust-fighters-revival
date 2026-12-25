CSV.tables.client_table_bgm_resource={
[100001]={100001,'爆炸|轻01','sound/bg_sound/city.mp3',100,1,},
[100002]={100002,'爆炸|轻02','sound/bg_sound/demon.mp3',100,1,},
[100003]={100003,'爆炸|轻03','sound/bg_sound/login.mp3',85,1,},
[100004]={100004,'爆炸|轻04','sound/bg_sound/lose.mp3',100,0,},
[100005]={100005,'爆炸|轻05','sound/bg_sound/win.mp3',100,0,},
[100006]={100006,'爆炸|轻06','sound/bg_sound/zhandou.mp3',80,1,},
}
local tbl = CSV.tables.client_table_bgm_resource
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		sound_id=curTable[1],
		name=curTable[2],
		sound_path=curTable[3],
		sound_vol=curTable[4],
		loop=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
