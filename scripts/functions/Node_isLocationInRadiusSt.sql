Create function [dbo].[Node_isLocationInRadiusSt](@stCode int,@lat float,@lng float)
returns bit
as
begin
	declare @result bit = 0
	declare @isNight bit = dbo.Node_isNightTime() 
	select @result=1
	from Stations 
	where StId=@stCode
	and isnull(lat,'')<>'' 
	and
	(
		(@isNight = 0 and dbo.Distance(@lat,
						@lng,
						cast(replace(lat,'/','.') as numeric(18,6)),
						cast(replace(long,'/','.')as numeric(18,6)) 
						)<=Dist
		)
		or
		(@isNight = 1 and dbo.Distance(@lat,
						@lng,
						cast(replace(isnull(nightLat,lat),'/','.') as numeric(18,6)),
						cast(replace(isnull(nightLon,Long),'/','.')as numeric(18,6)) 
						)<=distanceNight
		)
	)
	return @result
end