Create function [dbo].[CalcPriceByStation](
@stopTime int,
@userCode varchar(11),
@backToOrigin tinyint,
@distance1 int,
@distance2 int,
@extraKm   int =0,
@extraPassenger int =0,
@extraLoad int =0,
@extraDistance int =0,            
@extraFare int =0,   
@cooler int =0,
@claasCar int=0  ,
@traffic int = 0,
@parking int=0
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
  declare @percentSecondPathFromStartPrice tinyint
  declare @extraLoadPrice numeric(18,0)
  declare @extraPassengerPrice numeric(18,0)			
  declare @coolerPrice numeric(18,0)			
  declare @increasePersentNight int			
  declare @startNightFirst int			
  declare @endNightFirst int			
  declare @distanceCity int
  declare @Cid int
  declare @weatherAddedPercentCustomer int
  declare @roundedNumber int
  declare @weatherConditionCode int
  declare @weatherConditionPercent int
  declare @parkingPrice numeric(18,0)

	  --select 
	  --@baseprice=isnull(baseprice,0),
	  --@pricePerMeter=cast(isnull(inCityPrice,0) as numeric(18,0)) /1000 ,
	  --@returnPercent=isnull(returnServicePerc,0), 
	  --@pricePetMin=isnull(stopTimePrice,0), 
	  --@freeDistance=isnull(freeKM,0)*1000 ,
	  --@percentSecondPathFromStartPrice  = isnull(percentSecondPathFromStartPrice,0), 
	  --@extraLoadPrice  = isnull(extraLoadPrice,0), 
	  --@extraPassengerPrice  = isnull(extraPassengerPrice,0), 
	  --@outCityPrice=cast(isnull(outCityPrice,0) as numeric(18,0)) /1000   ,
	  --@distanceCity=isnull(distanceCity,0),
	  --@coolerPrice=isnull(coolerPrice,0),
	  --@weatherAddedPercentCustomer=isnull(weatherAddedPercentCustomer,0)
	  --from CarClassCalcPrices where classCode=isnull(@claasCar,0)
	  
	  
	select 
	@baseprice=isnull(incomePrice,0),
	@pricePerMeter=cast(isnull(pricePerKM,0) as numeric(18,0)) /1000 ,
	@returnPercent=isnull(returnServicePerc,0), 
	@pricePetMin=isnull(pricePerStopingMin,0), 
	@freeDistance=isnull(freeDistance,0)*1000 ,
	@percentSecondPathFromStartPrice  = isnull(percentSecondPathFromStartPrice,0), 
	@extraLoadPrice  = isnull(extraLoad,0), 
	@extraPassengerPrice  = isnull(extraPassenger,0), 
	@outCityPrice=cast(isnull(outCityPrice,0) as numeric(18,0)) /1000   ,
	@distanceCity=isnull(distanceCity,0),
	@coolerPrice=isnull(coolerPrice,0),
	@weatherAddedPercentCustomer=isnull(weatherAddedPercent,0),
	@increasePersentNight  = isnull(increasePersentNight,0), 
	@startNightFirst  = isnull(nightFrom,0), 
	@endNightFirst  = isnull(nightTo,0) ,
	@roundedNumber = isnull(roundNumber,0),
	@weatherConditionCode = isnull(weatherConditionCode,0),
	@parkingPrice = isnull(parkingPrice,0)
	from CarClassTaximeter 
	where (classCode=(isnull(@claasCar,0)) or (isnull(@claasCar,0)=0))
	--  and((isnull(@stCode,0)=0)or( (@stCode>=startStation)and(@stCode<=endStation) ))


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

  /*************************rounded****************************/
  -- rounded price
  declare @eatenPrice numeric(18,0)
  set @eatenPrice=@price %  1000 	
  if @eatenPrice<250
     set @eatenPrice=0
  else if @eatenPrice>=250 and @eatenPrice<750
     set @eatenPrice=500
  else
     set @eatenPrice=1000
  set @price=floor(@price /  1000  )*1000+@eatenPrice
  
  if (  @increasePersentNight <>0 )
  begin
    declare @curHour int
	set @curHour=cast(substring(dbo.GetServerTime(),1,2) as int)
	if  (@curHour>=@startNightFirst)  or(@curHour<=@endNightFirst)
       set @price=floor(@price+( @price*(@increasePersentNight+@weatherAddedPercentCustomer)/100)  )
  end
  else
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
 return  ROUND( (isnull(@price,0)+floor(isnull(@extraFare,0)/10)) * dbo.GetCurrencyExchangeRate(), -1* @roundedNumber)

end




