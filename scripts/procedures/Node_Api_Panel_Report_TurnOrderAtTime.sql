Create  Proc [dbo].[Node_Api_Panel_Report_TurnOrderAtTime] (@atTime datetime2(7),@stCode int)  
AS  
BEGIN 

	declare @inDate char(10) =  dbo.Node_2ShamsiDate(@atTime) 
	declare @inTime char(8) = dbo.Node_2Time(@atTime)
	declare @taxiCode varchar(max)

	select  taxiCode as driverCode,ROW_NUMBER()  over (order by regTime) as turnOver ,strInTime  as inTime from StRegister 
	where StrInDate <= @inDate
	and StrInTime <= @inTime
	and StationCode = @stCode
	and isnull(StrOutDate,@inDate) >= @inDate
	and isnull(StrOutTime,@inTime) >= @inTime


END
