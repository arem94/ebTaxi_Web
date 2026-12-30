    Create FUNCTION [dbo].[Node_CanEditDoc] (@DocTypeId int,@CarCode int,@DriverCode int,@SmartCode int)  
RETURNS bit
AS  
BEGIN 
declare @count int = 0
declare @lastStatus int = 0
declare @status bit = 0
select @lastStatus = StatusId
from  [dbo].[tblUserDocs] 
where @CarCode = CarCode 
and @DriverCode = DriverCode 
and SmartCode = @SmartCode 
and @DocTypeId = DocTypeId
order by Id
select @count = count(*) from  [dbo].[tblUserDocs] where @CarCode = CarCode and @DriverCode = DriverCode and SmartCode = @SmartCode and @DocTypeId = DocTypeId

if (@lastStatus=-1 or @count = 0)
begin
	set @status = 1
end

return @status


END