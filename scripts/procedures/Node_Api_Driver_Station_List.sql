Create proc [dbo].[Node_Api_Driver_Station_List]
@companyCode int=0,
@driverCode int =0,
@carCode int =0,
@smartCode int =0
AS
BEGIN
  select 
		StId as stCode,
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
	and (companyCode=@companyCode)
--	and ((@companyCode=0)or(companyCode=@companyCode))
--	and ((@lineCode=0)or(lineCode=@lineCode))
	order by StId

 end     

