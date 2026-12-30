Create  FUNCTION [dbo].[GetLineFromDriverCode] (@driverCode int)
RETURNS int  AS  
BEGIN 
Declare @Result int

    select  top 1 @Result =  isnull (khatid,0) from carkhat where Khat2=@driverCode
     order by crow desc

   Return @Result

END




