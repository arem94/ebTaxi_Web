Create FUNCTION [dbo].[Node_isAllowDriverTripStation] (@tripStCode int,@drvCode int)  
RETURNS int
AS  
BEGIN 
	declare @enableNightStation int=0
	declare @curTime varchar(8)
	declare @nightStStartTime varchar(8)
	declare @nightStEndTime varchar(8)
	declare @nightStCode int
	declare @nightStCode2 int	


	

	--بررسی فعال بودن ایستگاه شب
	select top 1 @enableNightStation= isnull(enableNightStation,0)
	,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
	,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
	 from savabet


	 if(@tripStCode=dbo.Node_GetDriverStation(@drvCode))
		return 1;
	 --در صورت فعال بودن ایستگاه شب به جای ایستگاه سفر به ایستگاه شب سفر برمیگردد
	if (@enableNightStation=1)
	begin
		set @curTime=dbo.GetServerTime()
		if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
		begin
			
			select 
			@nightStCode=isnull(nightStCode,0),
			@nightStCode2=isnull(nightStCode2,0) 
			from Stations 
			where StId=@tripStCode

			if(@nightStCode=dbo.Node_GetDriverStation(@drvCode))
				return 1
			if(@nightStCode2=dbo.Node_GetDriverStation(@drvCode))
				return 1
		end
	end
    Return 0
END