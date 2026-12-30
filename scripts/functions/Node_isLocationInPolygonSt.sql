Create function [dbo].[Node_isLocationInPolygonSt](@stCode int,@lat float,@lng float)
returns bit
as
begin
	declare @result bit = 0
	declare @isNight bit = dbo.Node_isNightTime() 
	DECLARE @point geometry = geometry::Point(@lat,@lng, 4326)
	select @result = case when @isNight = 1 then nightPolygon.STIntersects(@point) else dayPolygon.STIntersects(@point) end from stations where stId = @stCode
	return @result
end