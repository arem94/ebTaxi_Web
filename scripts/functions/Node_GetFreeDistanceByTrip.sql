Create FUNCTION [dbo].[Node_GetFreeDistanceByTrip] (@stationCode int,@tripCode int)
RETURNS int  AS  
BEGIN 
  declare @stationDistance int
  declare @savabetDistance int
  declare @NightDistance int
  declare @Result int
  declare @enableNightStation int=0
  declare @nightStaionIsActive int=0
  declare @nightStCode int
  declare @nightStCode2 int
  declare @nightStStartTime varchar(8)
  declare @nightStEndTime varchar(8)
  declare @curTime varchar(8)





  select @stationDistance=isnull(freeServiceDistance,0) from Stations where StId=@stationCode

  select top 1 @savabetDistance=isnull(FreeSerDistance,0),@NightDistance=isnull(nightFreeDistanceInc,0)
     ,@enableNightStation= isnull(enableNightStation,0) 
	,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
	,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
    from savabet



  if (@stationDistance<>0 )
    set @Result=@stationDistance
  else
    set @Result=@savabetDistance

  select top 1 @Result = 1500 from  tblTripAlarm 
	where tripCode = @tripCode
	and sendTo is not null
	and policy = 'F1'
	order by id desc


  select top 1 @Result = 2500 from  tblTripAlarm 
	where tripCode = @tripCode
	and sendTo is not null
	and policy = 'F2'
	order by id desc
	
	
  if (@enableNightStation=1)
  begin
	set @curTime=dbo.GetServerTime()
	if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
	begin
	  set @nightStaionIsActive=1
	end
  end
  
  if @nightStaionIsActive=1
  begin
    if @NightDistance>100 
	  set @Result=@Result+@NightDistance
    else
	  set @Result=@Result+floor((@Result*@NightDistance)/100)
  end
  Return isnull(@Result,3000)
END

