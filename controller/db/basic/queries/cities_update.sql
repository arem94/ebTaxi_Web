update mapCities 
set mCityName = @cityName,
	centerLat = @centerLat,
	centerLon = @centerLng,
	limitZoneType = @limitZoneType,
	stRegZoneType = @stRegZoneType,
	startStation = @startStation,
	endStation = @endStation
where mCityId = @cityCode