
Create  proc [dbo].[Node_Api_Operator_News]
@opCode int
AS
BEGIN
    select 
    id as id,
	isnull(name,'') as [name],
	isnull(description,'') as [description],
	isnull(picUrl,'') as picUrl,
	isnull(webLinkUrl,'') as webLinkUrl,
	prioroty as important
	from  Bulletin  
	where forOperators=1
	and(dbo.GetServerDate()+dbo.GetServerTime()>=startDate+startTime)
	and(dbo.GetServerDate()+dbo.GetServerTime()<=endDate+endTime)
    order by id desc 
	
 end