select caId,
    lat,
    lng,
    t2.mCityId as cityCode,
    areaName as neighbourhood,
    dbo.Node_FindSt(lat,lng,1,1) as neighbourhoodCode,
    t2.centerLat neighbourhoodLat,
    t2.centerLon neighbourhoodLng,
    distance as distanceMeter,
    duration as durationTimeSec,
    traffic as trafficTimeSec,
    fullAddress,
    '' as findAddress,
    orderRow 
from  tblTripAddresses
left outer join tblCustAddresses on custAddressCode = caId
OUTER APPLY (
	SELECT TOP 1 *
	FROM MapCities d 
	ORDER BY dbo.DistanceFast(lat,lng,centerLat,centerLon) desc
) t2
where isNUll(tblTripAddresses.isArchive,0) = 0
and tripCode = @tripCode