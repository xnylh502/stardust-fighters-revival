require "scripts/stage/StageScene"

-- ============================================================
-- XCDS OFFLINE SERVER PATCH: Skip dead AoneSDK, connect local server
-- ============================================================

StageSceneLogin = class("StageSceneLogin", StageScene)

local SERVER_IP = "127.0.0.1" -- 改为你的私服公网/局域网 IP；Release 预编译包已指向测试云服
local SERVER_PORT = "9000"

function StageSceneLogin:Ctor()
    StageScene.Ctor(self)
    self:InitScene()
    Gmgr.bInSceneFight = false
    Player.bHeart = false
    Gmgr:setLayerId(TableEnumLayerId.LAYER_LOGIN)
end

function StageSceneLogin:TryInitSdkAgain()
    cclog("[XCDS] TryInitSdkAgain skipped (offline mode)")
end

local function connectLocalServer()
    cclog("[XCDS] Connecting local offline server " .. SERVER_IP .. ":" .. SERVER_PORT)

    Device.bSDKInitFailed = false
    Device.bSDKNetFailed = false
    Device.isLogined = true
    Device.user_id = 10001
    Device.user_name = "local"
    Device.sessionId = 1
    Device.mail = "local@xcds"
    Device.password = ""
    Device.deviceInfo = {
        device_id = "xcds-offline",
        locale = "zh_CN",
        language = "ch",
        model = "MEmu",
        os = "android",
        imei = "000000000000000",
        ip = SERVER_IP,
        mac = "00:00:00:00:00:00",
        idfa = "",
        networkType = "wifi",
    }
    Device.appInfo = {
        app_id = 2092,
        app_lang = "ch",
        channel = "local",
        major_version = 1,
        minor_version = 0,
        revision_version = 0,
        ext = "",
    }
    Device.gameserver = {
        ID = "1",
        ShowID = "1",
        Name = "星尘云服",
        IsRecommend = "1",
        ServerIP = SERVER_IP,
        ServerPort = SERVER_PORT,
        Status = "0",
    }
    Device.gameserverMap = { Device.gameserver }
    Player.roleShortInfo = { ID = 10001, OwnerGroupID = "1", Name = "空条承太郎", Level = 20 }
    Player.roleShortInfoMap = { Player.roleShortInfo }
    Gmgr.bLoginByName = true

    -- Log all Lua errors cleanly to logcat so we can diagnose any edge case immediately
    local orig_tb = __G__TRACKBACK__
    __G__TRACKBACK__ = function(msg)
        local tb = debug.traceback("", 2)
        cclog("[XCDS_LUA_ERR] " .. tostring(msg) .. "\n" .. tostring(tb))
        if orig_tb then pcall(orig_tb, msg) end
    end

    LoginProtocol:LoginByName("tester")
end

local _loginTimer = 0
local _retryCount = 0

function StageSceneLogin:Init(...)
    cclog("[XCDS] StageSceneLogin:Init")
    _loginTimer = 0
    _retryCount = 0
    local ok, err = xpcall(connectLocalServer, function(e)
        return tostring(e) .. "\n" .. debug.traceback()
    end)
    if not ok then
        cclog("[XCDS] StageSceneLogin:Init ERROR: " .. tostring(err))
    end
end

function StageSceneLogin:Update(dt)
    _loginTimer = _loginTimer + (dt or 0.03)
    if _loginTimer >= 6.0 and _retryCount < 5 then
        _loginTimer = 0
        _retryCount = _retryCount + 1
        cclog("[XCDS] Auto-retry LoginByName #" .. tostring(_retryCount))
        pcall(connectLocalServer)
    end
end
function StageSceneLogin:OnTouchDown(touchs, event) end
function StageSceneLogin:OnTouchMove(touchs, event) end
function StageSceneLogin:OnTouchUp(touchs, event) end
