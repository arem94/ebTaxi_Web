Create  FUNCTION [dbo].[Node_GetAgentTypeStr]  (@agenType int)
RETURNS varchar(50)  AS  
BEGIN 
	declare @agenTypeStr varchar(50) = null
	set @agenTypeStr = case 
		when @agenType = 0 then 'برنامه بومی'
		when @agenType = 1 then 'برنامه های دیگر'
		when @agenType = 2 then 'برنامه تحت وب'
		when @agenType = 3 then 'تلفنی'
		else 'نامشخص'
		end	
	return @agenTypeStr
END
