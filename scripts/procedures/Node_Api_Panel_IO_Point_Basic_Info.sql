Create proc [dbo].[Node_Api_Panel_IO_Point_Basic_Info]
 @companyCode int,
 @lineCode int,
 @userCode int
AS
BEGIN
	declare @defStCode int,@defLineCode int
	select @defStCode= defStCode,@defLineCode = lineCode from  tblUsers where [uId] = @userCode 

	select lat,Long as lng,stName,lineCode,stId as stCode 
	from Stations
	inner join Khat on lineCode = Khat.KhCode
	where 
	(isnull(@companyCode,0) = 0 or Stations.companyCode = @companyCode) 
	and (isnull(@defLineCode,0) = 0 or lineCode = @defLineCode)
	and (isnull(@defStCode,0) = 0 or stId = @defStCode)

	select 
	className,classId as classCode from  CarClass
	where isActive=1



	select
	lat,lng from  MapCityArea
	where mCityCode = 1

end

