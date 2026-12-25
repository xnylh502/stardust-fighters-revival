CSV.tables.client_type_rank={
[1]={1,'演武堂',1,'ccbResources/talent_word/wu.png',},
[2]={2,'三人战力',1,'ccbResources/talent_word/wu.png',},
[3]={3,'六人战力',1,'ccbResources/talent_word/wu.png',},
[4]={4,'帮派',1,'ccbResources/talent_word/wu.png',},
[5]={5,'矿洞',1,'ccbResources/talent_word/wu.png',},
}
local tbl = CSV.tables.client_type_rank
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		type=curTable[3],
		path=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
