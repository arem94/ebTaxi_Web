Create FUNCTION [dbo].[Node_TripDistanceFromLatLon](@tripCode BIGINT)
RETURNS FLOAT
AS
BEGIN
	declare @sendTime char(8)
	declare @fromTime char(8)
	declare @toTime char(8)

	declare @pugTime char(8)
	declare @arrivedTime datetime2(7)
	select 
	--@driverCode = taxiCode ,
	--@fromDate = contDate,
	@pugTime = pugTime,-- isnull(pugTime, dbo.Node_2time(dateAdd(minute,4,sendTime))),
	@arrivedTime = arrivedTime,
	@toTime = isnull(finishTime,dbo.Node_2time(getDate())) 
	from  ContactsTemp  where contid = @tripCode

	
	if(datediff(minute,dbo.Node_2Time(@arrivedTime), @pugTime) > 3)
	begin
		set @fromTime = dbo.Node_2Time(@arrivedTime)
	end
	else
	begin
		set @fromTime = @pugTime
	end

	declare @duration int 
	select @duration =  datediff(minute,@sendTime,@toTime)


    DECLARE @total_distance FLOAT;
		select @total_distance= sum (distance ) from (SELECT
						id,lat,lon,r_time,
						dbo.distanceFast(
							LAG(lat) OVER (ORDER BY id),
							LAG(lon) OVER (ORDER BY id),
							lat,
							lon
						) as distance
		            FROM EbLatLon.dbo.latlon
					WHERE tripCode =@tripCode
					and cast(lat as  float) > 0
					and r_time > @fromTime
					) as a

	   where distance<1000

	if(@total_distance > (@duration * 500))
		set @total_distance = (@duration * 500)

    RETURN @total_distance;
END