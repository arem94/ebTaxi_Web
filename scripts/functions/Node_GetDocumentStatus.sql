Create  FUNCTION [dbo].[Node_GetDocumentStatus] (@DocTypeId int,@CarCode int,@DriverCode int,@SmartCode int)  
RETURNS int
AS  
BEGIN 

declare @lastStatus int = 0

select top 1 @lastStatus = statusId
from  [dbo].[tblUserDocs] 
where CarCode = @CarCode 
and DriverCode = @DriverCode
and SmartCode = @SmartCode 
and DocTypeId = @DocTypeId
order by Id desc
return @lastStatus

END
