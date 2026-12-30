Create FUNCTION [dbo].[Node_2DateTimeLocal](
@DateStr varchar(10),
@Time varchar(8)
)
RETURNS Datetime2
AS 
BEGIN 
	return SWITCHOFFSET([dbo].[Node_2DateTime](@DateStr,@Time),DATENAME(TzOffset, SYSDATETIMEOFFSET()))  
END

