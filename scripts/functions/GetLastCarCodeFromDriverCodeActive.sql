Create  FUNCTION [dbo].[GetLastCarCodeFromDriverCodeActive] (@driverCode int)
RETURNS int  AS  
BEGIN 
Declare @Result int

    select top 1  @Result =  isnull (carid,0) 
	from carkhat 
	where Khat2=@driverCode and len( ltrim( rtrim( isnull(ToDate,'') )))<>10
	order by FromDate desc
    Return  isnull(@Result,0) 
END


