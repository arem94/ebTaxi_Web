Create proc [dbo].[Node_Api_Core_Trip_Notify_Waiting]
as
begin

	declare @twoMinAgo dateTime2(7) = dateadd(Minute,-2,getDate());
	declare @twoMinAgoTime char(8) = dbo.Node_2Time(@twoMinAgo);
	declare @twoMinAgoDate char(10) = dbo.Node_2ShamsiDate(@twoMinAgo); 	


	With Cte1 As (
		select top 1000 *
		from Contacts 
		order by contid desc
	)

	UPDATE Cte1
	SET arrivedTime = getDate()
	where taxiCode > 0 
			and status = 1
			and arrivedTime is null 
			and SendDate >= @twoMinAgoDate
			and seenTime <= @twoMinAgoTime




	DECLARE @UpdatedTrips TABLE (tripCode int);

	With Cte As (
		select top 1000 *
		from Contacts 
		order by contid desc
	)

	UPDATE Cte
	SET seenTime = dbo.Node_2Time(getDate())
	,offAlarm = 1
	OUTPUT inserted.contid INTO @UpdatedTrips  -- خروجی در متغیر جدولی ریخته می‌شود
	where taxiCode > 0 
			and status = 1
			and seenTime is null 
			and SendDate >= @twoMinAgoDate
			and sendTime <= @twoMinAgoTime
	SELECT * FROM @UpdatedTrips;




end