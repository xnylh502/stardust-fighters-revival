CSV.tables.client_table_boss_information={
[1010]={1010,'吕布','ccbResources/battle_ui/BossInformation/Name_lvbu.png',11,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_lvbu.png',},
[1020]={1020,'司马懿','ccbResources/battle_ui/BossInformation/Name_simayi.png',12,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_simayi.png',},
[1030]={1030,'黄忠','ccbResources/battle_ui/BossInformation/Name_huangzhong.png',18,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_huangzhong.png',},
[1040]={1040,'小乔','ccbResources/battle_ui/BossInformation/Name_xiaoqiao.png',9,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_xiaoqiao.png',},
[1050]={1050,'张角','ccbResources/battle_ui/BossInformation/Name_zhangjiao.png',22,'ccbResources/battle_ui/BossInformation/ZizhiS.png','ccbResources/battle_ui/BossInformation/Detail_zhangjiao.png',},
[1060]={1060,'袁绍','ccbResources/battle_ui/BossInformation/Name_yuanshao.png',23,'ccbResources/battle_ui/BossInformation/ZizhiS.png','ccbResources/battle_ui/BossInformation/Detail_yuanshao.png',},
[1070]={1070,'诸葛亮','ccbResources/battle_ui/BossInformation/Name_zhugeliang.png',2,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_zhugeliang.png',},
[1080]={1080,'孙尚香','ccbResources/battle_ui/BossInformation/Name_sunshangxiang.png',15,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_sunshangxiang.png',},
[1090]={1090,'关羽','ccbResources/battle_ui/BossInformation/Name_guanyu.png',17,'ccbResources/battle_ui/BossInformation/ZizhiS.png','ccbResources/battle_ui/BossInformation/Detail_guanyu.png',},
[1100]={1100,'周瑜','ccbResources/battle_ui/BossInformation/Name_zhouyu.png',13,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_zhouyu.png',},
[1110]={1110,'张飞','ccbResources/battle_ui/BossInformation/Name_zhangfei.png',14,'ccbResources/battle_ui/BossInformation/ZizhiA.png','ccbResources/battle_ui/BossInformation/Detail_zhangfei.png',},
[1120]={1120,'孙权','ccbResources/battle_ui/BossInformation/Name_sunquan.png',19,'ccbResources/battle_ui/BossInformation/ZizhiS.png','ccbResources/battle_ui/BossInformation/Detail_sunquan.png',},
}
local tbl = CSV.tables.client_table_boss_information
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		information_id=curTable[1],
		boss_name=curTable[2],
		boss_name_path=curTable[3],
		boss_mapRoleId=curTable[4],
		boss_aptitude=curTable[5],
		boss_des=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
