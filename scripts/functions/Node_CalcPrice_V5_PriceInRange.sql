Create function [dbo].[Node_CalcPrice_V5_PriceInRange](
@fromTime int,
@toTime int,
@startCalc datetime2(7),
@durationSec int,
@price numeric(18,2),
@changePrice numeric(18,2)
)
RETURNS  numeric(18,2)
As
begin

	declare @startHour char(2) =FORMAT(@fromTime, '00') 
	declare @endHour char(2) = FORMAT(@toTime, '00') 

 	declare @yesterday varchar(10) =  dbo.Node_2ShamsiDate(dateAdd(DAY,-1,@startCalc))
	declare @today varchar(10) = dbo.Node_2ShamsiDate(@startCalc)
	declare @tommaro varchar(10) = dbo.Node_2ShamsiDate(dateAdd(DAY,1,@startCalc))

	declare @currentHour int = cast(substring(dbo.Node_2Time(@startCalc),1,2) as int)

	declare @startTripTime datetime2(7) = @startCalc
	declare @endTripTime datetime2(7) = DateADD(SECOND,@durationSec,@startTripTime)
	
	declare @startTime datetime2(7) = dbo.Node_2DateTime(@today,concat(@startHour,':00:00'))
	declare @endTime datetime2(7) =  dbo.Node_2DateTime(@today,concat(@endHour,':00:00'))

	if(@startHour > @endHour)
	begin

		set @startTime = dbo.Node_2DateTime(@today,concat(@startHour,':00:00'))
		set @endTime = dbo.Node_2DateTime(@tommaro,concat(@endHour,':00:00'))
		if(@endHour>@currentHour)
		begin

			set @startTime = dbo.Node_2DateTime(@yesterday,concat(@startHour,':00:00'))
			set @endTime =  dbo.Node_2DateTime(@today,concat(@endHour,':00:00'))
		end
	end


	declare @inTimeDuration int = 0
	declare @outTimeDuration int = @durationSec

	declare 
		  @fromSTrip2STime int = dateDiff(second,@startTripTime,@startTime)
		, @fromETrip2STime int = dateDiff(second,@endTripTime,@startTime)
		, @fromSTrip2ETime int = dateDiff(second,@startTripTime,@endTime)
		, @fromETrip2ETime int = dateDiff(second,@endTripTime,@endTime)

	if (@fromSTrip2STime>0 and @fromETrip2STime<0 and @fromSTrip2ETime>0 and @fromETrip2ETime>0)
	begin
		set @outTimeDuration = dateDiff(second,@startTripTime,@startTime)
		set @inTimeDuration = dateDiff(second,@startTime,@endTripTime)
	end
	else if (@fromSTrip2STime<0 and @fromETrip2STime<0 and @fromSTrip2ETime>0 and @fromETrip2ETime>0)
	begin
		set @inTimeDuration = @durationSec
		set @outTimeDuration = 0

	end
	else if (@fromSTrip2STime<0 and @fromETrip2STime<0 and @fromSTrip2ETime>0 and @fromETrip2ETime<0)
	begin
		set @inTimeDuration = dateDiff(second,@startTripTime,@endTime)
		set @outTimeDuration = dateDiff(second,@endTime,@endTripTime)
	end

	if(@durationSec=0)
		set @durationSec= 1
	declare @persentInTime int = cast ((@inTimeDuration/(cast(@durationSec as float)) *100) as int)

	declare @c_totalPrice numeric(18,2) = 0

	if(@changePrice<100 and @changePrice > -100)
		set @c_totalPrice=floor((@price * @persentInTime / 100) * @changePrice /100)  
	else
		set @c_totalPrice=floor(@changePrice * @persentInTime / 100)
 
	return @c_totalPrice

end

