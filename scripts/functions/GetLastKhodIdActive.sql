Create FUNCTION [dbo].[GetLastKhodIdActive] (@taxi int)
RETURNS int  AS  
BEGIN 
Declare @Result int

    select top 1  @Result =  isnull (carid,0) from carkhat where Khat2=@taxi
	--and KhatId=dbo.getBisimLine() 
    and len(rtrim(isnull(carkhat.ToDate,'')))<10
	order by FromDate desc
   Return  isnull(@Result,0) 

END