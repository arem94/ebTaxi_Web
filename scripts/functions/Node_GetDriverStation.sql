Create FUNCTION [dbo].[Node_GetDriverStation]  (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @stationCode int = null
	declare @result int = 1
	select @stationCode = stationCode 
	from stregisterTemp  
	where  StrOutDate is null 
		and TaxiCode=@driverCode

	if(isnull(@stationCode,0)=0)
		set @result = 0
	else
		set @result = @stationCode
	return @result
END

