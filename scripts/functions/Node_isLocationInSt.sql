Create function [dbo].[Node_isLocationInSt](@stCode int,@lat float,@lng float,@zoneType int)
returns bit
as
begin
	declare @result bit = 0
	declare @isInPolygon bit = 0
	declare @isInRadius bit = 0

	set @isInPolygon = dbo.Node_isLocationInPolygonSt(@stCode,@lat,@lng)
	set @isInRadius = dbo.Node_isLocationInRadiusSt(@stCode,@lat,@lng)

	if(@zoneType = 10)
		select top 1 @zoneType = stRegZoneType from  mapCities order by  dbo.DistanceFast(@lat,@lng,centerLat,centerLon) asc

	if(@zoneType = 11)
		select top 1 @zoneType = limitZoneType from  mapCities order by  dbo.DistanceFast(@lat,@lng,centerLat,centerLon) asc


	if(@zoneType = 0 and @isInRadius = 1)
	begin
		set @result = 1
	end


	if(@zoneType = 1 and @isInPolygon = 1)
	begin
		set @result = 1
	end

	if(@zoneType = 2 and (@isInPolygon = 1 or @isInRadius = 1))
	begin
		set @result = 1
	end

	return @result
end