Create proc [dbo].[Node_Api_Panel_IO_Point_SearchOffline]
@searchTerm varchar(50),
@userCode int,
@oStCode int
as
begin
	select
	d1Address as address,

	d1Address as title,
	'افلاین' as region,

	avg(d1Lat) as lat,
	avg(d1Lng) as lng,
	avg(distance1) as distance,
	avg(duration1) as duration,
	900 as traffic
	from  tblTripRequestTemp

	where --oStCode = @oStCode and
	d1Address like '%'+@searchTerm+'%'
	group by d1Address


end
