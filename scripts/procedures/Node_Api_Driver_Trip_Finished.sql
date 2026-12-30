Create proc [dbo].[Node_Api_Driver_Trip_Finished]
 @driverCode Bigint
,@smartCode Bigint
,@carCode Bigint
,@natCode char(10)
,@price numeric(18,0) 
,@tripCode int
,@distance int
,@stopTime int
,@duration int
,@path varchar(max)
,@chairPosition int = 100
AS
BEGIN
	set @price = @price/dbo.GetCurrencyExchangeRate()

	declare @res int = 0
	declare @msg varchar(500)
	
	declare @nameDriver varchar(100)
	declare @EschCode int
	declare @PerDiscount tinyint
	declare @MaxDiscount numeric(18, 0)
	declare @opCode int
	declare @paytype int 
	declare @extraFare numeric(18,0)
	declare @enableChangePrice tinyint
	declare @enableChangePriceInt tinyint
	declare @mabDef numeric(18,0)
	declare @custName  varchar(100)
	declare @custTel varchar(11)
	
	declare @Tolat float
	declare @ToLon float
	declare @discountCode int
	declare @tripDistance int = 0
	declare @pugDate char(10)
	declare @pugTime char(8)
	declare @oStCode int = 0
	declare @cancelTypeDrv int = 0
	declare @isPresence int = 0
	declare @custMobile varchar(11)
	declare @tripSaveTime datetime2(7) = getDate()
	declare @tripDurationServerSec int  = 0
	select @Tolat=LatFloat,@ToLon=LonFloat from Lastlatlon where taxicod=@driverCode  -- take driver position
	
	select @enableChangePrice=isnull(enableChangePrice,0),@enableChangePriceInt=isnull(enableChangePriceInt,0)  -- do driver can change price
	from savabet
	
	select @paytype=paytype,
	@opCode=isnull(contacts.userId,0),
	@EschCode=eshcode,
	@extraFare=isnull(extraFare,0),
	@mabDef=isnull(mabdef,0),
	@custName=  MoshName,
	@custTel = MoshTel,
	@discountCode=isnull(discountCode,0),
	@tripDistance = totalDistance,
	@pugTime= pugTime,
	@pugDate= pugDate,
	@oStCode = stCode,
	@cancelTypeDrv = cancelTypeDrv,
	@isPresence = Presence,
	@custMobile = mobile,
	@tripSaveTime = dbo.Node_2Datetime(contDate,conttime),
	@tripDurationServerSec = datediff(Second ,dbo.Node_2Datetime(contDate,SendTime),getDate())
	from Contacts left outer join Moshtarek on MoshCode = MoshId
	where ContId=@tripCode


	

	--insert into tblSms (receiver,msgText) values (@custMobile,concat('با شرکت در نظرسنجی به آدرس زیر در قرعه کشی 133 شرکت نمایید 
	--','s.psmr.ir'))

	declare @isTripEdit int = 0

	select @isTripEdit = 1 from  CancelType where editTrip = 1 and  id = @cancelTypeDrv


	declare @isInPerson int = 0 
	select @isInPerson = 1 from  tblAccessibilityTrip
	left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id 
	where tripCode = @tripCode
	and withoutDestination = 1


	declare @stopTimeMin int = @stopTime/60.0
	declare @durationMin int = @duration/60.0
	declare @movingMin int = (@duration - @stopTime) /60.0

	declare @addresses addressModelv4

  	declare @carDegree int = 0
	declare @carClass int = 0
	declare @lineCode int = 0
	declare @companyCode int = 1
	declare @carType int = 0
	declare @extraPercent int = 0
	declare @extraStopTimeMin int = 0
		
	select @extraPercent = sum(case when price> 0 then price else 0 end),@extraStopTimeMin = sum(stopTimeMin) from tblAccessibilityTrip 
	left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
	where tripCode = @tripCode


	select @carClass = carClass ,@carDegree = degree,@carType = tCode from  Khodro 
	left outer join carType on tCode = CType where id = @carCode

	select @lineCode = khatId from  carKhat where khat2 = @driverCode and carId = @carCode and toDate is null

	declare @finalPrice numeric(18,0) = isnull(@price ,0)


	if(@price<200 or @isPresence = 1 or @isInPerson = 1)
	begin
		if(@distance<500 
		or  @distance > (@movingMin/60.0 * 100000.0) 
		or abs(@tripDurationServerSec-@duration) > 600
		or @distance< (@movingMin/60.0 * 25000.0) 
		)
			set @finalPrice = [dbo].[Node_CalcPrice_DurationBase](@tripCode) 
		else
		begin				

			declare @returnValue int
			declare @c_stopTimeSec int = @stopTime+(isnull(@extraStopTimeMin,0))*60
			declare @c_durationSec int = ( @duration)
			declare @c_trafficSec int = 0

			exec @returnValue = [dbo].[Node_Api_Core_CalcPrice_V2] @carClass ,
			@carDegree  ,
			@lineCode ,
			@companyCode ,
			@addresses,
			@c_stopTimeSec, 
			@distance,
			@c_durationSec,
			@c_trafficSec,
			@extraPercent ,
			@tripSaveTime

			update tblTripPrice set tripCode = @tripCode where id = @returnValue
			select @finalPrice = finalPrice from tblTripPrice where id = @returnValue
		end
	end
	
	if(@isTripEdit = 1 or @isInPerson = 0)
	begin
		select @price = mabser from Contacts where contid = @tripCode
		if(@price > @finalPrice)
			set @finalPrice = @price
	end



    delete from travelRoute where serviceId=@tripCode

    insert into travelRoute(
		serviceId,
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
    values
	(	
		@tripCode,
		@path,
		@duration,
		@stopTime ,
		@distance,
		@pugDate,
		@pugTime,
		[dbo].[Node_2ShamsiDate](GETDATE()),
		
		[dbo].[Node_2Time](GETDATE()),
		 @driverCode
		,@finalPrice
		,0
		,0
		
		,0
		,0 
		,0
		,0
		,0
		
		,0
		,0
		,0
		,0 
		,0
		
		,0
		,0
		,0
		,0
		,0
		
		,0
		,0
		,0
		,0
		,0
    )


    UPDATE Contacts 
    SET MabSer = @finalPrice,Finished=1,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
    ,per=dbo.GetPercentTaxi(@driverCode,0) --  set percent driver by type of service and driver code --  درصد سرویس
	,MabDebit=dbo.GetDEbitPriceService(@tripCode) -- set const price cost for service  -- آبونمان ثابت به ازای هر سرویس
    ,ToLon=@ToLon,tolat=@ToLat
    WHERE ContId = @tripCode


	UPDATE ContactsTemp
    SET MabSer = @finalPrice,Finished=1,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE()))
    ,per=dbo.GetPercentTaxi(@driverCode,0) --  set percent driver by type of service and driver code --  درصد سرویس
	,MabDebit=dbo.GetDEbitPriceService(@tripCode) -- set const price cost for service  -- آبونمان ثابت به ازای هر سرویس
    ,ToLon=@ToLon,tolat=@ToLat
    WHERE ContId = @tripCode

	declare @d1 int = 0
	select @d1 = duration from  tblTripPath where tripCode = @tripCode
	if(@d1 = 0)
	begin
		update tblActiveDriver set allowStRegAfter = getDate() where  driverCode = @driverCode
	end
	  	  


	if ISNULL(@discountCode,0)<>0 
	begin
	  update CustomerDiscount set UsedContId=@tripCode where CDId=@discountCode 
	end  

	begin try    --   set customer service count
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
				   ,@finalPrice
				   ,@distance
				   ,@duration
				   ,@custName)
		end
		else
		begin
			update [dbo].[tblPassengerTripCount] set 
			[tripCount] = [tripCount]+1,
			[amount] = [amount]+@finalPrice,
			[distance] = [distance]+@distance,
			[duration] = [duration]+@duration
			where  id = @callLogId
		end
	end try
	begin catch
	end catch

    set @Res=0  -- pardakht naghdi
	set @msg = 'به صورت نقدی از مشتری دریافت شود'

	----------------------------------------------------------------------------------------
	declare @operatorAutoCalcCahrge int

	select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
	if isnull(@operatorAutoCalcCahrge,0)=1 
	begin
      exec OperatorSetCreditDEbitService -100,@opCode,1,@tripCode,0,0  -- set percent operator
    end
	-----------------------------------------------------------------------------------------



	delete from tripDriverTemp where taxiCode = @driverCode
	
    if  (@EschCode>0) and @paytype=1 --  اگر سرویس اعتباری باشد
    begin
      select @finalPrice=isnull(MabSer,0)-floor(ROUND(dbo.GetDiscountService(mabser,PerDiscount,MaxDiscount),3)) from contacts where contid=@tripCode   
      if ( @finalPrice>=0) 
      begin
	    if (((dbo.GetBalance(@EschCode)/dbo.GetCurrencyExchangeRate())-@finalPrice>=0))-- 
		begin
		--  از حساب مشتری کم می کنیم
		  insert into CreditDebitCustomer (SaveDate,SaveTime,CustCode,TrType,ServiceCode,DebitPrice,CreditPrice,Description)
		  values(dbo.FN_MiladiToShamsi(GETDATE()),convert(char(8),CONVERT(time,GETDATE())),@EschCode,11,@tripCode,isnull(@finalPrice,0),0,' سرويس اعتباري')    
		  update Contacts set MabCredit=isnull(@finalPrice,0)
		  where ContId=@tripCode

		  INSERT INTO [dbo].[CreditDebit]  -- به حساب راننده اضافه می کنیم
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
		  ,@finalPrice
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
	
	declare @tripType varchar(100) = 'عادی'
	set @tripType = 
	case when @isPresence = 1 then 'حضوری'
	when @isTripEdit = 1 then 'تغییر مسیر'
	when @isInPerson = 1 then 'در اختیار'
	else 'عادی' end



	if(@price>200 and @isTripEdit = 0)
	begin
	
		select 'نوع سفر' as title ,@tripType as content ,'' as [description]
		--		union all

		--select 'کسر درصد' as title ,concat(cast((@finalPrice /100 * dbo.GetPercentTaxi(@driverCode,0))*dbo.GetCurrencyExchangeRate() as numeric(18,0)) ,dbo.GetCurrencyUnit())  as content ,'6 درصد مازاد بر بهای خدمات جابجایی مسافر' as [description] 
		--where  dbo.GetPercentTaxi(@driverCode,0) > 0

		--where @driverCode = 133 or @driverCode = 900997
		--union all
		--select 'درآمد شما' as title ,concat(@price /100 *94,' تومان')  as content ,'' as [description]
	end
	else
	begin
		select 'نوع سفر' as title ,@tripType as content ,'' as [description]
		--union all
		--select 'مسافت طی شده' as title ,concat(cast(@distance/1000.0 as numeric(18,2)),'km')  as content ,'' as [description]
		--union all
		
		--select 'کسر درصد' as title ,concat(cast((@finalPrice /100 * dbo.GetPercentTaxi(@driverCode,0))*dbo.GetCurrencyExchangeRate() as numeric(18,0)) ,dbo.GetCurrencyUnit())  as content ,'6 درصد مازاد بر بهای خدمات جابجایی مسافر' as [description] 
		--where  dbo.GetPercentTaxi(@driverCode,0) > 0
		--where @driverCode = 133 or @driverCode = 900997

		--union all
		--select 'مدت توقف' as title ,concat(@stopTimeMin,' دقیقه')  as content ,'' as [description]

	end


    select 
	@res as status,
	@msg as msg,
	@tripCode as tripCode,
	cast(@finalPrice*dbo.GetCurrencyExchangeRate() as numeric(18,0)) as price,
	dbo.AddSeperator(cast(@finalPrice*dbo.GetCurrencyExchangeRate()as numeric(18,0))) as priceStr,
	dbo.GetCurrencyUnit() as unit,
	'' as priceDesc
 
END