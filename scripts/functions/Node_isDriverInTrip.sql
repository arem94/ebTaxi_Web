Create FUNCTION [dbo].[Node_isDriverInTrip]  (@driverCode int)
RETURNS int AS  
BEGIN 
	declare @result int = 0
	declare @yesterday char(10) = dbo.Node_2ShamsiDate(dateAdd(day,-2,getDate()))

	select top 1 @result=contid
	from ContactsTemp
	where taxicode=@driverCode 
	and KhodroCode=dbo.Node_DriverCode2carCode(@driverCode)
	and status=1 
	and isnull(Finished,0)=0 
	and ContDate > @yesterday

	if(isnull(@result,0)=0)
		set @result = 0
	return @result
END


