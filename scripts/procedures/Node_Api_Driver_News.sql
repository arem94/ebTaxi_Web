Create   proc [dbo].[Node_Api_Driver_News]
@driverCode bigint = 0
,@carCode bigint = 0
,@smartCode bigint = 0
,@natCode char(10)
AS
BEGIN
	select 
    id as id,
	isnull(name,'') as [title],
	isnull(description,'') as [content],
	isnull(picUrl,'') as imageUrl,
	isnull(webLinkUrl,'') as link,
	prioroty as important
	from  Bulletin  
	where forDrivers=1 
	and(dbo.GetServerDate()+dbo.GetServerTime()>=startDate+startTime)
	and(dbo.GetServerDate()+dbo.GetServerTime()<=endDate+endTime)
	and isnull(startCode,0)<=@driverCode 
	and isnull(endCode,1000000) >= @driverCode
    order by id desc
end     

