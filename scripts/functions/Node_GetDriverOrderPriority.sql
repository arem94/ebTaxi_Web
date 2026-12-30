Create FUNCTION [dbo].[Node_GetDriverOrderPriority]  (@driverCode int)
RETURNS nVarchar(500) AS  
BEGIN 
	declare @result nVarchar(500) = 0
	declare @stCode int = dbo.Node_GetDriverStation(@driverCode) 
	select 
	@result = String_Agg(taxiCode,',') WITHIN GROUP (ORDER BY regTime asc) 
	from stregisterTemp 
	where StrOutDate is null 
	and StationCode > 0 
	and StationCode=@stCode
	
	return isnull(@result,'')
END

