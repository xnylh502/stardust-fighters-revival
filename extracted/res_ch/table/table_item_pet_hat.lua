CSV.tables.table_item_pet_hat={
[70001]={70001,'三毛圣诞帽（15天）',4,0,0,5,1296000,1,'ccbResources/pet_skill_icon/hat_pet1.png','','三毛的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70002]={70002,'小狐熊圣诞帽（15天）',4,0,0,5,1296000,2,'ccbResources/pet_skill_icon/hat_pet2.png','','小狐熊的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70003]={70003,'泡泡马圣诞帽（15天）',4,0,0,5,1296000,3,'ccbResources/pet_skill_icon/hat_pet3.png','','泡泡马的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70004]={70004,'遥控老鼠圣诞帽（15天）',4,0,0,5,1296000,4,'ccbResources/pet_skill_icon/hat_pet4.png','','遥控老鼠的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70005]={70005,'魔狐圣诞帽（15天）',4,0,0,5,1296000,5,'ccbResources/pet_skill_icon/hat_pet5.png','','魔狐的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70007]={70007,'太阳罗盘圣诞帽（15天）',4,0,0,5,1296000,7,'ccbResources/pet_skill_icon/hat_pet7.png','','太阳罗盘的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得同款装扮时重置持续时间。',},
[70101]={70101,'三毛圣诞帽（永久）',5,0,0,5,999999999,1,'ccbResources/pet_skill_icon/hat_pet1.png','','三毛的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70102]={70102,'小狐熊圣诞帽（永久）',5,0,0,5,999999999,2,'ccbResources/pet_skill_icon/hat_pet2.png','','小狐熊的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70103]={70103,'泡泡马圣诞帽（永久）',5,0,0,5,999999999,3,'ccbResources/pet_skill_icon/hat_pet3.png','','泡泡马的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70104]={70104,'遥控老鼠圣诞帽（永久）',5,0,0,5,999999999,4,'ccbResources/pet_skill_icon/hat_pet4.png','','遥控老鼠的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70105]={70105,'魔狐圣诞帽（永久）',5,0,0,5,999999999,5,'ccbResources/pet_skill_icon/hat_pet5.png','','魔狐的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70107]={70107,'太阳罗盘圣诞帽（永久）',5,0,0,5,999999999,7,'ccbResources/pet_skill_icon/hat_pet7.png','','太阳罗盘的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~获得后永久有效。',},
[70201]={70201,'三毛圣诞帽（临时）',5,0,0,5,180,1,'ccbResources/pet_skill_icon/hat_pet1.png','','三毛的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
[70202]={70202,'小狐熊圣诞帽（临时）',5,0,0,5,180,2,'ccbResources/pet_skill_icon/hat_pet2.png','','小狐熊的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
[70203]={70203,'泡泡马圣诞帽（临时）',5,0,0,5,180,3,'ccbResources/pet_skill_icon/hat_pet3.png','','泡泡马的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
[70204]={70204,'遥控老鼠圣诞帽（临时）',5,0,0,5,180,4,'ccbResources/pet_skill_icon/hat_pet4.png','','遥控老鼠的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
[70205]={70205,'魔狐圣诞帽（临时）',5,0,0,5,180,5,'ccbResources/pet_skill_icon/hat_pet5.png','','魔狐的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
[70207]={70207,'太阳罗盘圣诞帽（临时）',5,0,0,5,180,7,'ccbResources/pet_skill_icon/hat_pet7.png','','太阳罗盘的专属圣诞帽，戴上后到杜王町玩耍可是非常拉风呢~',},
}
local tbl = CSV.tables.table_item_pet_hat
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
		pet_id=curTable[8],
		path=curTable[9],
		extra=curTable[10],
		des=curTable[11],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
