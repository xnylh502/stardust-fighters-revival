CSV.tables.table_teach={
[1]={1,9001,'主城','副本','第二关副本开启',-1,},
[2]={2,9002,'主城','副本','第三关副本开启',-1,},
[3]={3,9003,'主城','副本','第四关副本开启',-1,},
[4]={4,9004,'主城','副本','第五关副本开启',-1,},
[5]={5,4003,'战斗','攻打副本','1-3快速战斗','Gmgr:getLayerId() == TableEnumLayerId.LAYER_FIGHT and nodeID == 100002',},
[6]={6,8005,'主城','功能开启','召唤恰卡，伙伴介绍','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.goodsMap[40008].count >= gnrdb.Table(10008).soul_count',},
[7]={7,9005,'主城','副本','第六关副本开启',-1,},
[8]={8,8014,'主城','功能开启','猎人觉醒',-1,},
[9]={9,9006,'主城','副本','第七关副本开启',-1,},
[10]={10,8023,'主城','上阵','攻打2-1，上阵半藏',-1,},
[11]={11,4004,'战斗','攻打副本','25级引导3倍速','Gmgr:getLayerId() == TableEnumLayerId.LAYER_FIGHT and getSpeedMaxIndex( Player.baseInfo.level ) == 3',},
[12]={12,9007,'主城','副本','第八关副本开启',-1,},
[13]={13,9008,'主城','副本','第九关副本开启',-1,},
[14]={14,9009,'主城','副本','第十关副本开启',-1,},
[15]={15,3001,'主城','副本','进入游戏，招募史比特瓦根','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID == 100001 and insdb.CheckAvailable(100001)',},
[16]={16,3002,'主城','副本','上阵少年乔纳森、史比特瓦根，引导开战','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID == 100001 and insdb.CheckAvailable(100002)',},
[17]={17,4002,'战斗','攻打副本','1-1战斗，介绍技能，连击，连击数，援护','Gmgr:getLayerId() == TableEnumLayerId.LAYER_FIGHT and nodeID == 100001',},
[18]={18,3003,'主城','副本','攻打1-2','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID == 100002 and insdb.CheckAvailable(100002)',},
[19]={19,3005,'主城','副本','通关1-2，少年乔纳森，安装羁绊卡1','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100003 and insdb.CheckAvailable(100003)',},
[20]={20,3013,'主城','副本','通关1-4，少年乔纳森，进阶','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100005 and insdb.CheckAvailable(100005)',},
[21]={21,3017,'主城','副本','通关1-4，少年乔纳森，技能教学','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and lvdb.FunOpenTo(lvdb.FUNC.SKILL) and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100005',},
[22]={22,3007,'主城','副本','通关1-6，少年乔纳森，吃经验道具','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100007 and insdb.CheckAvailable(100007)',},
[23]={23,8006,'卡片教学','功能开启','通关2-6，安装「过去」位置的塔罗牌','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100014 and insdb.CheckAvailable(100013)',},
[24]={24,8007,'挑战副本教学','打赢副本','通关2-7，教学挑战副本','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100015 and insdb.CheckAvailable(100014) and not Player.isJumpToInstance',},
[25]={25,3014,'主城','副本','通关1-7，领取副本宝箱，东尼欧·托拉萨迪碎片','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100008 and insdb.CheckAvailable(100007)',},
[26]={26,2005,'主城','条件达成（物品、成就等）','猎人碎片满20个，引导升星','Gmgr:getLayerId() == TableEnumLayerId.LAYER_CITY and Player.curInstances[EInstanceType.NORMAL].maxMobID >= 100010 and insdb.CheckAvailable(100009)',},
}
local tbl = CSV.tables.table_teach
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		part=curTable[2],
		scene=curTable[3],
		typeLua=curTable[4],
		des=curTable[5],
		condition=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
