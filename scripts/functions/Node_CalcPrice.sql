Create function [dbo].[Node_CalcPrice](
@stopTime int,
@backToOrigin tinyint,
@addresses AddressModelV2 READONLY,
@extraKm   int = 0,
@extraPassenger int = 0,
@extraLoad int = 0,
@extraDistance int = 0,            
@extraFare int = 0,   
@cooler int = 0,
@carClass int = 0,
@parking int = 0,
@companyCode int = 1,
@lineCode int = 0,
@carType int = 0,
@oStCode int = 0
)
RETURNS  numeric(18,0)
As
begin

	declare @price numeric(18,0)		    -- from origin to first dest		toman
	declare @dist1 float				    -- from origin to first dest        meter
	declare @dist2 float					-- from first dest to second dest   meter
	declare @sumDist float			    --									meter
	declare @baseprice numeric(18,0)
	declare @pricePerMeter numeric(18,6)			-- price per meter	in city				toman
	declare @outCityPrice numeric(18,6)			-- price per meter	out city				toman
	declare @returnPercent int			-- return price percent
	declare @pricePetMin int				-- price per min					toman
	declare @freeDistance int				--									meter
	declare @minPriceDay numeric(18,2)
	declare @minPriceNight numeric(18,2)

	declare @percentSecondPathFromStartPrice tinyint
	declare @extraLoadPrice numeric(18,0)
	declare @extraPassengerPrice numeric(18,0)			
	declare @coolerPrice numeric(18,0)			
	declare @increasePersentNight int		
	declare @increasePersentDay int			

	declare @startNightFirst int			
	declare @endNightFirst int			
	declare @distanceCity int
	declare @Cid int
	declare @weatherAddedPercentCustomer int
	declare @roundedNumber int
	declare @weatherConditionCode int
	declare @weatherConditionPercent int
	declare @parkingPrice numeric(18,0)
	declare @staticPrice numeric(18,0)

	declare @duration1 int = 0
	declare @duration2 int = 0
	declare @distance1 int = 0
	declare @distance2 int = 0
	declare @oLat numeric(18,6)
	declare @oLng numeric(18,6)
	declare @d1StCode int
	declare @d1Lat numeric(18,6)
	declare @d1Lng numeric(18,6)
	declare @d2StCode int
	declare @d2Lat numeric(18,6)
	declare @d2Lng numeric(18,6)
	declare @oAddress varchar(200)
	declare @d1Address varchar(200)
	declare @d2Address varchar(200)
	declare @rcount int
	declare @traffic  numeric(18,6)
	select @oLat=lat, @oLng=lng, @oAddress=[address]
	from @addresses
	where [rowid]=1
	
	select @rcount=count([rowid])
	from @addresses
	
	if @rcount>=2
	begin
		select @distance1=isnull(distance,0), @duration1=isnull(duration,0), @d1Lat=lat, @d1Lng=lng, @d1Address=[address],@traffic = [traffic]
		from @addresses
		where [rowid]=2
	end
	
	if @rcount>=3
	begin
		select @distance2=isnull(distance,0), @duration2=isnull(duration,0), @d2Lat=lat, @d2Lng=lng, @d2Address=[address],@traffic = @traffic+[traffic]
		from @addresses
		where [rowid]=3
	end
	
	if(isnull(@oStCode,0)=0)
		set @oStCode = dbo.Node_FindSt(@oLat,@oLng,1,@companyCode)
	set @d1StCode = dbo.Node_FindSt(@d1Lat,@d1Lng,1,@companyCode)

	set @d2StCode = dbo.Node_FindSt(@d2Lat,@d2Lng,1,@companyCode)

	declare @carDegree int = null

	select @carDegree = degree from CarType
	where TCode =@carType
	select 
		@baseprice=isnull(incomePrice,0),
		@pricePerMeter=cast(isnull(pricePerKM,0) as numeric(18,0)) /1000 ,
		@returnPercent=isnull(returnServicePerc,0), 
		@pricePetMin=isnull(pricePerStopingMin,0), 
		@freeDistance=isnull(freeDistance,0) ,
		@minPriceDay=isnull(minPriceDay,0) ,
		@minPriceNight=isnull(minPriceNight,0) ,

		@percentSecondPathFromStartPrice  = isnull(percentSecondPathFromStartPrice,0), 
		@extraLoadPrice  = isnull(extraLoad,0), 
		@extraPassengerPrice  = isnull(extraPassenger,0), 
		@outCityPrice=cast(isnull(outCityPrice,0) as numeric(18,0)) /1000   ,
		@distanceCity=isnull(distanceCity,0),
		@coolerPrice=isnull(coolerPrice,0),
		@weatherAddedPercentCustomer=isnull(weatherAddedPercent,0),
		@increasePersentNight  = isnull(increasePersentNight,0), 
		@increasePersentDay  = isnull(increasePersentDay,0), 
		@startNightFirst  = isnull(nightFrom,0), 
		@endNightFirst  = isnull(nightTo,0) ,
		@roundedNumber = isnull(roundNumber,0),
		@weatherConditionCode = isnull(weatherConditionCode,0),
		@parkingPrice = isnull(parkingPrice,0)
	from CarClassTaximeter 
	where
		(classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0))
	and (carDegree=(isnull(@carDegree,0)) or (isnull(carDegree,0)=0))
	and (lineCode=(isnull(@lineCode,0)) or (isnull(lineCode,0)=0))
	and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
    and ((@oStCode>=startStation)and(@oStCode<=endStation))
 	and (archiveDate > GETDATE() or archiveDate is null)
	and (saveDate < GETDATE())

	if isnull(@distanceCity,0)<>0 
	begin
	  if (isnull(@distance1,0)+isnull(@distance2,0)+(isnull(@extraKm,0)*1000))>@distanceCity*1000
		  set @pricePerMeter=@outCityPrice
	end


  /*************************calcDistance****************************/
 -- set @dist1 = dbo.Distance(@oLat,@oLng,@dLat1,@dLng1) -- must be fill all
 -- set @sumDist = @dist1
 -- if not (@dLat2 = 0 or @dLng2 = 0) --check if second dest is insert add distance to sum distance
 -- begin
	--set @dist2 = dbo.Distance(@dLat1,@dLng1,@dLat2,@dLng2) -- must be fill all
	--set @sumDist = @sumDist+@dist2
 -- end

  /************************Boundry****************************/
  if (isnull(@distance2,0)<>0) 
  begin
      set @sumDist=isnull(@distance1,0)+isnull(@distance2,0)
	  /*************************Distance****************************/
	  set @price = @baseprice
	  if @sumDist>@freeDistance
	  begin
		set @price = @price+(@pricePerMeter*(@sumDist-@freeDistance)) +((@percentSecondPathFromStartPrice*@baseprice/100))
	  end
	  else
	  begin
		set @price = @price +((@percentSecondPathFromStartPrice*@baseprice/100))
	  end;
  end
  else
  begin
      set @sumDist=isnull(@distance1,0)
	  /*************************Distance****************************/
	  set @price = @baseprice
	  if @sumDist>@freeDistance
	  begin
		set @price = @price+(@pricePerMeter*(@sumDist-@freeDistance))
	  end

	  if isnull(@extraDistance,0)<>0
	  begin
		set @price = @price+((@percentSecondPathFromStartPrice*@baseprice/100))+(@pricePerMeter*@extraDistance*1000)
		--set @price = @price+@pricePerMeter
	  end
   end
  
  
  
  /*************************isBack***************************/
  if @extraKm<>0
  begin
	  set @price = @price+(@pricePerMeter*@extraKm*1000)
  end

  if @backToOrigin=1
  begin
	  set @price = @price+(@returnPercent*@price/100)
  end

  if @extraPassenger=1
  begin
	  set @price = @price+@extraPassengerPrice
  end

  if @extraLoad=1
  begin
	  set @price = @price+@extraLoadPrice
  end

  /*************************stopTime*****************************/
  set @price = @price+(isnull(@stopTime,0)*@pricePetMin)
  set @price = @price+(isnull(@traffic,0)/60*@pricePetMin)


  
  
  



	declare @startNightHour char(2) =FORMAT(22, '00') 
	declare @endNightHour char(2) = FORMAT(6, '00') 
	declare @duration int = @duration1+@duration2
	if(isnull(@duration,0) = 0)
		set @duration = 1
 	declare @yesterday varchar(10) =  dbo.Node_2ShamsiDate(dateAdd(DAY,-1,getDate()))
	declare @today varchar(10) = dbo.Node_2ShamsiDate(getDate())
	declare @tommaro varchar(10) = dbo.Node_2ShamsiDate(dateAdd(DAY,1,getDate()))

	declare @currentHour int = cast(substring(dbo.GetServerTime(),1,2) as int)

	declare @startTripTime datetime2(7) = getDate()
	declare @endTripTime datetime2(7) = DateADD(SECOND,@duration,@startTripTime)
	
	
	declare @startNightTime datetime2(7) = dbo.Node_2DateTime(@today,concat(@startNightHour,':00:00'))
	declare @endNightTime datetime2(7) =  dbo.Node_2DateTime(@tommaro,concat(@endNightHour,':00:00'))
	if(@endNightHour>@currentHour)
	begin
		set @startNightTime = dbo.Node_2DateTime(@yesterday,concat(@startNightHour,':00:00'))
		set @endNightTime =  dbo.Node_2DateTime(@today,concat(@endNightHour,':00:00'))
	end

	declare @inNightDuration int = 0
	declare @outNightDuration int = @duration


	declare 
		  @fromSTrip2SNight int = dateDiff(second,@startTripTime,@startNightTime)
		, @fromETrip2SNight int = dateDiff(second,@endTripTime,@startNightTime)
		, @fromSTrip2ENight int = dateDiff(second,@startTripTime,@endNightTime)
		, @fromETrip2ENight int = dateDiff(second,@endTripTime,@endNightTime)

	if (@fromSTrip2SNight>0 and @fromETrip2SNight<0 and @fromSTrip2ENight>0 and @fromETrip2ENight>0)
	begin
		set @outNightDuration = dateDiff(second,@startTripTime,@startNightTime)
		set @inNightDuration = dateDiff(second,@startNightTime,@endTripTime)
	end
	else if (@fromSTrip2SNight<0 and @fromETrip2SNight<0 and @fromSTrip2ENight>0 and @fromETrip2ENight>0)
	begin
		set @inNightDuration = @duration
		set @outNightDuration = 0
	end
	else if (@fromSTrip2SNight<0 and @fromETrip2SNight<0 and @fromSTrip2ENight>0 and @fromETrip2ENight<0)
	begin
		set @outNightDuration = dateDiff(second,@startTripTime,@endNightTime)
		set @inNightDuration = dateDiff(second,@endNightTime,@endTripTime)
	end

	declare @persentInNightTime int = cast ((@inNightDuration/(cast(@duration as float)) *100) as int)

	if (@increasePersentNight > 0 )
	begin
		set @price=floor(@price+( (@price * @persentInNightTime / 100) * @increasePersentNight /100)  )
	end
	if (@increasePersentDay > 0 )
	begin
		set @price=floor(@price+( (@price * (100-@persentInNightTime) / 100) * @increasePersentDay /100)  )
	end
		
	if (@weatherAddedPercentCustomer > 0 )
	begin
	   set @price=floor(@price+(@price*(@weatherAddedPercentCustomer)/100))
	end
  
  
  if @cooler=1
  begin
	  set @price = @price+isnull(@coolerPrice,0)
  end
 
 
  if isnull(@parking,0)<>0 
  begin
	  set @price = @price+isnull(@parkingPrice,0)
  end
 

 
  /*************************staticPrice***************************/
  select @staticPrice = isnull(staticPrice,0)
  from CarClassTaximeter 
  -- @rcount < 3 
  --در صورتی که فقط یک مقصد داشته باشد
  where @rcount < 3 
  --در صورتی که مبلغ ثابت بیشتر باشد
  and isnull(staticPrice,0) > 0 
  and (startStation <= @oStCode  and endStation >= @oStCode )
  and dbo.Node_isLocationInSt(toArea,@d1Lat,@d1Lng,2) = 1
  and (carDegree=(isnull(@carDegree,0)) or (isnull(carDegree,0)=0))
  and (archiveDate > GETDATE() or archiveDate is null)
  and (saveDate < GETDATE())
  and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
  and (lineCode=(isnull(@lineCode,0)) or (isnull(lineCode,0)=0))
  and (classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0))

  if(@staticPrice > 0)
  begin
	set @price = @staticPrice
	set @pricePetMin = 0
	set @pricePerMeter = 0 
  end
  

 
  if isnull(@weatherConditionCode,0)<>0 
  begin
	 declare @grade int 
     select @grade = isnull(grade,0) from tblWeatherConditions where
	 startTime < getDate() and
	 (archiveTime is null or archiveTime > getDate())
	 order by wId desc
	 declare @redStatusPercent int ,
			@orangeStatusPercent int
	
	 select  @redStatusPercent = isnull(redStatusPercent,0),
			@orangeStatusPercent = isnull(orangeStatusPercent,0)
	 from savabet 

	 set @weatherConditionPercent = 0
	 if @grade = 2
		set @weatherConditionPercent = @redStatusPercent

	 if @grade = 1
		set @weatherConditionPercent = @orangeStatusPercent

	 if @weatherConditionPercent<>0
	    set @price = @price+ floor((@price)*( isnull(@weatherConditionPercent,0)/100))
  end





  declare @finalPrice numeric(18,0)= ROUND( (isnull(@price,0)+floor(isnull(@extraFare,0)/10)) * dbo.GetCurrencyExchangeRate(), -1* @roundedNumber)

	if(@startNightTime>getDate() and @endNightTime < getDate())
	begin
		if(@finalPrice<@minPriceNight* dbo.GetCurrencyExchangeRate())
			set @finalPrice = @minPriceNight* dbo.GetCurrencyExchangeRate()
	end
	else
	begin
		if(@finalPrice<@minPriceDay* dbo.GetCurrencyExchangeRate())
			set @finalPrice = @minPriceDay* dbo.GetCurrencyExchangeRate()
	end

	return  @finalPrice

end
