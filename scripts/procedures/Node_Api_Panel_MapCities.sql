Create  procedure [dbo].[Node_Api_Panel_MapCities]
@userCode int
as
BEGIN
	select
	mcityName as cityName,
	centerLat,
	centerLon as centerLng,
	rightLat,
	rightLon as rightLng,
	letfLat as leftLat,
	leftLon as leftLng
	from MapCities
	
END

