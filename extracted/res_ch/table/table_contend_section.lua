CSV.tables.table_contend_section={
[1]={1,'初出茅庐',0,10,100,40,0,{20006,20001,20002,},{1000,20000,10,},'ccbResources/common_ui/Arena/Icon/01chuchumaolu.png',0,'ccbResources/common_ui/Arena/Title/WoradTitle1.png',},
[2]={2,'山中草莽',20,40,200,80,0,{20006,20001,20002,},{1000,50000,30,},'ccbResources/common_ui/Arena/Icon/02shanzhongcaomang.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle2.png',},
[3]={3,'初露锋芒I',50,50,250,100,20,{20006,20001,20002,},{1200,60000,50,},'ccbResources/common_ui/Arena/Icon/03chulufengmang.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle4.png',},
[4]={4,'初露锋芒II',80,60,300,120,50,{20006,20001,20002,},{1200,80000,50,},'ccbResources/common_ui/Arena/Icon/03chulufengmang.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle5.png',},
[5]={5,'名声鹊起I',110,70,350,140,50,{20006,20001,20002,},{1200,100000,80,},'ccbResources/common_ui/Arena/Icon/04shengmingqueqi.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle7.png',},
[6]={6,'名声鹊起II',140,80,400,160,50,{20006,20001,20002,},{1200,120000,80,},'ccbResources/common_ui/Arena/Icon/04shengmingqueqi.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle8.png',},
[7]={7,'举世闻名I',170,90,450,180,110,{20006,20001,20002,},{1500,150000,100,},'ccbResources/common_ui/Arena/Icon/05jushiwenming.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle11.png',},
[8]={8,'举世闻名II',210,100,500,200,110,{20006,20001,20002,},{1500,160000,100,},'ccbResources/common_ui/Arena/Icon/05jushiwenming.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle12.png',},
[9]={9,'傲视群雄I',250,110,550,220,170,{20006,20001,20002,},{1500,180000,100,},'ccbResources/common_ui/Arena/Icon/06aoshiqunxiong.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle16.png',},
[10]={10,'傲视群雄II',290,120,600,240,170,{20006,20001,20002,},{1500,200000,100,},'ccbResources/common_ui/Arena/Icon/06aoshiqunxiong.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle17.png',},
[11]={11,'傲视群雄III',330,130,650,260,170,{20006,20001,20002,},{1500,220000,100,},'ccbResources/common_ui/Arena/Icon/06aoshiqunxiong.png','ccbResources/common_ui/Arena/Icon/iii.png','ccbResources/common_ui/Arena/Title/WoradTitle18.png',},
[12]={12,'震古烁今I',370,140,700,280,250,{20006,20001,20002,},{1800,250000,100,},'ccbResources/common_ui/Arena/Icon/07zhengushuojin.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle21.png',},
[13]={13,'震古烁今II',410,150,750,300,250,{20006,20001,20002,},{1800,280000,100,},'ccbResources/common_ui/Arena/Icon/07zhengushuojin.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle22.png',},
[14]={14,'震古烁今III',450,160,800,320,250,{20006,20001,20002,},{1800,300000,100,},'ccbResources/common_ui/Arena/Icon/07zhengushuojin.png','ccbResources/common_ui/Arena/Icon/iii.png','ccbResources/common_ui/Arena/Title/WoradTitle23.png',},
[15]={15,'绝世无双I',490,170,850,340,370,{20006,20001,20002,},{1800,350000,100,},'ccbResources/common_ui/Arena/Icon/08jueshiwushuang.png','ccbResources/common_ui/Arena/Icon/i.png','ccbResources/common_ui/Arena/Title/WoradTitle26.png',},
[16]={16,'绝世无双II',530,180,900,360,370,{20006,20001,20002,},{1800,400000,100,},'ccbResources/common_ui/Arena/Icon/08jueshiwushuang.png','ccbResources/common_ui/Arena/Icon/ii.png','ccbResources/common_ui/Arena/Title/WoradTitle27.png',},
[17]={17,'绝世无双III',580,190,950,380,370,{20006,20001,20002,},{1800,450000,100,},'ccbResources/common_ui/Arena/Icon/08jueshiwushuang.png','ccbResources/common_ui/Arena/Icon/iii.png','ccbResources/common_ui/Arena/Title/WoradTitle28.png',},
[18]={18,'天外飞仙',630,200,1000,400,370,{20006,20001,20002,},{2000,500000,100,},'ccbResources/common_ui/Arena/Icon/09tianwaifeixian.png',0,'ccbResources/common_ui/Arena/Title/WoradTitle31.png',},
}
local tbl = CSV.tables.table_contend_section
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		section_score=curTable[3],
		auto_coin=curTable[4],
		win_coin=curTable[5],
		fail_coin=curTable[6],
		reset_down=curTable[7],
		reward_goods=curTable[8],
		reward_count=curTable[9],
		icon=curTable[10],
		icon_num=curTable[11],
		title=curTable[12],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
