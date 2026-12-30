Create FUNCTION [dbo].[Node_TurnOrderAtTime] (  @inDate char(10),@inTime char(8) ,@stCode int)  
RETURNS varchar(max)
AS  
BEGIN 
	declare @taxiCode varchar(max)

	select @taxiCode = STRING_AGG(taxiCode,',' ) WITHIN GROUP (ORDER BY regTime ) from StRegister 
	where StrInDate <= @inDate
	and StrInTime <= @inTime
	and StationCode = @stCode
	and isnull(StrOutDate,@inDate) >= @inDate
	and isnull(StrOutTime,@inTime) >= @inTime

	Return @taxiCode

END