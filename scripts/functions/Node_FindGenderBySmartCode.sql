
Create FUNCTION [dbo].[Node_FindGenderBySmartCode]  (@smartCode int)
RETURNS int AS  
BEGIN 
	declare @Gender int
	select @Gender = case when Jensiat = 1 then 1 else 0 end from  Drivers where ParNo = @smartCode

	return @Gender
END

