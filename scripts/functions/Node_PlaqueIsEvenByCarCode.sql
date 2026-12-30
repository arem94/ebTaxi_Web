Create FUNCTION [dbo].[Node_PlaqueIsEvenByCarCode]  (@carCode int)
RETURNS int AS  
BEGIN 
	declare @isEven int
	select @isEven = case when (p3%10)%2 = 0 then 1 else 0 end from  Khodro where id = @carCode

	return @isEven
END

