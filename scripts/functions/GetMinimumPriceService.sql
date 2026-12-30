Create FUNCTION [dbo].[GetMinimumPriceService](@serviceId int=null)
RETURNS numeric(18,0)
AS
BEGIN
   declare @resulte numeric(18,0)=0

   declare @minPriceDay numeric(18,0)
   declare @minPriceNight numeric(18,0)
   declare @minFareService numeric(18,0)
   
   declare @startNightFirst int
   declare @endNightFirst int
   declare @startNightSecond int
   declare @endNightSecond int
   declare @CurHour int

   declare @CurDate char(10)
   declare @CurTime char(8)


   set @CurDate='1400/06/02'--dbo.GetServerDate()
   set @CurTime='21:01:00'--dbo.GetServerTime()

   declare @isnightMode int
   set @isnightMode=0
   declare @stCode int
   select @stCode=stCode from Contacts where contiD = @serviceId

   select @minPriceDay=isnull(minPriceDay,0),@minPriceNight=isnull(minPriceNight,0)
         ,@startNightFirst=isnull(startNightFirst,0),@endNightFirst=isnull(endNightFirst,0)
         ,@startNightSecond=isnull(startNightSecond,0),@endNightSecond=isnull(endNightSecond,0)
		 from Savabet
  declare @isAppTrip tinyint = 0 
  select @isAppTrip = (case when UserId = 0 then 1 else 0 end) from Contacts where ContId = @serviceId

  select @minPriceDay=isnull(minPriceDay,0),@minPriceNight=isnull(minPriceNight,0) from CarClassTaximeter
   where startStation<=@stCode and endStation>=@stCode
   and (
		(useInCallSevice = 1 and @isAppTrip = 0) 
		or (useInAppSevice = 1 and @isAppTrip = 1)
   )

   set @resulte=@minPriceDay
   

   if (  (@minPriceNight<>0) 
   and (@endNightFirst<>0) 
   and (@endNightSecond<>0) )
   begin
	   set @CurHour=cast(  (substring (@CurTime,1,2)) as int)
	   if cast(  (substring (@CurDate,6,2)) as int)<7 
	   begin
         if ((@startNightFirst<>0)and(@startNightFirst<=@CurHour))
		   set @isnightMode=1
         if (@endNightFirst>@CurHour)
		   set @isnightMode=1
	   end
	   else
	   begin
         if ((@startNightSecond<>0)and(@startNightSecond<=@CurHour))
		   set @isnightMode=1
         if (@endNightSecond>@CurHour)
		   set @isnightMode=1
	   end
   end
  
   if (@isnightMode=1)	
     set @resulte=@minPriceNight                     
  
   if isnull(@serviceId,0)<>0 
   begin
     select @minFareService=isnull(minfare,0) from Contacts where ContId=isnull(@serviceId,0)
	 if (isnull(@minFareService,0)>@resulte)
	   set @resulte=isnull(@minFareService,0)
   end

   return @resulte

END

