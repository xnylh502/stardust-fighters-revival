CSV.tables.client_table_ui_rule={
[1]={1,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[2]={2,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[3]={3,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[4]={4,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[5]={5,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[6]={6,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[7]={7,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[8]={8,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[9]={9,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
[10]={10,'签到','规则大名','今天签到','明日签到','后日签到','vip签到','补签','不签次数','blabla','blabla','blabla','blabla',},
}
local tbl = CSV.tables.client_table_ui_rule
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		ui=curTable[2],
		rule=curTable[3],
		rule1=curTable[4],
		rule2=curTable[5],
		rule3=curTable[6],
		rule4=curTable[7],
		rule5=curTable[8],
		rule6=curTable[9],
		rule7=curTable[10],
		rule8=curTable[11],
		rule9=curTable[12],
		rule10=curTable[13],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
