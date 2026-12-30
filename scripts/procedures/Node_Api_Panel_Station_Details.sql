Create proc [dbo].[Node_Api_Panel_Station_Details]
(@stCode int,@userCode int,@companyCode int)
as
BEGIN
	SELECT stCode,ltrim(rtrim(khiaban)) streetDesc,fard odd,zoj even 
	FROM [StationSharh] 
	WHERE StCode = @stCode

	select stName,lat,long as lng,dist as radius from Stations where stId= @stCode

	DECLARE @dayPolygon geometry;
	DECLARE @nightPolygon geometry;
	select @dayPolygon = dayPolygon,@nightPolygon = nightPolygon from stations where stId = @stCode
	SELECT lat,lng,@stCode as stCode FROM dbo.Node_Geometry2Points(@nightPolygon);

end