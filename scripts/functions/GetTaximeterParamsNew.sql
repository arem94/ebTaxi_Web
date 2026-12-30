Create  function [dbo].[GetTaximeterParamsNew](@contId int,@taxiCode int)
RETURNS   varchar(max)
As
begin
    declare @minPriceday numeric(18,0)
    declare @minPriceNight numeric(18,0)
    declare @increasePersentDay Float 
	declare @increasePersentNight Float
	declare @incomePrice numeric(18, 0) 
	declare @pricePerKM numeric(18, 0) 
	declare @pricePerStopingMin numeric(18, 0) 
	declare @pricePerMovingMin numeric(18, 0) 
	declare @extraPrice numeric(18, 0) 
	declare @freeDistance int 
	declare @freeStopTime int 
	declare @freeMoveTime int 
	declare @roundNumber int 
	declare @refreshNumber int 
	declare @startNightFirst int 
	declare @endNightFirst int 
	declare @startNightSecond int 
	declare @endNightSecond int
	declare @increasePersent float
	declare @firstKm	int
	declare @priceFirstKm numeric(18,0) 

   declare @otherTaximeter int
   select top 1 @otherTaximeter=contid from contactstemp where ContId<>@ContId and Status =1 and Finished=0 and PUGDate is not null and  taxicode=@taxicode
   if isnull(@otherTaximeter,0)=0 
     set @otherTaximeter=0
   else
     set @otherTaximeter=1
   if(@otherTaximeter=1)
   begin
     declare @tstatus int
	 select top 1 @tstatus=TaxiMetr from Savabet
	 if isnull(@tstatus,0)=0
	   set @otherTaximeter=0 
   end
	select @minPriceDay=isnull(minPriceday,0),
			@minPriceNight=isnull(minPriceNight,0),
			@increasePersentDay=(isnull(cast(increasePersentDay as float),0)+100)/100,
			@increasePersentNight=(isnull(cast( increasePersentNight as float),0)+100)/100,
			@incomePrice=isnull(incomePrice,0),
			@pricePerKM=ISNULL(pricePerKM,0) ,
			@pricePerStopingMin =isnull(pricePerStopingMin,0),
			@pricePerMovingMin = isnull(pricePerMovingMin,0),
			@freeDistance=isnull(freeDistance,1),
			@freeStopTime=isnull(freeStopTime,1),
			@freeMoveTime = isnull(freeMoveTime,0),
			@roundNumber =isnull(roundNumber,0),
			@refreshNumber = isnull(refreshNumber,0) ,
			@startNightFirst = isnull(startNightFirst,0) ,
			@endNightFirst= isnull(endNightFirst,0) ,
			@startNightSecond= isnull(startNightSecond,0), 
			@endNightSecond= isnull(endNightSecond,0) ,
			@firstKm = isnull(firstKm,0) ,
			@priceFirstKm =isnull(priceFirstKm,0)
	 from savabet
declare @minFare numeric(18,0) = 0
select 
	@minFare= isnull(minFare,0)
  ,@extraPrice = isnull(extraFare,0)
  from Contacts
  where ContId = @contId

  set @minPriceday = (case WHEN @minPriceday>@minFare THEN @minPriceday else @minFare end)
  set @minPriceNight = (case WHEN @minPriceNight>@minFare THEN @minPriceNight else @minFare end)

  declare @isNight tinyint
  select @isNight = dbo.isNightTime()

  
  set @increasePersent = (case WHEN @isNight=0 THEN @increasePersentDay else @increasePersentNight end)

  return (select					
	(case WHEN @isNight=0 THEN @minPriceday else @minPriceNight end) as minPrice,
	cast((@increasePersent*100)-100 as int) as increasePersent,
	cast(@incomePrice*@increasePersent as int) as incomePrice,
	cast(@pricePerKM*@increasePersent as int) as pricePerKM,
	cast(@pricePerStopingMin*@increasePersent as int) as pricePerStopingMin,
	cast(@pricePerMovingMin*@increasePersent as int) as pricePerMovingMin,
	@freeDistance as freeDistance,
	@freeStopTime as freeStopTime,
	@freeMoveTime as freeMoveTime,
	@roundNumber as roundNumber,
	@extraPrice as extraPrice,
	@refreshNumber as refreshNumber,
	@isNight as isNight,
	@firstKm as firstKm,
	@priceFirstKm as priceFirstKm,
	@otherTaximeter as otherTaximeter


	 for json path,without_array_wrapper)
	 
    

end

go

create function [dbo].[GetTaximeterParams]()
RETURNS   varchar(max)
As
begin
    declare @minPriceday numeric(18,0)
    declare @minPriceNight numeric(18,0)
    declare @increasePersentDay Float 
	declare @increasePersentNight Float
	declare @incomePrice numeric(18, 0) 
	declare @pricePerKM numeric(18, 0) 
	declare @pricePerStopingMin numeric(18, 0) 
	declare @pricePerMovingMin numeric(18, 0) 
	declare @freeDistance int 
	declare @freeStopTime int 
	declare @freeMoveTime int 
	declare @roundNumber int 
	declare @refreshNumber int 
	declare @startNightFirst int 
	declare @endNightFirst int 
	declare @startNightSecond int 
	declare @endNightSecond int
	declare @increasePersent float
	declare @firstKm	int
	declare @priceFirstKm numeric(18,0) 
	
	select @minPriceDay=isnull(minPriceday,0),
			@minPriceNight=isnull(minPriceNight,0),
			@increasePersentDay=(isnull(cast(increasePersentDay as float),0)+100)/100,
			@increasePersentNight=(isnull(cast( increasePersentNight as float),0)+100)/100,
			@incomePrice=isnull(incomePrice,0),
			@pricePerKM=ISNULL(pricePerKM,0) ,
			@pricePerStopingMin =isnull(pricePerStopingMin,0),
			@pricePerMovingMin = isnull(pricePerMovingMin,0),
			@freeDistance=isnull(freeDistance,1),
			@freeStopTime=isnull(freeStopTime,1),
			@freeMoveTime = isnull(freeMoveTime,0),
			@roundNumber =isnull(roundNumber,0),
			@refreshNumber = isnull(refreshNumber,0) ,
			@startNightFirst = isnull(startNightFirst,0) ,
			@endNightFirst= isnull(endNightFirst,0) ,
			@startNightSecond= isnull(startNightSecond,0), 
			@endNightSecond= isnull(endNightSecond,0) ,
			@firstKm = isnull(firstKm,0) ,
			@priceFirstKm =isnull(priceFirstKm,0)
	 from savabet

	 select top 1 @minPriceDay=isnull(minPriceday,0),
			@minPriceNight=isnull(minPriceNight,0),
			@increasePersentDay=(isnull(cast(increasePersentDay as float),0)+100)/100,
			@increasePersentNight=(isnull(cast( increasePersentNight as float),0)+100)/100,
			@incomePrice=isnull(incomePrice,0),
			@pricePerKM=ISNULL(pricePerKM,0) ,
			@pricePerStopingMin =isnull(pricePerStopingMin,0),
			@pricePerMovingMin = isnull(pricePerMovingMin,0),
			@freeDistance=isnull(freeDistance,1),
			@freeStopTime=isnull(freeStopTime,1),
			@freeMoveTime = isnull(freeMoveTime,0),
			@roundNumber =isnull(roundNumber,0),
			@refreshNumber = isnull(refreshNumber,0) ,
			@startNightFirst = isnull(nightFrom,0) ,
			@endNightFirst= isnull(nightTo,0) ,
			@startNightSecond= isnull(nightFrom,0), 
			@endNightSecond= isnull(nightTo,0) ,
			@firstKm = isnull(firstKm,0) ,
			@priceFirstKm =isnull(priceFirstKm,0)
			 from  CarClassTaximeter

  declare @isNight tinyint
  select @isNight = dbo.isNightTime()

  
  set @increasePersent = (case WHEN @isNight=0 THEN @increasePersentDay else @increasePersentNight end)

  return (select					
	(case WHEN @isNight=0 THEN @minPriceday else @minPriceNight end) as minPrice,
	cast((@increasePersent*100)-100 as int) as increasePersent,
	cast(@incomePrice*@increasePersent as int) as incomePrice,
	cast(@pricePerKM*@increasePersent as int) as pricePerKM,
	cast(@pricePerStopingMin*@increasePersent as int) as pricePerStopingMin,
	cast(@pricePerMovingMin*@increasePersent as int) as pricePerMovingMin,
	@freeDistance as freeDistance,
	@freeStopTime as freeStopTime,
	@freeMoveTime as freeMoveTime,
	@roundNumber as roundNumber,
	@refreshNumber as refreshNumber,
	@isNight as isNight,
	@firstKm as firstKm,
	@priceFirstKm as priceFirstKm
	 for json path,without_array_wrapper)
	 
    

end
