Create FUNCTION [dbo].[Node_GetPassengerStar]  (@tripCount int)
RETURNS varchar(100)  AS  
BEGIN 
	return (case when @tripCount > 200 then 3 
				 when @tripCount > 100 then 2 
				 when @tripCount > 10 then 1
				 else 0 end )
END
