Create proc [dbo].[Node_Api_Driver_Station_Polygon]
 @stCode int = 0

AS
BEGIN

	DECLARE @dayPolygon geometry;
	DECLARE @nightPolygon geometry;
	declare @isNight int = dbo.Node_IsNightTime()
	select @dayPolygon = dayPolygon,@nightPolygon = nightPolygon from stations where stId = @stCode

	if @isNight = 1 
	begin
		if(@nightPolygon is not null)
			SELECT lat,lng FROM dbo.Node_Geometry2Points(@nightPolygon);
		else
			select nightLat as lat,nightLon lng,distanceNight as radius from Stations where stId= @stCode
		end
	else
	begin
		if(@dayPolygon is not null)
			SELECT lat,lng FROM dbo.Node_Geometry2Points(@dayPolygon);
		else
			select lat,long lng,dist as radius from Stations where stId= @stCode
	end

end