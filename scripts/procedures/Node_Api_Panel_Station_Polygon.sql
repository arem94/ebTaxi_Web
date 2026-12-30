Create proc [dbo].[Node_Api_Panel_Station_Polygon]
 @stCode int = 0,
 @isNight tinyint = 0

AS
BEGIN
	DECLARE @dayPolygon geometry;
	DECLARE @nightPolygon geometry;

	select @dayPolygon = dayPolygon,@nightPolygon = nightPolygon from stations where stId = @stCode

	if @isNight = 1 
	begin
		SELECT lat,lng FROM dbo.Node_Geometry2Points(@nightPolygon);
	end
	else
	begin
		SELECT lat,lng FROM dbo.Node_Geometry2Points(@dayPolygon);
	end
	
end



