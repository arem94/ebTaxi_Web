Create function [dbo].[Node_stCode2geometry](@stCode int)
returns geometry
as
begin

	declare @points addressModel

	insert into @points (lat,lng)
	select lat,lng from StationPolygon where stCode =@stCode

	DECLARE @polygon1 geometry;
	declare @polygon varchar(max) = '' 
	select @polygon=@polygon+(FORMAT(lat, '##.######')+' '+FORMAT(lng, '##.######'))+','  from @points 
	select top 1 @polygon=@polygon+(FORMAT(lat, '##.######')+' '+FORMAT(lng, '##.######')) from @points
	if len(rtrim(ltrim(isnull(@polygon,'')))) = 0
		return null

	set @polygon = 'POLYGON(('+@polygon+'))'

	set @polygon1 = geometry::STPolyFromText(@polygon, 4326).MakeValid()

	return @polygon1

end
