
local _ui ={
	"Award_Sign",
    "Activity_SpecialGetPower",
	"Activity_SpecialLevelUp",
--- "Activity_SpecialUpStar",
--	"Activity_SpecialWord",
--	"Activity_SpecialWonderland",
--	"Activity_SpecialSkyArena",
--	"Activity_SpecialWantedSeonde",
--  "Activity_SpecialBindingCellphone",
--  "Activity_SpecialShare",
}

function Activity_SpecialMain:Ctor( node )
end

function Activity_SpecialMain:Init()
	self.AdaptBoard:setScale(Device.scaleFactor)
    TipMgr:ShowResourcesInfo( self.NodeCurrency, self, {3,2,1})
    self:ReqSignList()
	self.focusCur=1
    UIOpenAndDown(self)
	self._rightUI = {}
	self:LoadAttrList()

	self._type_list = {}
	self:SetInfo() 

end

function Activity_SpecialMain:SetInfo()
	self:SetList()
	self:SetInfoTypeTips()
	self:SetSelectType()

end

function Activity_SpecialMain:InitUI( index )
	self:DeleteSubWin("Start"..index)
	local item = self:AddSubWin(_ui[index], "Start"..index, self.SpriteNodeAdd)
	item:SetFather(self)
	item:SetInfo()
	return item
end

function Activity_SpecialMain:SetSelectType()    

	for k,v in pairs(self._type_list) do
		v:SetSelects(k==self.focusCur)
	end
end

function Activity_SpecialMain:LoadAttrList()

	if self._rightUI[self.focusCur] == nil then
		self._rightUI[self.focusCur] = self:InitUI( self.focusCur )    
	end

	for k, v in pairs(self._rightUI) do
		v:SetSelect(k == self.focusCur)
	end
end

function Activity_SpecialMain:SetList()
	local max=0 
	local list={}
	if not Device.isReviewSwitch then
		list=table.deepcopy(_ui)
	    if Player.baseInfo.bind_phone ~= EBindPhone.BIND_PHONE_NOT_BIND or Player.isBindphone == false or cnn:UnShowBindPhone() then
	        list[8] = 0
	    end
        if not Player.isShare then
            list[9] = 0
        end
	else
		table.insert(list,_ui[1])
	end

	-- table.sort(list)

	self.TableViewType:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.TableViewType:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN) 

	for k, v in pairs(list) do
		if v ~= 0 then
			local item = self.TableViewType:addItem("Activity_SpecialMainItem")
			item:SetFather(self)
			item:SetInfo(k)
			table.insert(self._type_list, item)
		end        
	end
end

function Activity_SpecialMain:SetInfoTypeTips()

	local function _set_tip()
		for k, v in pairs(self._type_list) do
			v:SetInfoTips()
		end
	end

	_set_tip()
	self:SetTimmer(_set_tip, 0.99)
end


function Activity_SpecialMain:SetTip()
	self.focusCur=index
	self:LoadAttrList()
	Tips.tips_useTime_set( index ) 
end

function Activity_SpecialMain:SetSelect(index)
	self.focusCur=index
	self:LoadAttrList()
	Tips.tips_useTime_set( index ) 
end

function Activity_SpecialMain:ButtonClose_CallBack()
	UICloseAndUp(self)
end


function Activity_SpecialMain:ReqSignList()
    
    local req = ExecutePro:CreateMessage(SignListReqBody)
    ExecutePro:RegListener(self, self.ReqSignList_Visit, SignListRespBody)
    ExecutePro:ExecuteReq(req, SignListReqBody)
end

function Activity_SpecialMain:ReqSignList_Visit( msg, result )
    
    if result == EC.SUCCESS then
        Player.signItemInfo = msg.items
        if self._rightUI ~= nil and self._rightUI[1] ~= nil then
            self._rightUI[1]:SetInfo()
        end
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end   
end
