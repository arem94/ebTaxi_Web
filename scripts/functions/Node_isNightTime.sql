Create function [dbo].[Node_isNightTime]()
returns bit
as
begin
	declare @result bit = 0
	declare @enableNightStation int=0
	declare @nightStStartTime varchar(8)
	declare @nightStEndTime varchar(8)
	declare @curTime varchar(8)

	select top 1 @enableNightStation= isnull(enableNightStation,0)
	,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
	,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
    from savabet

	if (@enableNightStation=1)
	begin
	  set @curTime=dbo.GetServerTime()
	  if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
	  begin
		set @result = 1
	  end
	end

	return @result

end