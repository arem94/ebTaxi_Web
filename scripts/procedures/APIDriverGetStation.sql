Create proc [dbo].[APIDriverGetStation]
AS
BEGIN
	select(  select 
		StId as stationCode,
		Lat as lat,
		Long as lng,
		(select count(stid) as tedad from Stations  left outer join StRegisterTemp on(StationCode=StId) 
		      where StId=StId and StrOutDate is null  and  StrIndate is not null and s.StId=Stations.stid) as driverCount
	from Stations  s
	where lat is not null and 
	long is not null and
	rtrim(ltrim(lat)) <> '' and 
	rtrim(ltrim(long)) <> ''  and
	isnull(displayForDriver,1)=1
	order by StId
 for json path) res
 end     
