Create FUNCTION [dbo].[GetLastKhodId] (@taxi int)
RETURNS int  AS  
BEGIN 
    Declare @Result int
    select top 1  @Result =  isnull (carid,0) 
	from carkhat 
	where Khat2=@taxi  
	--and KhatId=dbo.getBisimLine()   
	order by isnull(ToDate,'1999/01/01') desc
    Return  isnull(@Result,0) 
END