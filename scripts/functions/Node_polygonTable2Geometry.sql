Create function [dbo].[Node_stationPolygon2Geometry](@stCode int)
returns geometry
as
begin
	declare @result geometry

	declare @count int = 0
	declare @polygon varchar(max) = '' 
	select @polygon=@polygon+(FORMAT(lat, '##.######')+' '+FORMAT(lng, '##.######'))+','  from stationPolygon where stCode = @stCode
	select top 1 @polygon=@polygon+(FORMAT(lat, '##.######')+' '+FORMAT(lng, '##.######')) from stationPolygon where stCode = @stCode

	if len(rtrim(ltrim(isnull(@polygon,'')))) < 3
		return null

	set @polygon = 'POLYGON(('+@polygon+'))'
	set @result = geometry::STPolyFromText(@polygon, 4326)
	

	return @result.MakeValid() 

end
