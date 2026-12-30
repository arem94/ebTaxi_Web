Create   proc [dbo].[SetMab]
@taxiCode int
,@price numeric(18,0)
,@Imei varchar(20)
,@serId int
,@distance int,
@stopTime int,
@duration int,
@path varchar(max),
@startDate char(10),
@startTime char(8)

,@movingPrice numeric(18,0)=0
,@stoppingPrice numeric(18,0)=0
,@firstPrice numeric(18,0)=0
,@firstKM int=0
,@incomePrice numeric(18,0)=0
,@minPrice numeric(18, 0) NULL,
@increasePersent numeric(18, 0) NULL,
@pricePerMovingMin numeric(18, 0) NULL,
@freeDistance int NULL,
@freeStopTime int NULL,
@freeMoveTime int NULL,
@firstPricePerKM numeric(18, 0) NULL,
@pricePerKM numeric(18, 0) NULL

,@movingTime int
,@distancePrice numeric(18, 0) NULL
,@stopPricePerMin numeric(18,0)=0
,@firstLat numeric(18,6)=0
,@firstLng numeric(18,6)=0
,@lastLat numeric(18,6)=0
,@lastLng numeric(18,6)=0 
,@neshanDistance int = 0
,@destAddress varchar(100) = ''
,@Res int OUTPUT
AS
BEGIN

  declare @maghsad varchar(70)   
  declare @imeicust varchar(20)  
  declare @endprice numeric(18,0) 
  declare @nameDriver varchar(100)
  declare @EschCode int
  declare @PerDiscount tinyint
  declare @MaxDiscount numeric(18, 0)
  declare @userid int
  declare @paytype int 
  declare @price1 numeric(18,0) 
  declare @extraFare numeric(18,0)
  declare @enableChangePrice tinyint
  declare @enableChangePriceInt tinyint
  declare @IsInternetService int
  declare @chnegPriceInvalid tinyint=0
  declare @mabDef numeric(18,0)

  declare @Tolat float
  declare @ToLon float

  select @Tolat=LatFloat,@ToLon=LonFloat from Lastlatlon where taxicod=@taxiCode

  select @enableChangePrice=isnull(enableChangePrice,0),@enableChangePriceInt=isnull(enableChangePriceInt,0)
  from savabet


  select @paytype=paytype,@userid=isnull(userid,0),@EschCode=eshcode,@extraFare=isnull(extraFare,0),@mabDef=isnull(mabdef,0),@maghsad=isnull(maghsad,'')
  from Contacts where ContId=@serId



  set @IsInternetService=@userid

  if (ISNULL(@IsInternetService,0)=0)
  begin
    set @IsInternetService=1
  end
  else
  begin
    set @IsInternetService=0
  end 

  if (isnull(@mabdef,0)<>0) and (@mabDef<>@price)
  begin
	if (@IsInternetService=1 and @enableChangePriceInt=0)
	or (@IsInternetService=0 and @enableChangePrice=0) 
	begin
	  set @chnegPriceInvalid=1
	end
  end



  set @endprice=@price  
  --if @endprice>200000
  --  set @endprice=@endprice/10
    
  set @Res=-1
  if ((@endprice>=dbo.GetMinimumPriceService(@serId)) and (@chnegPriceInvalid=0) )--or(dbo.GetEnableChangePriceStatus(@serId)=0))
  begin
    delete from travelRoute where serviceId=@serId
    insert into travelRoute(serviceId,
    [path],
	duration,
	stoptime,
	distance,
	startDate,
	startTime,
	endDate,
	endTime,
	taxiCode,
	price
	,movingPrice 
	,stoppingPrice 
	,firstPrice 
	,firstKM 
	,incomePrice
	,minPrice 
	,increasePersent 
	,pricePerMovingMin
	,freeDistance 
	,freeStopTime 
	,freeMoveTime 
	,firstPricePerKM 
	,pricePerKM 
	,movingTime 
	,distancePrice 
	,stopPricePerMin 
	,extraFare
	,startLat
	,startLng
	,endLat
	,endLng
	,neshanDistance
    )
    values(@serId,
    @path,
    @duration,
    @stopTime,
    @distance,
    @startDate,
    @startTime,
    dbo.FN_MiladiToShamsi(GETDATE()),
    convert(char(8),CONVERT(time,GETDATE())),
    @taxiCode
    ,@endprice
    ,@movingPrice 
    ,@stoppingPrice 
    ,@firstPrice 
    ,@firstKM 
    ,@incomePrice 
    ,@minPrice 
	,@increasePersent 
	,@pricePerMovingMin 
	,@freeDistance 
	,@freeStopTime
	,@freeMoveTime 
    ,@firstPricePerKM 
	,@pricePerKM 
	,@movingTime 
	,@distancePrice 
	,@stopPricePerMin 
	,@extraFare
	,@firstLat
	,@firstLng
	,@lastLat
	,@lastLng
	,@neshanDistance
    )

	if ltrim(rtrim(@destAddress))<>''
	  set @maghsad=@destAddress
    UPDATE Contacts 
    SET MabSer = @endprice,Finished=1,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
    ,per=dbo.GetPercentTaxi(@taxiCode,@IsInternetService)
	,MabDebit=dbo.GetDEbitPriceService(@serId)
    ,ToLon=@ToLon,tolat=@ToLat
	,maghsad=@maghsad
    WHERE ContId = @serId


    set @Res=0  -- pardakht naghdi
    select @maghsad=maghsad,@imeicust=IMEIC from Contacts where contid=@serId
    insert into AndroidMes(CarCode,SendRecType,[Message],SaveDate,SaveTime,IMEI,TaxiCode)
    values
	(@taxiCode
           ,2
          ,'6^'+cast( @serId as char)
          ,dbo.FN_MiladiToShamsi(GETDATE())
          ,convert(char(8),CONVERT(time,GETDATE()))
          ,@imeicust
		  ,@EschCode
    )
	declare @operatorAutoCalcCahrge int

	select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
	if isnull(@operatorAutoCalcCahrge,0)=1 
	begin
      exec OperatorSetCreditDEbitService -100,@userid,1,@serId,0,0
    end

	delete from tripDriverTemp where taxiCode = @taxicode


    if  (@EschCode>0) and @paytype=1 
    begin
      set @price1=0
      select @price1=isnull(MabSer,0)-floor(ROUND(dbo.GetDiscountService(mabser,PerDiscount,MaxDiscount),3)) from contacts where contid=@serId   
      if ( @price1>=0) 
      begin
	    if (((dbo.GetBalance(@EschCode)/dbo.GetCurrencyExchangeRate())-@price1>=0))
		begin
		  insert into CreditDebitCustomer (SaveDate,SaveTime,CustCode,TrType,ServiceCode,DebitPrice,CreditPrice,Description)
		  values(dbo.FN_MiladiToShamsi(GETDATE()),convert(char(8),CONVERT(time,GETDATE())),@EschCode,11,@serId,isnull(@price1,0),0,' سرويس اعتباري')    
		  update Contacts set MabCredit=isnull(@price1,0)
		  where ContId=@serId

		  INSERT INTO [dbo].[CreditDebit]
		  (
		  [Mtype]
		  ,[CoCode]
		  ,[CarCode]
		  ,[SabtDate]
		  ,[sabttime]
		  ,[Mab]
		  ,[UserId]
		  ,[UserDate]
		  ,[VarizDate]
		  ,[Sharh]
		  ,[Khodcode]
		  ,[Plak]
		  ,serviceCode
		   )
		  VALUES
		  (2
		  ,1
		  ,@taxiCode
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,convert(char(8),CONVERT(time,GETDATE()))
		  ,@price1
		  ,0
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,' سرويس اعتباري'
		  ,DBO.GetLastKhodId(@taxiCode)
		  ,''
		  ,@serId
		  )
        end
		else
		begin
		  update Contacts set payType=0
		  where ContId=@serId
          set @paytype=0
		end
      end
    end
 
    if( isnull(@paytype,0)=1) and(isnull(@EschCode,0)<>0)
    begin
--		if isnull(dbo.GetBalance(@EschCode) / dbo.GetCurrencyExchangeRate(),0) >= 0
--	 begin
	   set @Res=1
--	 end
    end 
  end

  return @Res
END

