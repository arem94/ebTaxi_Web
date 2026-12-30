create  function [dbo].[CalcPriceByStationCodeAll](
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
@classCar int=0,  
@stCode int=0 ,
@traffic int = 0,
@pricingType int=0,
@stCodeDest int=0 ,
@stCodeDest2 int=0 
)
RETURNS  numeric(18,0)
As
begin
  declare @price numeric(18,0)		    -- from origin to first dest		
  declare @dist1 float				    -- from origin to first dest        meter
  declare @dist2 float					-- from first dest to second dest   meter
  declare @sumDist float			    --									meter
  declare @baseprice numeric(18,0)
  declare @pricePerMeter numeric(18,6)			-- price per meter	in city				
  declare @outCityPrice numeric(18,6)			-- price per meter	out city				
  declare @returnPercent int			-- return price percent
  declare @pricePerMin int				-- price per min					
  declare @freeDistance int				--									meter
  declare @boundray1 int
  declare @boundray2 int 
  declare @boundray3 int
  declare @boundrayPercent1 int
  declare @boundrayPercent2 int
  declare @boundrayPercent3 int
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
  declare @minPriceDay numeric(18,0)
  declare @minPriceNight numeric(18,0)
  declare @isNight int=0
  declare @roundNumber int=3
  declare @firstKm int
  declare @priceFirstKm numeric(18,0)
  declare @inCityDisyance int=0
  declare @outCityDisyance int=0
  declare @inCityDisyanceTemp int=0
  declare @EndpriceFirstKm numeric(18,0)=0
  declare @EndpricePerMeter numeric(18,6)=0	
  declare @EndoutCityPrice numeric(18,6)=0	
  declare @distanceAll int
  declare @curHour int
  declare @staticPrice numeric(18,0)=0
  declare @toArea int=0
  declare @toAreaType tinyint=0
  declare @parkingPrice numeric(18,0)
  declare @startStation int=0
  declare @endStation int=0
  declare @tId int
  declare @isStaticPrice int =0
  declare @ExtraPriceStation int =0


      select top 1  
	  @tId =tid,
	  @baseprice=isnull(incomePrice,0),
	  @pricePerMeter=cast(isnull(pricePerKM,0) as numeric(18,2)) / 1000 ,
	  @returnPercent=isnull(returnServicePerc,0), 
	  @pricePerMin=isnull(pricePerStopingMin,0), 
	  @freeDistance=isnull(freeDistance,0) ,
	  @percentSecondPathFromStartPrice  = isnull(percentSecondPathFromStartPrice,0), 
	  @extraLoadPrice  = isnull(extraLoad,0), 
	  @extraPassengerPrice  = isnull(extraPassenger,0), 
	  @outCityPrice= cast(isnull(outCityPrice,0) as numeric(18,0)) / 1000   ,
	  @distanceCity=isnull(distanceCity,0),
	  @coolerPrice=isnull(coolerPrice,0),
	  @weatherAddedPercentCustomer=isnull(weatherAddedPercent,0),
	  @increasePersentNight  = isnull(increasePersentNight,0), 
	  @startNightFirst  = isnull(nightFrom,0), 
	  @endNightFirst  = isnull(nightTo,0), 
	  @minPriceDay=isnull(minPriceDay,0),
	  @minPriceNight=isnull(minPriceNight,0),
	  @roundNumber=isnull(roundNumber,3),
	  @firstKm=isnull(firstKm,0),
	  @priceFirstKm=cast(isnull(priceFirstKm,0) as numeric(18,0)) /1000  ,  --  isnull(priceFirstKm,0)
	  @staticPrice=isnull(staticPrice,0),
	  @toArea=isnull(toArea,0),
	  @toAreaType=isnull(toAreaType,0),
	  @parkingPrice=isnull(parkingPrice,0),
      @startStation=isnull(startStation,0),
      @endStation=isnull(endStation,0)
	  from CarClassTaximeter where (classCode=(isnull(@classCar,0)) or (isnull(@classCar,0)=0))
	  and(isnull(toArea,0))<>0
	  and toArea in(isnull(@stCode,0),isnull(@stCodeDest,0),isnull(@stCodeDest2,0))
	  and((isnull(@stCode,0)=0)or( (@stCode>=startStation)and(@stCode<=endStation) ))
	  and ( (@pricingType=0) or(
	  ((@pricingType=1) and (ISNULL(useInTaximeter,0)=1))
	  or
	  ((@pricingType=2) and (ISNULL(useInAppSevice,0)=1))
	  or
	  ((@pricingType=3) and (ISNULL(useInCallSevice,0)=1))
	  )
      )

	  if (@tId<>0)
	  begin
	    set @isStaticPrice=1
	    if (@toAreaType=0)
		begin
		  set  @price = @staticPrice
		end
		else
		begin
		  if (@toAreaType=1) and(@toArea=@stCode)
		  begin
		    set  @price = @staticPrice
		  end
		  else
		  if ((@toAreaType=2) and((@toArea=@stCodeDest)or(@toArea=@stCodeDest2)) )
		  begin
		    set  @price = @staticPrice
		  end
		end

	  end
	  else
	  begin
		  select top 1  
		  @baseprice=isnull(incomePrice,0),
		  @pricePerMeter=cast(isnull(pricePerKM,0) as numeric(18,2)) / 1000 ,
		  @returnPercent=isnull(returnServicePerc,0), 
		  @pricePerMin=isnull(pricePerStopingMin,0), 
		  @freeDistance=isnull(freeDistance,0) ,
		  @percentSecondPathFromStartPrice  = isnull(percentSecondPathFromStartPrice,0), 
		  @extraLoadPrice  = isnull(extraLoad,0), 
		  @extraPassengerPrice  = isnull(extraPassenger,0), 
		  @outCityPrice= cast(isnull(outCityPrice,0) as numeric(18,0)) / 1000   ,
		  @distanceCity=isnull(distanceCity,0),
		  @coolerPrice=isnull(coolerPrice,0),
		  @weatherAddedPercentCustomer=isnull(weatherAddedPercent,0),
		  @increasePersentNight  = isnull(increasePersentNight,0), 
		  @startNightFirst  = isnull(nightFrom,0), 
		  @endNightFirst  = isnull(nightTo,0), 
		  @minPriceDay=isnull(minPriceDay,0),
		  @minPriceNight=isnull(minPriceNight,0),
		  @roundNumber=isnull(roundNumber,3),
		  @firstKm=isnull(firstKm,0),
		  @priceFirstKm=cast(isnull(priceFirstKm,0) as numeric(18,0)) /1000  ,  --  isnull(priceFirstKm,0)
		  @staticPrice=isnull(staticPrice,0),
		  @toArea=isnull(toArea,0),
		  @toAreaType=isnull(toAreaType,0),
		  @parkingPrice=isnull(parkingPrice,0),
		  @startStation=isnull(startStation,0),
		  @endStation=isnull(endStation,0)
		  from CarClassTaximeter where (classCode=(isnull(@classCar,0)) or (isnull(@classCar,0)=0))
		  and(isnull(toArea,0))=0
		  and((isnull(@stCode,0)=0)or( (@stCode>=startStation)and(@stCode<=endStation) ))
		  and ( (@pricingType=0) or(
		  ((@pricingType=1) and (ISNULL(useInTaximeter,0)=1))
		  or
		  ((@pricingType=2) and (ISNULL(useInAppSevice,0)=1))
		  or
		  ((@pricingType=3) and (ISNULL(useInCallSevice,0)=1))
		  )
		  )
	  set @isNight=dbo.IsNightTimeEnd(@startNightFirst,@endNightFirst)

	  set @distanceAll= (isnull(@distance1,0)+isnull(@distance2,0)+(isnull(@extraKm,0)))
  
	  if @distanceCity=0 
		set @distanceCity=30000

	  if @distanceAll<=@distanceCity 
	  begin
		set @inCityDisyance=@distanceAll
		set @inCityDisyanceTemp=@distanceAll
		set @outCityDisyance=0
	  end
	  else
	  begin
		set @inCityDisyance=@distanceCity
		set @inCityDisyanceTemp=@distanceCity
		set @outCityDisyance=@distanceAll-@distanceCity
	  end
	  if @freeDistance<>0
		set @inCityDisyanceTemp=@inCityDisyanceTemp-@freeDistance
  
	  if @firstKm<>0
	  begin
		if @inCityDisyanceTemp>@firstKm
		begin
		  set @EndpriceFirstKm=@firstKm*@priceFirstKm
		  set @inCityDisyanceTemp=@inCityDisyanceTemp-@firstKm 
		end
		else
		begin
		  set @EndpriceFirstKm=@inCityDisyanceTemp*@priceFirstKm
		  set @inCityDisyanceTemp=0 
		end
	  end
	  if @inCityDisyanceTemp<>0 and @pricePerMeter<>0
	  begin
		set @EndpricePerMeter=@inCityDisyanceTemp*@pricePerMeter
	  end 
	  if @outCityDisyance<>0
	  begin
		set @EndoutCityPrice=@outCityDisyance*@outCityPrice
	  end

	  set @price = @baseprice
  
	  if @EndpriceFirstKm<>0
	  begin
		set @price=@price+@EndpriceFirstKm
	  end
      
	  if @EndpricePerMeter<>0
	  begin
		set @price=@price+@EndpricePerMeter
	  end
	  if @EndoutCityPrice<>0
	  begin
		set @price=@price+@EndoutCityPrice
	  end

  end

  if @extraPassenger=1   -- extra passenger
  begin
    if(@extraPassengerPrice>100)
    begin
	    set @price = @price+@extraPassengerPrice
    end
    else
    begin
    	set @price = @price+ (@price / 100 * @extraPassengerPrice)
    end
  end
  if @extraLoad=1   -- extra load
  begin
    if(@extraLoadPrice>100)
    begin
	    set @price = @price+@extraLoadPrice
    end
    else
    begin
    	set @price = @price+ (@price / 100 * @extraLoadPrice)
    end
  end

  if @backToOrigin=1
  begin
	  set @price = @price+(@returnPercent*@price/100)
  end

  /*************************stopTime*****************************/

  set @price = @price+(isnull(@stopTime,0)*@pricePerMin)
  set @price = @price+(isnull(@traffic,0)/60*@pricePerMin)
	
  /*************************rounded****************************/

  if (  @increasePersentNight <>0 )
  begin
	if  (@isNight=1)
       set @price=floor(@price+( @price*(@increasePersentNight+@weatherAddedPercentCustomer)/100)  )
  end
  else
  begin
     set @price=floor(@price+( @price*(@weatherAddedPercentCustomer)/100)  )
  end
  if @cooler=1
  begin
	  set @price = @price+isnull(@coolerPrice,0)
  end
  if @isNight=0
  begin
    if @price<@minPriceDay 
      set  @price=@minPriceDay
  end
  else
  begin
    if @price<@minPriceNight 
      set  @price=@minPriceNight
  end
 
  set @price=isnull(@price,0)+isnull(@extraFare,0)+isnull(@parkingPrice,0) 

  if (@isStaticPrice=0 )
  begin
    if (@stCode<>@stCodeDest)
	begin
		if (@stCode<>0)
		begin
		  select @ExtraPriceStation=isnull(differencePriceInSource,0) from Stations where stid=@stCode
		  if @ExtraPriceStation>100
		  begin
			set @price=@price+@ExtraPriceStation
		  end 
		  else
		  begin
			set @price=@price+FLOOR(@ExtraPriceStation*@price/100)
		  end 
		end
		if (@stCodeDest<>0)
		begin
		  select @ExtraPriceStation=isnull(differencePriceInDestination,0) from Stations where stid=@stCodeDest
		  if @ExtraPriceStation>100
		  begin
			set @price=@price+@ExtraPriceStation
		  end 
		  else
		  begin
			set @price=@price+FLOOR(@ExtraPriceStation*@price/100)
		  end 
		end
		if (@stCodeDest2<>0)
		begin
		  select @ExtraPriceStation=isnull(differencePriceInDestination,0) from Stations where stid=@stCodeDest2
		  if @ExtraPriceStation>100
		  begin
			set @price=@price+@ExtraPriceStation
		  end 
		  else
		  begin
			set @price=@price+FLOOR(@ExtraPriceStation*@price/100)
		  end 
		end
     end
  end

  set @price=FLOOR((@price)/10)
  set @price=ROUND(@price,-@roundNumber)
  return   @price 
end


