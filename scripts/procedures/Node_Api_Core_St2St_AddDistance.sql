Create procedure [dbo].[Node_Api_Core_St2St_AddDistance]
@fromStation int =0,
@toStation int =0,
@distance int =0,
@duration int =0
AS
BEGIN
    declare @id int


	declare @normalDistance int
    declare @trafficallDistance int
    declare @normalDurationTime int
    declare @trafficallDurationTime int


	select @id=Id
	,@normalDistance=isnull(normalDistance,0)
	,@trafficallDistance=isnull(trafficallDistance,0)
	,@normalDurationTime=isnull(normalDurationTime,0)
	,@trafficallDurationTime=isnull(trafficallDurationTime,0)
	 from StationsDistance where fromStation=@fromStation and toStation=@toStation
    
	if isnull(@id,0)=0
	begin
      INSERT INTO [dbo].[StationsDistance]
           ([fromStation]
           ,[toStation]
           ,[normalDistance]
           ,[trafficallDistance]
           ,[normalDurationTime]
           ,[trafficallDurationTime]
		   ,insertDate
		   ,insertTime
		   ,lastDistance
		   ,lastDurationTime
		   )
       VALUES
           (@fromStation
           ,@toStation
           ,@distance
           ,@distance
           ,@Duration
           ,@Duration
		   ,dbo.GetServerDate()
		   ,dbo.GetServerTime()
           ,@distance
           ,@Duration
		   )
	end
	else
	begin
	  if @trafficallDistance<@distance 
	    set @trafficallDistance=@distance
	
	  if @trafficallDurationTime<@duration 
	    set @trafficallDurationTime=@duration
       
	   update StationsDistance set trafficallDistance=@trafficallDistance,trafficallDurationTime=@trafficallDurationTime
	   ,editDate=dbo.GetServerDate(),editTime=dbo.GetServerTime(),lastDistance=@distance,lastDurationTime=@Duration
	   where id=@id
	end


	select 1 as res

end



