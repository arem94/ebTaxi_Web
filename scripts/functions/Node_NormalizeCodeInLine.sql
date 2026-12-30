Create  FUNCTION [dbo].[Node_NormalizeCodeInLine] (@lineId int,@driverCode int)  
RETURNS int
AS  
BEGIN 
  declare @newCode int
  declare @newCodestr int
  declare @preCode Int 
  set @newCode=@driverCode
  select top 1 @preCode = preCodeDriver from  khat where KhCode = @lineId 
  if isnull(@preCode,0)<>0 
  begin
    set @newCodestr=cast(@preCode as varchar(7))+cast(@DriverCode as varchar(7))
	set @newCode=cast(@newCodestr as int) 
  end
  
return @newCode
END

