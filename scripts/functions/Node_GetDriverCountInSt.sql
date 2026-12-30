Create FUNCTION [dbo].[Node_GetDriverCountInSt] (@stCode int)
RETURNS int
AS
BEGIN
	declare @todayDate char(10) = dbo.Node_2ShamsiDate(DateAdd(day ,-1,GetDate()))
	declare @driverCountInSt int = 0
	select @driverCountInSt = count(*) from StRegister where stationCode = @stCode and StrOutDate is null and StrInDate >= @todayDate

    RETURN @driverCountInSt
END