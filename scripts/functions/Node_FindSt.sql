Create FUNCTION [dbo].[Node_FindSt](@lat float , @lng float,@type int ,@companyCode int=1)
returns  smallint as
begin 
	
	--zoneType 0 = station Register and exit
	--zoneType 1 = calcPrice and distribution trip

	declare @nSt int = null
	declare @polygonSt int = null
	declare @radiusSt int = null

	if(@lat is not null and @lng is not null and isnumeric(@lat) = 1 and ISNUMERIC(@lng) = 1)
	begin	
		select top 1 @polygonSt = stId 
		from (select top 30 * from  stations  order by dbo.DistanceFast(@lat,@lng,lat,Long) asc) a 
		where companyCode=isnull(@companyCode,1)
		and dbo.Node_isLocationInPolygonSt(stId,@lat,@lng) = 1


		select top 1 @radiusSt = stId 
		from (select top 30 * from  stations  order by dbo.DistanceFast(@lat,@lng,lat,Long) asc) a 
		where companyCode=isnull(@companyCode,1)
		and dbo.Node_isLocationInRadiusSt(stId,@lat,@lng) = 1

	end

	declare @limitZoneType int
	declare @stRegZoneType int 
	declare @zoneType int = 0
	select top 1 @limitZoneType = limitZoneType,@stRegZoneType = stRegZoneType from MapCities order by dbo.DistanceFast(centerLat,centerLon,@lat,@lng) asc

	if(@type=0)
		set @zoneType = @stRegZoneType
		
	if(@type=1)
		set @zoneType = @limitZoneType

	if(@zoneType=0)
	begin
		set @nSt = @radiusSt
	end

	if(@zoneType=1)
	begin
		set @nst = @polygonSt
	end

	if(@zoneType=2)
	begin
		set @nst = @polygonSt
		if isnull(@nst ,0) = 0
		begin
			set @nSt = @radiusSt
		end
	end
	

	declare @chCode int = null
	declare @notFindStCode int 
	select @chCode = operatorChangeStChanel from Savabet 
	select @notFindStCode= isnull(fromSt,ToSt) from  chanels
	where chId = @chCode

	return isnull(@nSt,@notFindStCode);
end