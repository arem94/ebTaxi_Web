Create function [dbo].[Node_AddNightPercent2Price](@price numeric(18,0),@startTripTime datetime2(7) ,@endTripTime datetime2(7))
RETURNS  numeric(18,0)
As
begin


	declare @increasePersentNight int = 25		
	declare @increasePersentDay int = 0		

	declare @startNightHour char(2) =FORMAT(22, '00') 
	declare @endNightHour char(2) = FORMAT(6, '00') 

	
 	declare @yesterday varchar(10) =  dbo.Node_2ShamsiDate(dateAdd(DAY,-1,getDate()))
	declare @today varchar(10) = dbo.Node_2ShamsiDate(getDate())
	declare @tommaro varchar(10) = dbo.Node_2ShamsiDate(dateAdd(DAY,1,getDate()))

	declare @currentHour int = cast(substring(dbo.GetServerTime(),1,2) as int)


	declare @duration int = abs(datediff(Second,@endTripTime,@startTripTime))
	if(isnull(@duration,0) = 0)
		set @duration = 1

	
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

	declare @sign int =1
	if @startTripTime > @startNightTime
	begin
		set @sign = -1
	end

	if (@outNightDuration > 0 and @inNightDuration > 0)
	begin
		set @price=floor(@price+@sign*( (@price * @persentInNightTime / 100) * @increasePersentNight /100)  )
	end


	return  ROUND(isnull(@price,0) ,-3)
end
