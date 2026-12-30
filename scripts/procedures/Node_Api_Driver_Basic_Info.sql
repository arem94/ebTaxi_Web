Create proc [dbo].[Node_Api_Driver_Basic_Info]
(@driverCode int,@carCode int,@smartCode int,@versionCode int=0,@deviceId varchar(50) = null)
as
begin	
    declare @lineId int
	declare @closeTripEnable tinyint=0
	declare @workInStationEnable tinyint=0
	declare @shareTripEnable tinyint=0
	declare @activeLogin tinyint=0
	declare @companyCode int = 0
	declare @lineName varchar(200)
	declare @birthday varchar(10)

	select @birthday = bDate from  drivers where parNo = @smartCode

	select top 1   @lineId=KhatId from CarKhat 
	where CarId=@carCode and Khat2=@driverCode
	and len(isnull(ToDate,''))<>10
	order by FromDate desc
	if (isnull(@lineId,0)<>0 )
	begin
	  select @closeTripEnable=closeTripEnable,@workInStationEnable=workInStationEnable
	        ,@shareTripEnable=shareTripEnable,@activeLogin=activeLogin,@companyCode = companyCode,@lineName = khName
			from khat where KhCode=@lineId
	end 


		
	declare @shiftStatus int = -1
	set @shiftStatus = [dbo].[Node_isDriverShift](@driverCode,@smartCode,getDate())

	if(@shiftStatus=0)
	begin
		set @workInStationEnable = 0
	end

	declare @isFindActiveDriver int
	select @isFindActiveDriver=count(*) from  tblActiveDriver where DriverCode = @driverCode

	if isnull(@isFindActiveDriver,0)=0 
	begin
		INSERT INTO [dbo].[tblActiveDriver]
			([driverCode]
			,[smartCode]
			,[carCode]
			,[natCode]
			,[enterTime])
		VALUES
			(@driverCode
			,@smartCode
			,@carCode
			,null
			,getDATE())
	end
	else
	begin
		update [dbo].[tblActiveDriver] set [smartCode] = @smartCode ,[carCode] = @carCode,[natCode] = Null where driverCode= @driverCode
	end


	exec [dbo].[Node_Api_Core_ImamReza] @driverCode=@driverCode

	if(isnull(@versionCode,0) >= 235)
	begin
		
		select @activeLogin = case when count(*) > 0 then 1 else 0 end from  drvCar where Carcode = @carCode and DrvCode = @smartCode and deviceId = @deviceId  

		declare @lineCode int 
		select @lineCode = khatId  from  CarKhat where khat2 = @driverCode

		select @activeLogin = activeLogin from  Khat where khCode = @lineCode  and @activeLogin = 1
	end
	delete from driversAppVersion where driverCode = @driverCode
	insert into driversAppVersion (driverCode ,versionCode) values (@driverCode,@versionCode)

	DECLARE	@roomId int
	EXEC @roomId = dbo.Node_Api_Core_Chat_DriverSupport_Create  
		0,
		@driverCode,
		@companyCode,
		@smartCode,
		@lineId



	declare @rCode uniqueIdentifier 
	select @rCode = rCode  from tblChatRoom where rId=  @roomId

	declare @driverCarRequestSOS bit
	declare @driverTripAcceptLongClick bit
	declare @driverTripInPersonEnable bit
	declare @driverCanAutoAcceptEnable bit
	declare @showDriverTurnsEnable bit
	declare @currentTripShowEnable bit
	declare @showBalanceOnMain bit
	declare @performanceReportEnable bit
	declare @startForceAutoAccept int
	declare @endForceAutoAccept int
	declare @forceDriverAutoAccept int
	declare @accessibilityEnable bit = 0
	declare @betweenTwoRequestStIO int
	declare @fakeGpsEnable bit = 0
	select @driverCarRequestSOS = cast(isnull(driverCarRequestSOS,0) as bit)
	,@driverTripInPersonEnable = cast(isnull(driverTripInPersonEnable,0) as bit)
	,@driverTripAcceptLongClick = cast(isnull(driverTripAcceptLongClick,0) as bit)
	,@driverCanAutoAcceptEnable = cast(isnull(driverCanAutoAcceptEnable,0) as bit)
	,@forceDriverAutoAccept = cast(isnull(forceDriverAutoAccept,0) as bit)
	,@startForceAutoAccept = isnull(startForceAutoAccept,0)
	,@endForceAutoAccept = isnull(endForceAutoAccept,0)
	,@showDriverTurnsEnable = cast(isnull(showDriverTurnsEnable,0) as bit)
	,@currentTripShowEnable = cast(isnull(currentTripShowEnable,0) as bit)
	,@showBalanceOnMain = cast(isnull(balanceInMainPage,0) as bit)
	,@performanceReportEnable = cast(isnull(performanceReportEnable,0) as bit)
	,@accessibilityEnable = cast(isnull(accessibilityEnable,0) as bit)
	,@betweenTwoRequestStIO = isnull(betweenTwoRequestStIO,0) 
	,@fakeGpsEnable =cast(isnull(fakeGpsEnable,0) as bit)
	from Savabet 
	 
	declare @khatCode int 

	select @currentTripShowEnable = 0 from CarKhat where khat2 = @driverCode and khatId <> 600 and ToDate is null

	if(@forceDriverAutoAccept=1 and dbo.Node_TimeIsInBound(@startForceAutoAccept,@endForceAutoAccept) = 1)
	begin
		set @driverCanAutoAcceptEnable = 0
	end


	declare @ownerCode int = 0
	declare @forceShowAccessibility bit = 0

	select @ownerCode = drvCarAutoId from DrvCar
	where DrvCode = @smartCode
	and CarCode = @carCode 
	and Todate is null

	 select @forceShowAccessibility = cast (case when count(*) > 0 then 0 else 1 end as bit) from tblAccessibilityOwner
	 where ownerCode = @ownerCode

	select
	dbo.getCurrencyUnit()    as currencyUnit,
	dbo.getCurrencyExchangeRate() as exchangeRate, 
	@driverCode				 as driverCode,
	dbo.Node_GetDriverName(@driverCode)   as driverName,	
	isnull(Ph,0) ph,
    isnull(P2,0) p2,
    isnull(P3,0) p3,
	dbo.Node_DriverCode2CarMobile(@driverCode) as driverMobile,
	Khodro.Color as carColor,
	CarType.Tname as carType,
    isnull(Piran, 0) pIran,
	@ownerCode as ownerCode,
	@forceShowAccessibility as forceShowAccessibility,
	@accessibilityEnable as accessibilityEnable,
	'GOOGLE,OSM,NESHAN,MAPLIBRE' as mapTypes,
	'https://static.neshan.org/sdk/maplibre/styles/dark.json' as mapNightStyle,
	'https://static.neshan.org/sdk/maplibre/styles/light.json' as mapDayStyle,
	''						 as driverImage,
	'همکار گرامی درصورت خروج از صف در صورت ثبت مجدد در این ایستگاه به انتهای صف خواهید رفت در هر صورت تایید شود؟' as exitStationMsg,
	30						 as syncPeriod,
	dbo.Node_isDriverOnline(@driverCode) as isOnline,
    isnull(dbo.GetDriverCreditPrice(@driverCode,@carCode),0) as balance,
	4 as capacity,
	@birthday as drvBirthday,
	cast(isnull(@closeTripEnable,0) as bit) as closeTripEnable,
	cast(isnull(@workInStationEnable,0) as bit) as workInStationEnable,
	cast(isnull(@shareTripEnable,0) as bit) as shareTripEnable,
	cast(1-isnull(@activeLogin,0) as bit) as forceClose,
	@fakeGpsEnable as fakeGpsEnable,

	@driverTripAcceptLongClick as longClickAccept,
	@driverCarRequestSOS as reqSOSEnable,
	@driverTripInPersonEnable as tripInPersonEnable,
	@driverCanAutoAcceptEnable as autoAcceptEnable,
	@rCode as supportRoomCode,
	@lineName as lineName,
	@performanceReportEnable as performanceReportEnable,
	'F' as accessLevel,
	null as score,
	@betweenTwoRequestStIO as betweenTwoRequestStIO,
	'' as scoreSize,
	@showDriverTurnsEnable as showDriverTurnsEnable,
	@currentTripShowEnable as currentTripShowEnable,
	@showBalanceOnMain as showBalanceOnMain,
	cast((case when @driverCode in(select taxicode from FakeGpsAllow) then 0 else 1 end) as bit) as fakeGpsCheck
	from DrvCar left outer join Khodro on(Khodro.id=Carcode)
	left outer join CarType on Khodro.CType = CarType.TCode 
    where DrvCode=@smartCode and len(rtrim(isnull(DrvCar.ToDate,'')))<10
		and carCode is not null
	order by FromDate desc

end


