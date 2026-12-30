Create proc [dbo].[Node_Api_Driver_GetFinalPrice]
 @smartCode bigint =0
,@carCode bigint =0
,@natCode char(10)
,@driverCode bigint
,@price int
,@tripCode int
,@stopTime int=0
,@distance int=0
,@path varchar(5000)=null
AS
BEGIN
	declare @startTime datetime2(7)
	declare @oStCode int
	declare @tripTime char(8)
	declare @isFromAppTrip int
	declare @tripHour int

	declare @minPrice int
	declare @companyCode int = 1
	declare @distanceFromDriver int = 0
	declare @distanceFromNeshan int = 0

	declare @durationFromNeshan int = 0 
	declare @durationFromDriver int = 0 
	declare @calcPrice int = 0
	declare @carDegree int = 0
	declare @carClass int = 0
	declare @lineCode int = 0

	select @carClass = carClass ,@carDegree = degree from  Khodro 
	left outer join carType on tCode = CType where id = @carCode

	select @lineCode = khatId from  carKhat where khat2 = @driverCode and carId = @carCode and toDate is null
	declare @isDisposal int = 0
	declare @cancelTypeDrv int =0
	select 
	@durationFromDriver = dbo.diffmin(pugTime,isnull(finishtime,dbo.getServerTime())),
	@durationFromNeshan = totalDuration/60,
	@distanceFromDriver = dbo.Node_TripDistanceFromLatLon(contid),
	@distanceFromNeshan = calcDistance,
	@calcPrice = calcPrice,
	@startTime = startDate,
	@oStCode = StCode,
	@isDisposal = Presence,
	@cancelTypeDrv = cancelTypeDrv
	from contactsTemp
	left outer join tblTaxiMeter on tripCode = contid
	where contid = @tripcode
	

	select @isDisposal = 1 from tblAccessibilityTrip 
	left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
	where tripCode = @tripCode
	and withOutDestination = 1
	
	if(@isDisposal=1 or @cancelTypeDrv = 5)
	begin


		declare @sendTime char(8)
		declare @fromTime char(8)
		declare @toTime char(8)

		declare @pugTime char(8)
		declare @arrivedTime datetime2(7)

		select 
		@pugTime = isnull(pugTime,dbo.Node_2Time(getDate())),
		@arrivedTime = arrivedTime,
		@toTime = isnull(finishTime,dbo.Node_2time(getDate())) 
		from  ContactsTemp  where contid = @tripCode

	
		if(datediff(minute,dbo.Node_2Time(@arrivedTime), @pugTime) > 3)
		begin
			set @arrivedTime = dateAdd(Minute ,3, @arrivedTime)
			set @fromTime = dbo.Node_2Time(@arrivedTime)
		end
		else
		begin
			set @fromTime = @pugTime
		end

		declare @tripDuration int = datediff(minute,@fromTime,@toTime)
		
		--declare @calcPriceByMin int = @tripDuration * 5500 + 37000


		declare @distanceFromDB int =  [dbo].[Node_TripDistanceFromLatLon](@tripCode)
		declare @stopTimeFromDB int = 0
		select @stopTimeFromDB = @tripDuration - (@distanceFromDB * 60 / 30000)

		--set @tripDuration = (@tripDuration/100.0*70)+@tripDuration
		--set @distanceFromDB = (@distanceFromDB/100.0*70)
		--set @stopTimeFromDB = (@stopTimeFromDB/100.0*90)+@stopTimeFromDB

		if(@stopTimeFromDB<0)
			set @stopTimeFromDB = 0 

		declare @addresses addressModelv4

		if(@cancelTypeDrv = 5)
		begin
			if((@tripDuration-@durationFromNeshan)>0)
				set @price = (@calcPrice/10) + (((@tripDuration-@durationFromNeshan) * 2000))
			else
				set @price = @calcPrice/10
		end
		else
		begin
			declare @incresePersent int = 0
			select @incresePersent = (@tripDuration / 5 ) * 2

			if(@incresePersent>60)
				set @incresePersent = 60
			select @price = @tripDuration * (6000 - ( 6000 /100 * @incresePersent))
		end




		insert into  tblTaxiMeter (smartCode,carCode,natCode,driverCode,uuid,chairPosition,tripCode,distance,movingTime,stopTime,endDate )
		values (@smartCode,@carCode,@natCode,@driverCode,newId(),100,@tripCode,@distanceFromDB,@tripDuration - @stopTimeFromDB, @stopTimeFromDB,getDate())
		declare @tmCode int = @@identity

		delete from ebLogs.dbo.tblTaxiMeter
		where  tripCode = @tripCode

		insert into ebLogs.dbo.tblTaxiMeter (tmId,smartCode,carCode,natCode,driverCode,uuid,chairPosition,tripCode,distance,movingTime,stopTime,endDate )
		select  tmId,smartCode,carCode,natCode,driverCode,uuid,chairPosition,tripCode,distance,movingTime*60*1000,stopTime*60*1000,endDate  from tblTaxiMeter where tmId = @tmCode
		delete from tblTaxiMeter where tmId = @tmCode
		set @startTime = @arrivedTime

		--if(@price<@calcPrice/10 )
		--	set @price = @calcPrice/10
	end

	declare @_price int =  [dbo].[Node_AddNightPercent2Price](@price/dbo.GetCurrencyExchangeRate(),@startTime ,getDate())
	--if(@durationFromDriver-@durationFromNeshan<4)
	--begin
	--		if (@calcPrice > 0 and (@_price-@calcPrice) > 300000)
	--		begin
	--			set @_price = @calcPrice
	--		end
	--end else if(@durationFromDriver-@durationFromNeshan<8)
	--begin
	--		if (@calcPrice > 0 and (@_price-@calcPrice) > 600000)
	--		begin
	--			set @_price = @calcPrice
	--		end
	--end else if(@durationFromDriver-@durationFromNeshan<15)
	--begin
	--		if (@calcPrice > 0 and (@_price-@calcPrice) > 900000)
	--		begin
	--			set @_price = @calcPrice
	--		end
	--end else if(@durationFromDriver-@durationFromNeshan<24)
	--begin
	--		if (@calcPrice > 0 and (@_price-@calcPrice) > 1300000)
	--		begin
	--			set @_price = @calcPrice
	--		end
	--end


	update contacts set driverTaxiMeterPrice = @price where contid = @tripCode

	select @startTime = dbo.Node_2DateTime(sendDate,sendTime),@oStCode = StCode, @tripTime = contTime ,
	@isFromAppTrip = (case when agentType=0 or agentType = 1 then 1  else 0 end) ,@minPrice=isnull(minFare,0)  from  Contacts where contid =@tripCode
	select top 1 @tripHour = [value] from String_Split(@tripTime,':')
	
	select  @minPrice = case when (@tripHour >= nightFrom or @tripHour <= nightTo) then minPriceNight else minPriceDay end
	from CarClassTaximeter
	where startStation <= @oStCode and endStation>=@oStCode
	and case when (@tripHour >= nightFrom or @tripHour <= nightTo) then minPriceNight else minPriceDay end>@minPrice
	and((useInTaximeter = 1  and @isFromAppTrip = 0)
		or (useInCallSevice = 1 and @isFromAppTrip = 0)
		or (useInAppSevice = 1 and @isFromAppTrip = 1))
	and (saveDate < GETDATE())
 	and (archiveDate > GETDATE() or archiveDate is null)
    and ((@oStCode>=startStation)and(@oStCode<=endStation))
    and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
	and (carDegree=(isnull(@carDegree,0)) or (isnull(carDegree,0)=0))
	and	(classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0))
	and (lineCode=(isnull(@lineCode,0)) or (isnull(lineCode,0)=0))

	


	if ( @minPrice) > @_price
		begin set @_price = @minPrice end
	declare @currentTime datetime2(7) = getDate()

	declare @allowFinishTripAfterMin int = 0 
	select @allowFinishTripAfterMin = isnull(allowFinishTripAfterMin,0) from  Savabet
	declare @diffMin int = DATEDIFF(minute,@startTime,@currentTime)
	if(@minPrice<=@_price OR isnull(@tripCode,0) = 0)
	begin
		if(@diffMin>=@allowFinishTripAfterMin OR isnull(@tripCode,0) = 0)
		begin
			select 
			 @_price*dbo.getCurrencyExchangeRate() as price
			,dbo.AddSeperator(@_price*dbo.getCurrencyExchangeRate()) as priceStr
			,'' as priceDesc
			,'' as qr
			,dbo.GetCurrencyUnit()  as unit,
			@calcPrice,@price,@cancelTypeDrv
			, 1 as status
		end
		else
		begin
			select 
			0 as status,
			concat('امکان اتمام سفر پس از ',(@allowFinishTripAfterMin-@diffMin),' دقیقه دیگر') as msg	
		end
	end
	else
	begin
			select 
			0 as status,
			concat('کم ترین کرایه قابل ثبت  ',dbo.AddSeperator(@minPrice*dbo.GetCurrencyExchangeRate()) ,dbo.GetCurrencyUnit(),' میباشد') as msg	
	end
end