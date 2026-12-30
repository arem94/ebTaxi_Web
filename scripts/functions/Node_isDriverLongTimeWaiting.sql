Create FUNCTION [dbo].[Node_isDriverLongTimeWaiting](@driverCode int)  
RETURNS int
AS  
BEGIN 

	declare @enableNightStation int=0
	declare @curTime varchar(8)
	declare @nightStStartTime varchar(8)
	declare @nightStEndTime varchar(8)

	declare @DriverLongTimeWaiting int = 0
	select @DriverLongTimeWaiting = isnull(driverLongTimeWaiting,300) from Savabet
	declare @resutl bit = 0
	declare @diffmin int = dbo.[Node_DriverWaitingTimeSt](@driverCode)
	

	select top 1 @enableNightStation = isnull(enableNightStation,0)
	,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
	,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
	 from savabet

	 set @curTime=dbo.GetServerTime()
	 if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
	 begin
		set @DriverLongTimeWaiting = 45
	 end

	if @diffmin >= @DriverLongTimeWaiting and @DriverLongTimeWaiting <> 0 
		set @resutl = 1
	
	return @resutl

END

