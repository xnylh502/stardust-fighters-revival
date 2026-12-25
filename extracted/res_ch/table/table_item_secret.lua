CSV.tables.table_item_secret={
[170001]={170001,'秘宝1',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170002]={170002,'秘宝2',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170003]={170003,'秘宝3',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170004]={170004,'秘宝4',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170005]={170005,'秘宝5',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170006]={170006,'秘宝6',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
[170007]={170007,'秘宝7',1,10000,1,1,'',{20001,20002,},{100,200,},'这是一个极品宝箱','宝箱散发着神秘的光芒','ccbResources/HXH_item_icon/gonghuisuipian.png',0,1,},
}
local tbl = CSV.tables.table_item_secret
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		quality=curTable[3],
		price=curTable[4],
		drop_count=curTable[5],
		drop_time=curTable[6],
		overdue_time=curTable[7],
		reward_goods=curTable[8],
		reward_count=curTable[9],
		des=curTable[10],
		extrac=curTable[11],
		path=curTable[12],
		red_tips=curTable[13],
		use_tips=curTable[14],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
