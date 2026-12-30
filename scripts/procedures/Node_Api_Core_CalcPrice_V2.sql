Create proc [dbo].[Node_Api_Core_CalcPrice_V2](
@carClass int = 0,
@carDegree int ,
@lineCode int = 0,
@companyCode int = 1,
@addresses AddressModelV4 READONLY,
@stopTimeSec int,
@distanceMeter int = 0,
@durationSec int = 0,
@trafficTimeSec int = 0,
@extraFare int = 0,
@startCalcTime datetime2(7)
)
As
begin
	declare @movingTimeSec int = @durationSec - @stopTimeSec
	if(@durationSec = 0)
	BEGIN
		set @durationSec = 1
	end
	declare @startStCode int = 0

	declare @oLat numeric(18,6)
	declare @oLng numeric(18,6)

	select top 1 @oLat = lat,@oLng = lng from @addresses;
	
	set @startStCode = [dbo].[Node_FindSt](@oLat,@oLng,1,@companyCode)

	declare @tariffCode int
	declare @incomePrice numeric(18,2) = 0
	declare @pricePerKM numeric(18,2) = 0
	declare @pricePerMovingMin numeric(18,2) = 0
	declare @pricePerStoppingMin numeric(18,2) = 0
	declare @pricePerTrafficMin numeric(18,2) = 0
	declare @nightFrom int
	declare @nightTo int

	declare @c_distancePrice numeric(18,2) 
	declare @c_movingPrice numeric(18,2) 
	declare @c_stoppingPrice numeric(18,2) 
	declare @c_trafficPrice numeric(18,2) 
	declare @c_totalPrice numeric(18,2) 
	declare @roundedNumber int 

	if(isnull(@carDegree,0) = 0 )
		select @carDegree = MAX(Degree) from carType

	select
	@tariffCode = tid,
	@incomePrice = incomePrice,
	@pricePerKM = pricePerKM,
	@pricePerMovingMin = pricePerMovingMin,
	@pricePerStoppingMin = pricePerStoppingMin,
	@pricePerTrafficMin = pricePerTrafficMin,
	@roundedNumber  = roundNumber
	from tblTariff
	where (classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0) or (isnull(@carClass,0)) = 0)
	and (degree=(isnull(@carDegree,0)) or (isnull(degree,0)=0))
	and (lineCode=isnull(@lineCode,0) or isnull(@lineCode,0)=0)
	and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
	and ((@startStCode>=fromSt)and(@startStCode<=toSt) or @startStCode = 0)
 	and (endTime > GETDATE() or endTime is null)
	and (startTime < GETDATE())
	and (archiveTime is null or archiveTime > getDate());


	Create Table #tmpPrice(
			FilledAmountInInterval numeric(18,2),
			pricePerUnit numeric(18,2),
			priceType int,
			startValue numeric(18,2),
			endValue numeric(18,2)
	)
	insert into #tmpPrice
	select FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue from  [Node_CalcPrice_DistanceMeter](@tariffCode,@distanceMeter)
	union all 
	select FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue from  [Node_CalcPrice_MovingSec](@tariffCode,@movingTimeSec)
	union all 
	select FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue from  [Node_CalcPrice_StoppingSec](@tariffCode,@stopTimeSec)
	union all 
	select FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue from  [Node_CalcPrice_TrafficSec](@tariffCode,@trafficTimeSec)
	union all
	select 1 FilledAmountInInterval,@incomePrice as pricePerUnit,5 as priceType,1 startValue,1 endValue  -- incomingPrice

	select @c_distancePrice = sum(FilledAmountInInterval*pricePerUnit) from #tmpPrice where priceType = 1
	select @c_movingPrice = sum(FilledAmountInInterval*pricePerUnit) from #tmpPrice where priceType = 2
	select @c_stoppingPrice = sum(FilledAmountInInterval*pricePerUnit) from #tmpPrice where priceType = 3
	select @c_trafficPrice = sum(FilledAmountInInterval*pricePerUnit) from #tmpPrice where priceType = 4


	declare @lastDestSt int = 0
	select top 1 @lastDestSt = [dbo].[Node_FindSt](@oLat,@oLng,1,@companyCode)  from  @addresses
	order by rowId desc

	---------------------------------------------------------------------------------
	--محاسبه اولیه مبلغ سفر
	select @c_totalPrice = sum(FilledAmountInInterval*pricePerUnit) from #tmpPrice 

	---------------------------------------------------------------------------------
	--محاسبه افزایش یا کاهش قیمت سفر
	
	declare @c_sumPricePersent numeric(18,2)
	
	declare @incrementPrice numeric(18,2) = 0;
	with v1 as (
		select fromValue,toValue,price,conditionCode from tblTariffRules 
		where tId = @tariffCode 
		and priceType = 4
	), v2 as (
		select 
		*,
		case when conditionCode = 1 then @distanceMeter
		when conditionCode = 2 then @movingTimeSec/60
		when conditionCode = 3 then @stopTimeSec/60
		when conditionCode = 4 then @trafficTimeSec/60
		when conditionCode = 5 and @lastDestSt > 0 then @lastDestSt
		when conditionCode = 6 then cast(substring(dbo.Node_2Time(@startCalcTime),1,2) as int) 
		else null 
		end as calcValue
		from  v1
	)
	insert into #tmpPrice
	select (case when price > 200 or price < -200 then price else  
		case when conditionCode = 6 then 
			dbo.Node_CalcPrice_V5_PriceInRange(fromValue,toValue,@startCalcTime,@durationSec,@c_totalPrice,price)
		else
			@c_totalPrice / 100 * price 
		end 
	end) ,(case when price > 200 or price < -200 then 1 else price end),7,fromValue,toValue from  v2
	where 
	 (
		 (conditionCode <> 6 and (isnull(fromValue,0) <= calcValue and ( isnull(toValue,0) = 0 or tovalue >= calcValue)))
		 or
		 (conditionCode = 6 and dbo.Node_CalcPrice_V5_PersentInRange(fromValue,toValue,@startCalcTime,@durationSec) > 0)
	 ) and
	 calcValue is not null
	order by calcValue asc

	select @c_sumPricePersent = sum(FilledAmountInInterval) from #tmpPrice
	where priceType = 7

	set @c_totalPrice = @c_totalPrice + isnull(@c_sumPricePersent,0)


	----------------------------------------------------------------------------------
	--محاسبه حداقل کرایه
	declare @minPrice numeric(18,2) = 0;
	with v1 as (
		select fromValue,toValue,price,conditionCode from tblTariffRules 
		where tId = @tariffCode 
		and priceType = 5
	), v2 as (
		select 
		*,
		case when conditionCode = 1 then @distanceMeter
		when conditionCode = 2 then @movingTimeSec/60
		when conditionCode = 3 then @stopTimeSec/60
		when conditionCode = 4 then @trafficTimeSec/60
		when conditionCode = 5 and @lastDestSt > 0 then @lastDestSt
		when conditionCode = 6 then cast(substring(dbo.Node_2Time(getDate()),1,2) as int) 
		else null 
		end as calcValue
		from  v1

	)
	select @minPrice = price from  v2
	where 
	 (
		 (conditionCode <> 6 and (isnull(fromValue,0) <= calcValue and ( isnull(toValue,0) = 0 or tovalue > calcValue)))
		 or
		 (conditionCode = 6 and dbo.Node_CalcPrice_V5_PersentInRange(fromValue,toValue,@startCalcTime,@durationSec) = 100)
	 ) and
	 calcValue is not null
	order by calcValue asc

	if(@c_totalPrice < @minPrice)
	begin
		set @c_totalPrice = @minPrice
	end
	----------------------------------------------------------------------------------
	--محاسبه قیمت ثابت

	declare @staticPrice numeric(18,2) = 0;
	with v1 as (
		select fromValue,toValue,price,conditionCode from tblTariffRules 
		where tId = @tariffCode 
		and priceType = 3
	), v2 as (
		select 
		*,
		case when conditionCode = 1 then @distanceMeter
		when conditionCode = 2 then @movingTimeSec/60
		when conditionCode = 3 then @stopTimeSec/60
		when conditionCode = 4 then @trafficTimeSec/60
		when conditionCode = 5 and @lastDestSt > 0 then @lastDestSt
		when conditionCode = 6 then cast(substring(dbo.Node_2Time(getDate()),1,2) as int) 
		else null 
		end as calcValue
		from  v1

	)
	select @staticPrice = price from  v2
	where 
	 (
		 (conditionCode <> 6 and (isnull(fromValue,0) <= calcValue and ( isnull(toValue,0) = 0 or tovalue >= calcValue)))
		 or
		 (conditionCode = 6 and dbo.Node_CalcPrice_V5_PersentInRange(fromValue,toValue,@startCalcTime,@durationSec) = 100)
	 ) and
	 calcValue is not null
	order by calcValue asc
	if(@staticPrice>0)
	begin
		delete from #tmpPrice where priceType <> 3 
		insert into #tmpPrice (FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue ) values (1,@staticPrice,6,0,0)
		set @c_totalPrice = @staticPrice + isnull(@c_stoppingPrice,0)
	end
	----------------------------------------------------------------------------------
	--افزایش یا کاهش مبلغ از ورودی
	set @extraFare = isnull(@extraFare,0)
	if(@extraFare<100 and @extraFare > -100)
		set @c_totalPrice=floor( @c_totalPrice + (@c_totalPrice * @extraFare /100)  )
	else
		set @c_totalPrice=floor(@c_totalPrice + @extraFare)
 

	----------------------------------------------------------------------------------	
	--weather condition
	 declare @grade int 
	 select @grade = isnull(grade,0) from tblWeatherConditions where
	 startTime < getDate() and
	 (archiveTime is null or archiveTime > getDate()) and
	 ((isnull(fromStCode,0) <= @startStCode and (isnull(toStCode,0) = 0 or toStCode >= @startStCode)))

	 order by wId desc
	 declare @redStatusPercent int ,
			@orangeStatusPercent int

	 select  @redStatusPercent = isnull(redStatusPercent,0),
			@orangeStatusPercent = isnull(orangeStatusPercent,0)
	 from savabet 



	 declare  @weatherConditionPercent int = 0
	 if @grade = 2
		set @weatherConditionPercent = @redStatusPercent

	 if @grade = 1
		set @weatherConditionPercent = @orangeStatusPercent

	 if @weatherConditionPercent<>0
	 begin
		declare @incresePrice numeric(18,2) =  floor(@c_totalPrice/100*isnull(@weatherConditionPercent,0))
		set @c_totalPrice = @c_totalPrice+ @incresePrice
		insert into #tmpPrice (FilledAmountInInterval,pricePerUnit,priceType,startValue,endValue ) values (@incresePrice,@weatherConditionPercent,7,0,0)
	end
	----------------------------------------------------------------------------------
	--رند کردن مبلغ

	set @c_totalPrice =  ROUND(isnull(@c_totalPrice,0) , -1* (isnull(@roundedNumber,0)+1))
	
	declare @tpCode int
	INSERT INTO [dbo].[tblTripPrice]
           (
           [distancePrice]
           ,[movingPrice]
           ,[trafficPrice]
           ,[stopTimePrice]
           ,[increasePrice]
           ,[staticPrice]
           ,[minPrice]
		   ,finalPrice )
     VALUES
           (@c_distancePrice
           ,@c_movingPrice
           ,@c_trafficPrice
           ,@c_stoppingPrice
           ,@c_sumPricePersent
           ,@staticPrice
           ,@minPrice
		   ,@c_totalPrice)

	set @tpCode = @@identity
 

 	INSERT INTO [dbo].[tblTripPriceDetails]
           ([tpCode]
           ,[pricePerUnit]
           ,[amount]
           ,[priceType]
		   ,startValue
		   ,endValue)
	select
	@tpCode,
	pricePerUnit,
	FilledAmountInInterval,
	priceType,startValue,endValue
	from #tmpPrice

    
	return @tpCode

end

