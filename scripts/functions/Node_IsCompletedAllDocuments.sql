Create FUNCTION [dbo].[Node_IsCompletedAllDocuments] (@CarCode int,@DriverCode int,@SmartCode int)  
RETURNS int
AS  
BEGIN 
declare @Sum int = 0
declare @count int = 0
declare @status bit = 0

select @Sum = count(*)
from tblDocTypes 
where dbo.Node_GetDocumentStatus(id,@CarCode,@DriverCode,@SmartCode) = 1
and isOptional = 0
and isActive = 1


select @count = count(*) from tblDocTypes 
where 
isOptional = 0
and isActive = 1

if (@Sum=@count)
begin
	set @status = 1
end

return @status


END
