Create FUNCTION [dbo].[Node_DriverCode2LineCode] (@driverCode int)
RETURNS Varchar(11)  AS  
BEGIN 
	Declare @Result varchar(11)

    select  top 1  @Result =  KhatId
	from carkhat 
	where Khat2=@driverCode  
	order by isnull(ToDate,'1999/01/01') desc
    Return  isnull(@Result,0) 
END