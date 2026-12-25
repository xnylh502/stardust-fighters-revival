CSV.tables.table_jade_hole={
[1]={1,'剑柄',1,50,{2,6,},'<text>剑柄只可镶嵌</text><color>r=255,g=255,b=0</color><text>生命</text><text>和</text><color>r=255,g=255,b=0</color><text>命中</text><text>玉石</text>',},
[2]={2,'剑柄',1,55,{2,6,},'<text>剑柄只可镶嵌</text><color>r=255,g=255,b=0</color><text>生命</text><text>和</text><color>r=255,g=255,b=0</color><text>命中</text><text>玉石</text>',},
[3]={3,'剑脊',1,50,{3,5,},'<text>剑脊只可镶嵌</text><color>r=255,g=255,b=0</color><text>防御</text><text>和</text><color>r=255,g=255,b=0</color><text>闪避</text><text>玉石</text>',},
[4]={4,'剑脊',1,60,{3,5,},'<text>剑脊只可镶嵌</text><color>r=255,g=255,b=0</color><text>防御</text><text>和</text><color>r=255,g=255,b=0</color><text>闪避</text><text>玉石</text>',},
[5]={5,'剑锋',1,50,{1,4,},'<text>剑锋只可镶嵌</text><color>r=255,g=255,b=0</color><text>攻击</text><text>和</text><color>r=255,g=255,b=0</color><text>暴击</text><text>玉石</text>',},
[6]={6,'剑锋',1,65,{1,4,},'<text>剑锋只可镶嵌</text><color>r=255,g=255,b=0</color><text>攻击</text><text>和</text><color>r=255,g=255,b=0</color><text>暴击</text><text>玉石</text>',},
[101]={101,'左上',2,50,{2,6,},'<text>左上只可镶嵌</text><color>r=255,g=255,b=0</color><text>生命</text><text>和</text><color>r=255,g=255,b=0</color><text>命中</text><text>玉石</text>',},
[102]={102,'右上',2,55,{2,6,},'<text>右上只可镶嵌</text><color>r=255,g=255,b=0</color><text>生命</text><text>和</text><color>r=255,g=255,b=0</color><text>命中</text><text>玉石</text>',},
[103]={103,'左中',2,50,{3,5,},'<text>左中只可镶嵌</text><color>r=255,g=255,b=0</color><text>防御</text><text>和</text><color>r=255,g=255,b=0</color><text>闪避</text><text>玉石</text>',},
[104]={104,'右中',2,60,{3,5,},'<text>右中只可镶嵌</text><color>r=255,g=255,b=0</color><text>防御</text><text>和</text><color>r=255,g=255,b=0</color><text>闪避</text><text>玉石</text>',},
[105]={105,'左下',2,50,{1,4,},'<text>左下只可镶嵌</text><color>r=255,g=255,b=0</color><text>攻击</text><text>和</text><color>r=255,g=255,b=0</color><text>暴击</text><text>玉石</text>',},
[106]={106,'右下',2,65,{1,4,},'<text>右下只可镶嵌</text><color>r=255,g=255,b=0</color><text>攻击</text><text>和</text><color>r=255,g=255,b=0</color><text>暴击</text><text>玉石</text>',},
}
local tbl = CSV.tables.table_jade_hole
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		jade_pos=curTable[2],
		hole_type=curTable[3],
		open_level=curTable[4],
		jade_type=curTable[5],
		jade_tip=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
