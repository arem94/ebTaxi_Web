Create FUNCTION [dbo].[Node_GetDocNote] (@DocTypeId int,@CarCode int,@DriverCode int,@SmartCode int)  
RETURNS nvarchar(500)
AS  
BEGIN 
declare @note nvarchar(500) = null
select top 1 @note = Note from  [dbo].[tblUserDocs] where @CarCode = CarCode and @DriverCode = DriverCode 
and SmartCode = @SmartCode  and @DocTypeId = DocTypeId
order by id desc
return @note
END
