CSV.tables.client_table_teach_cartoon={
[1]={1,'角色世界','ccbResources/common_ui/HXH_Cartoon/Cartoon1.jpg',7,45,3,1,51,4,0.3,'怪兽、财宝、秘境...世界上充满了未知和挑战，吸引了无数的人去追求。',1,1,-1,},
[2]={2,'角色们','ccbResources/common_ui/HXH_Cartoon/Cartoon2.jpg',9,50,1,3,122,3,0.3,'他们就是......角色',1,0,-1,},
[3]={3,'黑屏','ccbResources/common_ui/HXH_Cartoon/Cartoon3.jpg',4,0,3,1,50,1,0,'',2,0,-1,},
[4]={4,'小杰钓鱼','ccbResources/common_ui/HXH_Cartoon/Cartoon4.jpg',7,50,1,1,122,4,0.3,'小杰的父亲金是一个很有名的角色，但是在他很小的时候就离开了...',2,0,-1,},
[5]={5,'小杰看海','ccbResources/common_ui/HXH_Cartoon/Cartoon5.jpg',9,50,1,3,122,1,0.3,'同样梦想着成为角色的他，坚定的踏上了寻找金的漫漫旅途...',2,0,-1,},
[6]={6,'地区一','ccbResources/common_ui/HXH_Cartoon/area11.jpg',9,50,3,1,51,4,0.3,'表现出色的小杰、东尼欧和酷拉皮卡得到了船长的赏识',101,0,100002,},
[7]={7,'地区一','ccbResources/common_ui/HXH_Cartoon/area12.jpg',7,50,1,1,122,3,0.3,'热心的船长决定送他们到达距离考试地点最近的港口',101,0,-1,},
[8]={8,'地区一','ccbResources/common_ui/HXH_Cartoon/area13.jpg',9,50,1,3,122,4,0.3,'得知通过考验的三人兴奋不已，艰难而又令人向往的角色考试即将开始···',101,0,-1,},
[9]={9,'地区二','ccbResources/common_ui/HXH_Cartoon/area21.jpg',9,50,3,1,51,4,0.3,'顺利通过考试的三人决定乘坐飞行船前往奇犽家所在的枯枯戮山',102,0,100002,},
[10]={10,'地区二','ccbResources/common_ui/HXH_Cartoon/area22.jpg',7,50,1,1,122,3,0.3,'目送他们缓缓离开的考官们感慨万千',102,0,-1,},
[11]={11,'地区二','ccbResources/common_ui/HXH_Cartoon/area23.jpg',7,50,1,1,122,4,0.3,'他们知道小杰的冒险还没有结束',102,0,-1,},
[12]={12,'地区二','ccbResources/common_ui/HXH_Cartoon/area24.jpg',9,50,1,3,122,3,0.3,'真正的角色考试才刚刚开始···',102,0,-1,},
[13]={13,'地区三','ccbResources/common_ui/HXH_Cartoon/area31.jpg',9,50,3,1,51,4,0.3,'奇犽激动地向父亲讲述着与小杰一起经历的事',103,0,100002,},
[14]={14,'地区三','ccbResources/common_ui/HXH_Cartoon/area32.jpg',7,50,1,1,122,3,0.3,'被说服的席巴决定尊重奇犽的决定，同意他与小杰继续进行冒险',103,0,-1,},
[15]={15,'地区三','ccbResources/common_ui/HXH_Cartoon/area33.jpg',9,50,1,3,122,4,0.3,'奇犽也向父亲保证永远不会背叛自己的伙伴，新的冒险即将拉开帷幕···',103,0,-1,},
[16]={16,'地区四','ccbResources/common_ui/HXH_Cartoon/area41.jpg',9,50,3,1,51,4,0.3,'被封印念能力的花京院典明独自一人望向远处',104,0,100002,},
[17]={17,'地区四','ccbResources/common_ui/HXH_Cartoon/area42.jpg',9,50,1,3,122,3,0.3,'他知道在那个方向有能够帮助他恢复念力的人---除念师',104,0,-1,},
[18]={18,'地区五','ccbResources/common_ui/HXH_Cartoon/area51.jpg',9,50,3,1,51,4,0.3,'',105,0,100002,},
[19]={19,'地区五','ccbResources/common_ui/HXH_Cartoon/area52.jpg',7,50,1,1,122,3,0.3,'与凯特重逢后的小杰开始询问起有关金的事情',105,0,-1,},
[20]={20,'地区五','ccbResources/common_ui/HXH_Cartoon/area53.jpg',7,50,1,1,122,4,0.3,'凯特向他讲述了许多金的经历，并询问他是否想知道金的所在',105,0,-1,},
[21]={21,'地区五','ccbResources/common_ui/HXH_Cartoon/area54.jpg',9,50,1,3,122,3,0.3,'倔强的小杰还是决定靠自己，寻找金的旅途还没有结束···',105,0,-1,},
}
local tbl = CSV.tables.client_table_teach_cartoon
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		des=curTable[2],
		pic_path=curTable[3],
		pic_time=curTable[4],
		pic_speed=curTable[5],
		pic_opacity_time1=curTable[6],
		pic_opacity_time2=curTable[7],
		pic_opacity=curTable[8],
		pic_direction=curTable[9],
		text_delayTime=curTable[10],
		text_info=curTable[11],
		graph=curTable[12],
		pic_direction2=curTable[13],
		music=curTable[14],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
