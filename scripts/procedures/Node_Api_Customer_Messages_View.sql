Create proc [dbo].[Node_Api_Customer_Messages_View]
	@userCode int,
	@phoneNumber varchar(11)

AS
BEGIN

	select
		id as Id,
		isnull(name,'') as [title],
		isnull(description,'') as [content],
		isnull(picUrl,'') as [picUrl],
		isnull(webLinkUrl,'') as [webLinkUrl],
		isnull(startDate,'') as [date],
		cast(startTime as varchar(5)) as [time],
		prioroty as [priority],
		isnull([bulletinTypeCode], 0) as [type]
	from Bulletin
	where forCustomers=1
		and(dbo.GetServerDate()+dbo.GetServerTime()>=startDate+startTime)
		and(dbo.GetServerDate()+dbo.GetServerTime()<=endDate+endTime)
	order by id desc



END




