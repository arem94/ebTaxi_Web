Create proc [dbo].[Node_Api_Operator_Cities]
@opCode int
AS
BEGIN
	select mCityName as cityName,mCityId as cityCode,centerLat,centerLon as centerLng from MapCities

END



