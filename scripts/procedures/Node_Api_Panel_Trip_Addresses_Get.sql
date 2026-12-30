Create proc [dbo].[Node_Api_Panel_Trip_Addresses_Get]
@tripCode int
AS
BEGIN
    select *,t2.mCityId as cityCode,t2.mCityName as cityName, t2.centerLat as centerLat,t2.centerLon as centerLng  from (
		select top 100 fullAddress,lat,lng,areaName as neighbourhood,orderRow,duration,distance
		,stCode as addressCode,opCode,user04 as  opName ,insertTime 
		from tblTripAddresses 
		left outer join tblCustAddresses on caId = custAddressCode
		left outer join ManageTaxi.dbo.Users on opCode = user01

		where tripCode = @tripCode
		and isnull(tblTripAddresses.isArchive,0) = 0

	) as t1 
	OUTER APPLY (
		SELECT TOP 1 *
		FROM MapCities d 
		ORDER BY dbo.DistanceFast(lat,lng,centerLat,centerLon) desc
	) t2

	order by orderRow
end