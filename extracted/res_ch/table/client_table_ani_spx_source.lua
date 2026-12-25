CSV.tables.client_table_ani_spx_source={
[18]={18,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'击杀特效',1,},
[19]={19,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'蓄力特效',2,},
[73]={73,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'复活时的死亡特效',3,},
[81]={81,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'战斗开始特效',4,},
[119]={119,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'战斗遇怪boss详细信息界面',5,},
[171]={171,'ui_tongyong_kongbai','【战斗】无','ccbResources/ani_fight/ui_tongyong_kongbai.ExportJson',1,'战斗天赋特效',6,},
[1000]={1000,'buff_hudun','【buff】buff通用护盾动画','ccbResources/ani_fight/buff_hudun.ExportJson',1,'',7,},
[1001]={1001,'buff_kongzhi','【buff】buff控制类动画','ccbResources/ani_fight/buff_kongzhi.ExportJson',1,'',8,},
[1002]={1002,'buff_tongyong','【buff】buff通用动画','ccbResources/ani_fight/buff_tongyong.ExportJson',1,'',9,},
[1003]={1003,'JJ_Battle_eff','【战斗】援护','ccbResources/ani_fight/JJ_Battle_eff.ExportJson',1,'',10,},
[1004]={1004,'ui_zhandou_02_eff','【界面】按钮激活','ccbResources/ani_fight/ui_zhandou_02_eff.ExportJson',1,'战斗中技能按钮的动画效果',11,},
[1005]={1005,'ui_zhandou_zhandoukaishi','【界面】战斗开始','ccbResources/ani_fight/ui_zhandou_zhandoukaishi.ExportJson',1,'战斗开始特效',12,},
[1006]={1006,'zd_xuli','【战斗】蓄力光效','ccbResources/ani_fight/zd_xuli.ExportJson',1,'战斗技能释放蓄力动画',13,},
[1007]={1007,'buff_baozha','【buff】炸弹爆炸|自爆等效果','ccbResources/ani_fight/buff_baozha.ExportJson',1,'',14,},
[1008]={1008,'zd_jisha','【战斗】击杀动画','ccbResources/ani_fight/zd_jisha.ExportJson',1,'0号动画放在角色层后面，1号动画放在角色和特效层前面',15,},
[1009]={1009,'buff_fuhuo','【buff】复活动画','ccbResources/ani_fight/buff_fuhuo.ExportJson',1,'复活动画',16,},
[1010]={1010,'zd_shijiandaole','【战斗】时间到了','ccbResources/ani_fight/zd_shijiandaole.ExportJson',1,'复活动画',17,},
[1011]={1011,'zd_tuoguan_eff','【战斗】托管','ccbResources/ani_fight/zd_tuoguan_eff.ExportJson',1,'托管动画',18,},
[1012]={1012,'tianfu_zibao','【天赋】自爆动画','ccbResources/ani_fight/tianfu_zibao.ExportJson',1,'自爆动画',19,},
[1013]={1013,'zd_jineng_wenzi','【战斗】技能名字','ccbResources/ani_fight/zd_jineng_wenzi.ExportJson',1,'战斗文字动画',20,},
}
local tbl = CSV.tables.client_table_ani_spx_source
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		des=curTable[3],
		json=curTable[4],
		number=curTable[5],
		extra=curTable[6],
		order=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
