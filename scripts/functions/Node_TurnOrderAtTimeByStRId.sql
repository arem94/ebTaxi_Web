Create FUNCTION [dbo].[Node_TurnOrderAtTimeByStRId] (@stRegisterId int)  
RETURNS int
AS  
BEGIN 
	declare @taxiCode varchar(max)
	declare @stCode int
	declare @driverCode int
	declare @turnNo int

	declare @inTime char(8)  = null
	declare @inDate char(10) = null
	select
	@inDate = isnull(StrOutDate,StrInDate),
	@stCode = StationCode ,
	@inTime=isnull(StrOutTime,StrInTime),
	@driverCode = taxiCode 
	from  StRegister
	where StRId = @stRegisterId


	select @turnNo = turn from  (
	select taxiCode as driverCode,row_number() over (order by  regTime) as turn from StRegister 
	where StrInDate <= @inDate
	and StrInTime <= @inTime
	and StationCode = @stCode
	and isnull(StrOutDate,@inDate) >= @inDate
	and isnull(StrOutTime,dbo.getServerTime()) >= @inTime
	) as a where driverCode= @driverCode

	Return @turnNo

END