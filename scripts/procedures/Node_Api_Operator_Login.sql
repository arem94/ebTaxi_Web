Create proc [dbo].[Node_Api_Operator_Login]
    @username varchar(50)='',
    @password varchar(50)='',
    @appVersion int =0,
    @packageName nvarchar(200) = null,
	@isUsedVPN bit = 0,
	@deviceId varchar(100) = null
AS
BEGIN
	--[username] = (((user02-1384)/63)-13)/2 
	--[password] = dbo.Node_Encrypt((((user03 /14)-352)/17)/2)


    declare @idcalc int
    declare @passcalc int
    declare @codeUser int
    declare @nameUser varchar(50)
    declare @str varchar(max)
    declare @voipPath varchar(300)
    declare @queNumbers varchar(50)
    declare @voipApiPath varchar(300)
    declare @showRecentCall tinyint
    declare @priceToCustomer int
    declare @operatorAppStPriorityChange tinyint
    declare @operatorAppChangePrice tinyint
	declare @updateAvalable int = 0
	declare @forceUpdate int = 0
	declare @updateUrl varchar(500) =''
	declare @checkDeviceId smallint = 0
	declare @canEditOriginStWithCode int = 0
	declare @supportEnable int = 0

    select @voipApiPath=isnull(voipApiPath,'')
	,@voipPath=case when @isUsedVPN = 1 then isnull(voipPathLocal,'') else isnull(voipPath,'') end
	,@queNumbers=isnull(queNumbers,''), @priceToCustomer=isnull(priceToCustomer,0)
	,@operatorAppStPriorityChange=isnull(operatorAppStPriorityChange,0)
	,@showRecentCall=isnull(operatorShowRecentCall,0),
	@updateAvalable = isnull(opAppLastVersion,10),
	@forceUpdate = isnull(opAppLastActiveVersion,10),
	@updateUrl = isnull(opAppDownloadLink,''),
	@canEditOriginStWithCode = isnull(canEditOriginStWithCode,0),
	@supportEnable = isnull(supportEnable,0),

    @checkDeviceId = isnull(opAppCheckDeviceId,0)
	from Savabet

	begin try 
	    set @idcalc=@username
		set @passcalc=@password

		set @idcalc=((@idcalc*2)+13)*63 +1384
		set @passcalc=((@passcalc+@passcalc)*17+352)*14
	end try
	begin catch

	
	end catch
	if(@appVersion<@updateAvalable)
	 set @updateAvalable = 1
	 
	if(@appVersion<@forceUpdate)
	 set @forceUpdate = 1
	
	declare @findDeviceId varchar(20)
	select @findDeviceId = deviceId
	from ManageTaxi.dbo.users
    Where (User02=@idcalc
    and User03=@passcalc)
	or (UPPER(username) = UPPER(@username)
	and dbo.Node_Decrypt([password]) like @password )


	declare @allowLogin	 int = 1
	if(@checkDeviceId=1 and rtrim(ltrim(@deviceId)) <> rtrim(ltrim(@findDeviceId)))
	begin
		set @allowLogin = 0
		select 0 as status,'کاربر غیر مجاز میباشد' as msg
	end
	else
	begin
		select
		1 as status,
        isnull(user01,0)  userCode,
		isnull(user01,0)  opCode,
		mandatoryQue,
		unauthorizedQue,
        isnull(User04,'') opName,
        isnull(userSip,-1) userSip,
        ltrim(rtrim(isnull(passSip,-1))) passSip,
        @voipPath as voipPath,
        @queNumbers as queNumbers,
        (case when @priceToCustomer=2 then 1 else 0 end) as forceCalcPrice,
        @operatorAppStPriorityChange as operatorAppStPriorityChangeEnable,
        @updateAvalable as updateAvalable,
        @forceUpdate as forceUpdate,
        @updateUrl as updatePath,
        @showRecentCall as showRecentCall,
		@canEditOriginStWithCode as enableEditOriginStCode,
		isnull(enableSupport, @supportEnable) as enableSupport,
        1 as enableBalance,
		1 as autoStEnable,
		0 as forceSelectCarType,
		1 as complaintAccess,
		cast(enableTrackingFeedback as int) as enableFeedbackSupport,
		0 as addDescriptionEnable,
		--case when @username = 'developer' or @username = 1000 then 1 else 0 end  as enableReserve,
		1  as enableReserve,
		case when @username = '2174' then 'MAPLIBRE' else 'NESHAN' end as mapType,
		'https://static.neshan.org/sdk/maplibre/styles/light.json' as mapDayStyle,
        isnull(enableOeratorChangeSt,0) as enableChangeSt,
        isnull(enableOeratordispatch,0)as enableDispatch,
        isnull(enableSendServiceToTaxi,0)as enableSendServiceToTaxi,
        isnull(enableDirectCall,0)as enableDirectCall,
        isnull(enableListenCall,0)as enableListenCall,
		0 as showCallQueue,
        isnull(enableViewStations,0)as enableViewStations,
	    60 as sipRefreshRegisterPreiod

		from ManageTaxi.dbo.users
		Where (User02=@idcalc
			and User03=@passcalc)
			or (UPPER(username) = UPPER(@username)
			and dbo.Node_Decrypt([password]) like @password )
	end
	
END