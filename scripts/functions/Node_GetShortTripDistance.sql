Create FUNCTION [dbo].[Node_GetShortTripDistance]()  
RETURNS int
AS  
BEGIN 
	declare @internalDistance int = 0			
	select @internalDistance = internalDistance from  Savabet 
	
   Return isnull(@internalDistance,0)
END