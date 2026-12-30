Create FUNCTION [dbo].[Node_getDriverTurn]  (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @result int = 0
	
	select @result = (select top 1 row 
	from (
		select row_number() over (order by regTime) as row,TaxiCode --تمام رااننده هاي ايستگاه  
		from stregisterTemp b 
		where StrOutDate is null 
		and StationCode=a.StationCode
	) c where taxiCode = a.TaxiCode)
	from stregisterTemp a  
	where  StrOutDate is null 
	and TaxiCode=@driverCode

	return @result
END
