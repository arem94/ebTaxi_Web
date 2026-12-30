Create proc [dbo].[Node_Api_Driver_Trip_SetFinished]
 @driverCode Bigint
,@smartCode Bigint
,@carCode Bigint
,@natCode char(10)
,@price numeric(18,0) --کل مبلغ سفر
,@billPrice numeric(18,0) --مبلغ دریافت شده از مشتری
,@tripCode int
,@tmCode int
,@pauseTime int
,@distance int
,@stopTime int
,@duration int
,@path varchar(max)
,@startTime datetime2(7)
,@incomePrice numeric(18,0)=0
,@minPrice numeric(18, 0) NULL
,@increasePercent numeric(18, 0) NULL
,@pricePerMovingMin numeric(18, 0) NULL
,@freeDistance int NULL
,@freeStopTime int NULL
,@freeMoveTime int NULL
,@pricePerKM numeric(18, 0) NULL
,@movingTime int
,@pricePerStoppingMin numeric(18,0)=0
,@startLat numeric(18,6)=0
,@startLng numeric(18,6)=0
,@endLat numeric(18,6)=0
,@endLng numeric(18,6)=0 
,@firstKm int=0
,@pricePerAfterKm numeric(18, 0) NULL
,@chairPosition int

,@neshanDistance int = 0
,@firstPrice numeric(18,0)=0
,@lastDistAddress varchar(500) = ''
AS
BEGIN

  set @price = @billPrice/dbo.GetCurrencyExchangeRate()
  declare @res int = 0
  declare @msg varchar(500)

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
  declare @custName  varchar(100)
  declare @custTel varchar(11)

  declare @Tolat float
  declare @ToLon float
  declare @discountCode int
  declare @tripDistance int = 0
  select @Tolat=LatFloat,@ToLon=LonFloat from Lastlatlon where taxicod=@driverCode

  select @enableChangePrice=isnull(enableChangePrice,0),@enableChangePriceInt=isnull(enableChangePriceInt,0)
  from savabet
  select @paytype=paytype,
  @userid=isnull(contacts.userid,0),
  @EschCode=eshcode,
  @extraFare=isnull(extraFare,0),
  @mabDef=isnull(mabdef,0),
  @custName=  MoshName,
  @custTel = MoshTel,
  @discountCode=isnull(discountCode,0),
  @tripDistance = totalDistance
  from Contacts left outer join Moshtarek on MoshCode = MoshId
  where ContId=@tripCode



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

 -- if(@endprice>=dbo.GetMinimumPriceService(@tripCode))
 -- begin	
 -- 	set @res = -1
	--set @msg = 'شما مجاز به ثبت مبلغ کمتر از مجاز نیستید'
 -- end
 -- if(@chnegPriceInvalid=0)
 -- begin
 --  	set @res = -2
	--set @msg = 'شما مجاز به ثبت مبلغ کمتر از حد نمیباشید'
 -- end
  --(@endprice>=dbo.GetMinimumPriceService(@tripCode)) and (@chnegPriceInvalid=0)
  if (@Res=0 )--or(dbo.GetEnableChangePriceStatus(@serId)=0))
  begin
	exec [dbo].[Node_Api_Driver_TaxiMeter_End] 
		@driverCode= @driverCode,
		@smartCode = @smartCode ,
		@carCode =@carCode ,
		@natCode=@natCode,
		@tmCode= @tmCode,
		@path =	@path ,
		@startLat = @startLat ,
		@startLng =	@startLng ,
		@endLat = @endLat ,
		@endLng= @endLng,
		@price = @price ,
		@distance= @distance,
		@stopTime = @stopTime ,
		@movingTime =@movingTime ,
		@pauseTime = @pauseTime,
		@chairPosition = @chairPosition 

    delete from travelRoute where serviceId=@tripCode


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
    values(@tripCode,
    @path,
    (@movingTime+@stopTime)/1000,
    @stopTime/1000 ,
    @distance,
    [dbo].[Node_2ShamsiDate](@startTime),
    [dbo].[Node_2Time](@startTime),
    [dbo].[Node_2ShamsiDate](GETDATE()),

    [dbo].[Node_2Time](GETDATE()),
     @driverCode
    ,@endprice
    ,@movingTime/1000/60 * @pricePerMovingMin * 10 
    ,@stopTime/1000/60 * @pricePerStoppingMin * 10

    ,case when @distance > @firstKm then  @firstKm*@pricePerAfterKm /1000 * 10    else  @distance*@pricePerAfterKm /1000 * 10  end
    ,@firstKM 
    ,@incomePrice / dbo.GetCurrencyExchangeRate()
    ,@minPrice / dbo.GetCurrencyExchangeRate()
	,@increasePercent 

	,@pricePerMovingMin/ dbo.GetCurrencyExchangeRate()
	,@freeDistance 
	,@freeStopTime
	,@freeMoveTime 
    ,@pricePerAfterKm * 10

	,@pricePerKM * 10
	,@movingTime/1000  
	,case when @distance > @firstKm then  (@distance-@firstKm)*@pricePerAfterKm /1000 * 10  else  0  end   +

	case when @distance > @firstKm then  @firstKm*@pricePerAfterKm /1000 * 10    else  @distance*@pricePerAfterKm /1000 * 10  end
	,@pricePerStoppingMin / dbo.GetCurrencyExchangeRate()
	,@extraFare / dbo.GetCurrencyExchangeRate()

	,@startLat
	,@startLng
	,@endLat
	,@endLng
	,@neshanDistance
    )


    UPDATE Contacts 
    SET MabSer = @endprice,Finished=1,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
    ,per=dbo.GetPercentTaxi(@driverCode,@IsInternetService)
	,MabDebit=dbo.GetDEbitPriceService(@tripCode)
    ,ToLon=@ToLon,tolat=@ToLat
    WHERE ContId = @tripCode
    if ISNULL(@discountCode,0)<>0 
	begin
	  update CustomerDiscount set UsedContId=@tripCode where CDId=@discountCode 
	end  

   begin try 

		declare @callLogId int = 0

		select @callLogId = id from [dbo].[tblPassengerTripCount] where callerId = @custTel

		if(@callLogId=0)
		begin
			 INSERT INTO [dbo].[tblPassengerTripCount]
				   ([eshCode]
				   ,[callerId]
				   ,[tripCount]
				   ,[amount]
				   ,[distance]
				   ,[duration]
				   ,[passengerName])
			 VALUES
				   (@EschCode
				   ,@custTel
				   ,1
				   ,@endprice
				   ,@distance
				   ,@duration
				   ,@custName)
		end
		else
		begin
			update [dbo].[tblPassengerTripCount] set 
			[tripCount] = [tripCount]+1,
			[amount] = [amount]+@endprice,
			[distance] = [distance]+@distance,
			[duration] = [duration]+@duration
			where  id = @callLogId
		end
	end try
	begin catch
	end catch

    set @Res=0  -- pardakht naghdi
	set @msg = 'به صورت نقدی از مشتری دریافت شود'
    select @maghsad=maghsad,@imeicust=IMEIC from Contacts where contid=@tripCode
    insert into AndroidMes(CarCode,SendRecType,[Message],SaveDate,SaveTime,IMEI,TaxiCode)
    values
	(@driverCode
           ,2
          ,'6^'+cast( @tripCode as char)
          ,dbo.FN_MiladiToShamsi(GETDATE())
          ,convert(char(8),CONVERT(time,GETDATE()))
          ,@imeicust
		  ,@EschCode
    )
	declare @operatorAutoCalcCahrge int

	select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
	if isnull(@operatorAutoCalcCahrge,0)=1 
	begin
      exec OperatorSetCreditDEbitService -100,@userid,1,@tripCode,0,0
    end

	delete from tripDriverTemp where taxiCode = @driverCode

    if  (@EschCode>0) and @paytype=1 
    begin
      set @price1=0
      select @price1=isnull(MabSer,0)-floor(ROUND(dbo.GetDiscountService(mabser,PerDiscount,MaxDiscount),3)) from contacts where contid=@tripCode   
      if ( @price1>=0) 
      begin
	    if (((dbo.GetBalance(@EschCode)/dbo.GetCurrencyExchangeRate())-@price1>=0))
		begin
		  insert into CreditDebitCustomer (SaveDate,SaveTime,CustCode,TrType,ServiceCode,DebitPrice,CreditPrice,Description)
		  values(dbo.FN_MiladiToShamsi(GETDATE()),convert(char(8),CONVERT(time,GETDATE())),@EschCode,11,@tripCode,isnull(@price1,0),0,' سرويس اعتباري')    
		  update Contacts set MabCredit=isnull(@price1,0)
		  where ContId=@tripCode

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
		  ,@driverCode
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,convert(char(8),CONVERT(time,GETDATE()))
		  ,@price1
		  ,0
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,dbo.FN_MiladiToShamsi(GETDATE())
		  ,' سرويس اعتباري'
		  ,DBO.GetLastKhodId(@driverCode)
		  ,''
		  ,@tripCode
		  )
        end
		else
		begin
		  update Contacts set payType=0
		  where ContId=@tripCode
          set @paytype=0
		end
      end
    end
 
    if( isnull(@paytype,0)=1) and(isnull(@EschCode,0)<>0)
    begin
--		if isnull(dbo.GetBalance(@EschCode) / dbo.GetCurrencyExchangeRate(),0) >= 0
--	 begin
	   set @Res=1
	   set @msg = 'به صورت اعتباری به حساب شما پرداخت میشود'
--	 end
    end 
  end

  IF @res >= 0
  BEGIN
	exec [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send] @tripCode = @tripCode ,@tripStatus = 2;
  END

    declare @internalDistance int = dbo.[Node_GetShortTripDistance]()
	declare @internalTripCount4Score int 
	select @internalTripCount4Score = internalTripCount4Score from savabet

	update tblActiveDriver set successTripInRowCount = isnull(successTripInRowCount,0)+1 where driverCode = @driverCode and smartCode = @smartCode  and @tripDistance < @internalDistance
	update tblActiveDriver set score = isnull(score,0)+1,successTripInRowCount = 0  where driverCode = @driverCode and smartCode = @smartCode and successTripInRowCount >= @internalTripCount4Score
	
	update tblDriverReport set shortTripSuccess = isnull(shortTripSuccess,0)+1 
	where driverCode = @driverCode 
	and smartCode = @smartCode 
	and carCode = @carCode 
	and [day] = dbo.Node_2ShamsiDate(getDate())
	and @tripDistance < @internalDistance
	
    select @res as status, @msg as msg,@tripCode as tripCode

END