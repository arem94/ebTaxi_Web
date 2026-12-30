Create proc [dbo].[Node_Api_Panel_Car_Location]
as
begin
	select 
	lat as lat,
	lon as lng,
	taxiCod as driverCode,
	speed,
	bearing
	from Lastlatlon 
	where dbo.DiffMin(r_time,dbo.GetServerTime())<5 and r_date=dbo.GetServerDate()
		and LatFloat > 20

end