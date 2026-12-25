CSV.tables.table_color_fruit_reward={
[1]={1,'四等奖',1,{20002,10058,20001,},{30,1,10000,},'ccbResources/common_ui/HXH_DoubleColor/WordsAwardRank5.png',},
[2]={2,'三等奖',2,{20002,30002,20001,},{30,1,30000,},'ccbResources/common_ui/HXH_DoubleColor/WordsAwardRank4.png',},
[3]={3,'二等奖',3,{20002,30002,20001,},{100,2,50000,},'ccbResources/common_ui/HXH_DoubleColor/WordsAwardRank3.png',},
[4]={4,'一等奖',4,{20002,20020,20001,},{200,1,100000,},'ccbResources/common_ui/HXH_DoubleColor/WordsAwardRank2.png',},
[5]={5,'特等奖',5,{20002,20021,20001,},{500,1,200000,},'ccbResources/common_ui/HXH_DoubleColor/WordsAwardRank1.png',},
}
local tbl = CSV.tables.table_color_fruit_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		all_balls=curTable[3],
		reward_goods=curTable[4],
		reward_count=curTable[5],
		pic=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
