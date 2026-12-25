CSV.tables.table_instance_area={
[1]={1,'幻影之血',{1,2,},{1,2,},{},'ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameNo1.png','ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameopen1.png','19世纪末，英国贵族乔纳森·乔斯达为了打倒化为吸血鬼的迪奥，他与波纹之师齐贝林，盟友史比特瓦根同投身于对抗尸身人的战斗之中，乔纳森与迪奥，这两人因石鬼面而生的宿命故事。','空着',1,},
[2]={2,'星尘斗士',{3,4,5,6,7,},{3,4,5,6,7,},{},'ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameNo2.png','ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameopen2.png','1987年,日本,空条承太郎的母亲空条荷莉因迪奥的重生与其替身能力的觉醒陷入病危，为了拯救命在旦夕的母亲，承太郎、乔瑟夫、花京院典明与阿布德尔一行出发前往DIO的藏匿地：埃及。','可掉落各品质的"过去"卡片，层数越高，掉落高品质卡片的概率越大',3,},
[3]={3,'战斗潮流',{8,9,10,},{8,9,10,},{},'ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameNo3.png','ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameopen3.png','1938年的美国，乔纳森·乔斯达的孙子乔瑟夫·乔斯达，与波纹战士的西撒、莉莎莉莎，和比石鬼面的吸血鬼更加强大的古代智慧生物柱之男，为了抢夺完美的艾哲红石——超级艾哲而决一死战。','可掉落各品质的"对策"卡片，层数越高，掉落高品质卡片的概率越大',2,},
[4]={4,'埃及远征',{11,12,13,14,15,16,},{11,12,13,14,15,16,},{20001,20002,},'ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameNo4.png','ccbResources/common_ui/HXH_Instance/HXH_Name/WordsInstanceNameopen4.png','1988年，埃及，在漫长的旅途过后，乔斯达一行人终于到达了埃及，却受到迪奥与九位不明身份的男女接触的消息，同时SPW财团也为乔斯达一行人送来了帮手。','可掉落各品质的"现在"卡片，层数越高，掉落高品质卡片的概率越大',4,},
}
local tbl = CSV.tables.table_instance_area
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		area_id=curTable[1],
		area_name=curTable[2],
		area_normal=curTable[3],
		area_elite=curTable[4],
		area_search=curTable[5],
		area_name_pic_big=curTable[6],
		area_name_pic=curTable[7],
		des=curTable[8],
		elite_drop_des=curTable[9],
		card_type=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
