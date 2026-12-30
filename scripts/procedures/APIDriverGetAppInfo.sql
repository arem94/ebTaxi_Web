create  procedure [dbo].[APIDriverGetAppInfo](@version int,@appType varchar,@imei varchar(25), @token varchar(50)='',@befrestToken varchar(300),@driverCode int)--app type is android or ios*
as
    declare @UpdateAvailable tinyint
    declare @ForceUpdate tinyint
	declare @callCenter int
	declare @IsTaxiMeter tinyint
	declare @isRegister int
	declare @isActive int
    declare @ServiceId int
	declare @pugTime tinyint
	declare @updateUrl varchar(500)
    declare @gpsTime  int
	declare @SafeCall tinyint
	declare @IsShowPriceFreeService tinyint
	declare @IsShowPrice tinyint
	declare @isCompletedDocument tinyint = 0
	declare @MaxCharge numeric(18,0)
	declare @MinCharge numeric(18,0)
	declare @TaximeterShow tinyint

	declare @ChargeLimit numeric(18,0)
	declare @callFromApp varchar(500)
	declare @TaximeterApp varchar(500)
	declare @CallAppUrl varchar(500)
	declare @TaximeterUrl varchar(500)

	declare @CarCode int
	declare @SmartCode int 
	declare @driverName varChar(100) 
    declare @ListIp varchar(1000)
	declare @onlinePay tinyint
	declare @currentVersion int
	declare @updateVersion int
	declare @showOrigin tinyint
	declare @showDestination tinyint
	declare @uid int

	 declare @instagramId	varchar(500)
	 declare @telegramId	varchar(500)
	 declare @AvaProjectId	int
	 declare @AvaMobileKey	nvarchar(500)
	 declare @befToken	varchar(500)
	 declare @isMockLocation int

	declare  @sipUser int
    declare  @sipAddress varchar(150)
	declare  @sipPass varchar(30)
	declare @paymentPrice1 numeric(18,0)
	declare @paymentPrice2 numeric(18,0)
	declare @paymentPrice3 numeric(18,0)
	declare @paymentUrl varchar(500)
	declare  @isOpVoiceEnable int
    declare @pushServerUrl varchar(300)
	 declare @tripCancelable int
	 declare @balanceInMainPage int
	 declare @sipIsActive int
	 declare @CustTripCount tinyint
	 declare @changeVoiceEnable tinyint
	 declare @supportNumber varchar(15)
	 declare @gpsAccuracy int
	 declare @changeTripStation tinyint
	 declare @isDocumentsEnable tinyint
	 declare @requireDestAddr tinyint


 set @callFromApp=''
 set @TaximeterShow=dbo.GetShowTaximetr()   	
 set @MaxCharge=dbo.GetMaximumCharge()   	
 set @MinCharge=dbo.GetMinimumCharge()   	
 set @ForceUpdate=0
 set  @UpdateAvailable=0

 set @callCenter = dbo.getBisimLine()
 set @isRegister=0
 set @isActive=0
 set @serviceId=0
 set @pugTime=0
 set @IsTaxiMeter=dbo.GetIsTaxiMetr()
 set @gpsTime=30
 set @SafeCall=dbo.GetisSafeCall()
 set @IsShowPriceFreeService=dbo.getIsShowPriceFreeService()
 set @IsShowPrice=dbo.getIsShowPrice()
 
 select @callFromApp=isnull(callFromApp,''),
        @CallAppUrl=isnull(callAppUrl,''),
		@updateVersion=isnull(updateVersionDriver,0),
		@updateUrl=ISNULL(driverAppUrl,'') ,
		@onlinePay =isnull(onlinepay,0),
		@currentVersion = isnull(versionDriver,0),
		@showOrigin=isnull(showOrigin,1),
		@showDestination=isnull(showDestination,1),
		@instagramId = IdInstaDriver,
		@telegramId = IdTelDriver,
		@befToken = isnull(driverApiKey,0) ,
		@uid = isnull(driverUID,0) ,
		@AvaProjectId= isnull(AvaProjectId,'') ,
		@AvaMobileKey= isnull(AvaMobileKey,''), 
	    @sipAddress =isnull(sipAddress,''), 
	    @sipPass =isnull(sipPass ,''), 
		@paymentPrice1 = isnull(paymentPrice1,0) ,
		@paymentPrice2 = isnull(paymentPrice2,0) ,
		@paymentPrice3 = isnull(paymentPrice3,0) ,
		@paymentUrl = isnull(paymentUrlDriver,0) ,
	    @isOpVoiceEnable = isnull(isOpVoiceEnable,''),
	    @pushServerUrl = isnull(pushServerUrl,'http://efspco.ir:6060'),
		@tripCancelable = isnull(tripCancelable,0),
		@balanceInMainPage=isnull(balanceInMainPage,0),
		@sipIsActive=isnull(sipIsActive,0),
		@CustTripCount=isnull(CustTripCount,0),
		@changeVoiceEnable=isnull(changeVoiceEnable,0),
		@supportNumber=isnull(supportNumber,''),
		@gpsAccuracy=isnull(gpsAccuracy,1000),
		@changeTripStation=isnull(changeTripStation,0),
		@isDocumentsEnable=isnull(isDocumentsEnable,0),
		@requireDestAddr=isnull(requireDestAddr,0)
        from savabet

 if @version<@currentVersion 
 begin
    set  @UpdateAvailable=1
	if @updateVersion>@version
	   set @ForceUpdate=1
 end
 --  if @driverCode = 900
  begin
 if @version<38
 begin
    set  @UpdateAvailable=1
	if @updateVersion>@version
	   set @ForceUpdate=1
 end
 end

 set @TaximeterApp = 'ir.mmostafaei.taximeter1880'
 set @TaximeterUrl = ''
 set @listIp =
 
 isnull(( select ip,isnull(loadBalancing,100) loadBalancing from (
				select * from ( select ip1 as ip ,percentip1 as loadBalancing from savabet
				union all
				select ip2 as ip ,percentip2 as loadBalancing from savabet
				union all
				select ip3 as ip ,percentip3 as loadBalancing from savabet
		
			) n
 where (not ip is null) and (ltrim(rtrim(ip)) <> '')
  )t for json path),'[]')
 
 
  

 set @ChargeLimit = 10000

 select @CarCode=khodro.id,
		@SmartCode=ParNo,
		@driverName=isnull(drivers.Name,'')+' '+isnull(drivers.Family,''),
		@sipUser=isnull(CarKhat.sipCode,0)
	 from khodro 
     left outer join CarKhat on(CarId=Id)
     left outer join DrvCar on(Carcode=Id)
     left outer join Drivers on(ParNo=DrvCode)
 where 
 imei=@imei 
 and  @driverCode = khat2  
 --***alborzi and ((CarKhat.ToDate is null) or (CarKhat.ToDate='13  /  /  ')) 
 and ((DrvCar.ToDate is null) or (DrvCar.ToDate='1   /  /  ')) 
 and DrvCar.IsActive=1 and type=1

 if isnull(@CarCode,0)>0
   set  @isRegister=1
	 
 
 select top 1 @serviceId=isnull(contid,0), @pugTime=(case WHEN PUGDate is null then 0 else 1 end) 
 from contactstemp where status=1 and taxicode=@driverCode and isnull(finished,0)=0  and KhodroCode=dbo.GetLastKhodId(@driverCode)
 order by contid desc
 
 if @CarCode>0
 select @isActive=COUNT(*) 
 from EXDriver 
 where ExDate=dbo.FN_MiladiToShamsi(GETDATE()) and DrCode=@driverCode  and EndTime is null
 
  if @isActive>0
    set @isActive=1

	 declare @isNight tinyint
    select @isNight = dbo.isNightTime()

  declare @increasePersent float
  set @increasePersent = (case WHEN @isNight=0 THEN 1 else 1.2 end)
   set @isCompletedDocument = dbo.Node_IsCompletedAllDocuments(@carCode,@driverCode,@smartCode)


   delete from driversAppVersion where driverCode = @driverCode
   insert into driversAppVersion  
   (driverCode,versionCode)
   values
   (@driverCode , @version)

  select isnull((
  
  select  top 1
  @UpdateAvailable	 as  UpdateAvailable,
  @ForceUpdate		 as  ForceUpdate,
  @callCenter		 as  callCenter,
  @IsTaxiMeter       as  baseOnTaxiMeter,
  @isRegister        as  isRegister,
  @isActive   as  isActive,
  @updateUrl         as  updateUrl,
  @gpsTime           as  gpsTime,

  isnull((select * from CloseApp where isnull(forDrivers,0)=1  for json path),'[]') as closeApp,
  @SafeCall          as  safeCall,
  @IsShowPriceFreeService as IsShowPriceFreeService,
  @IsShowPrice as IsShowPrice,
  @token           as token,
 --- @TaximeterShow   as taxiMeterShowing,
  0   as taxiMeterShowing,
  @TaximeterApp    as taxiMeterApp,
  @TaximeterUrl    as taximeterUrl,
  @MaxCharge       as maxCharge,
  @MinCharge       as minCharge,
  @ChargeLimit     as chargeLimit,
  @callFromApp     as phoneFrom,
  @CallAppUrl      as phoneAppUrl,
  @CarCode		   as carCode, 
  @SmartCode       as smartCode,  
  @driverCode	   as driverCode,
  @driverName       as driverName,
  @befToken    as befrestToken  ,
  isnull((select id,type from CancelType	 for json path ),'[]' )as cancelType,
  @listIp          as listIp ,
  @onlinePay      as onlinePay,
  @showDestination as showDestination,
  @showOrigin   as showOrigin,
  @serviceId as serviceId,
  isnull(@pugTime,0) as isPUG,
  isnull(@instagramId ,'')      as  instagramId,
  isnull(@telegramId,'')        as  telegramId,
   @uid as befUID,
  isnull(@AvaProjectId,'') AvaProjectId,
  isnull(@AvaMobileKey,'') AvaMobileKey,
  @pushServerUrl as avaAddress,
--  'http://arak.efspco.ir:6060' as  avaAddress,
 -- 'http://efspco.ir:6060' as AvaAddress,
  0 as useBefrest,
  5 as locationThreshold,
  0 as mapMode, -- 0 oogle  1 neshan  2 liteMode
  (case when @driverCode in(select taxicode from FakeGpsAllow) then 0 else 1 end) as checkFakeGps,
  JSON_QUERY(dbo.GetTaximeterParams()) as taxiMeterParams,
  'راننده گرامي استفاده از ماسک در طول سفر الزامي است' as messageContent,
  'هشدار' as messageTitle ,
  '' as messageLink ,
  'https://static.toiimg.com/thumb/msid-75833134,imgsize-175218,width-800,height-600,resizemode-75/75833134.jpg' as messageImage,
  0 as haveMessage,
  @sipUser as sipUser,
  @sipAddress as sipAddress,
  @sipPass as sipPass,
  @sipIsActive as sipIsActive,
  @paymentPrice1 as paymentPrice1,
  @paymentPrice2 as paymentPrice2,
  @paymentPrice3 as paymentPrice3,
  @paymentUrl as paymentUrl,
  @isOpVoiceEnable as isOpVoiceEnable,
  @tripCancelable as tripCancelable,
  @balanceInMainPage as balanceInMainPage,
  @CustTripCount as CustTripCount,
  @changeVoiceEnable as changeVoiceEnable,
  @supportNumber as supportNumber,
  @gpsAccuracy as gpsAccuracy,
  dbo.getCurrencyUnit() as currencyUnit,
  dbo.getCurrencyExchangeRate() as exchangeRate, 
  isnull(@isCompletedDocument,1)	as isCompletedDocument,
  @changeTripStation as changeTripStation,
  @isDocumentsEnable as isDocumentsEnable,
  @requireDestAddr as requireDestAddr,
  0 as oneClickAccept 
   for json path , WITHOUT_ARRAY_WRAPPER ),'{}') 



