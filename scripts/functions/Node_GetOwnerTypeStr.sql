Create FUNCTION [dbo].[Node_GetOwnerTypeStr]  (@smartCode int,@carCode int)
RETURNS Varchar(100)  AS  
BEGIN 

	declare @type  Varchar(100) 

	select top 1 @type = case when [type] = 1 then 'مالک'
				when [type] = 3 then 'کمکی'
				when [type] = 2 then 'بهره بردار'
				else 'نامشخص' end
	from  DrvCar where drvCode = @smartCode and carCode = @carCode
	order by toDate

	return @type
END
