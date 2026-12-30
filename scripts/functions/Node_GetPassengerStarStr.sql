Create FUNCTION [dbo].[Node_GetPassengerStarStr]  (@tripCount int)
RETURNS varchar(100)  AS  
BEGIN 
	return (case when @tripCount > 200 then 'مشترک طلایی' 
				 when @tripCount > 100 then 'مشترک نقره ای' 
				 when @tripCount > 10 then 'مشترک برنزی' 
				 else NULL end )
END
