Create  FUNCTION [dbo].[Node_2DateTimeUTC](
@DateStr varchar(10),
@Time varchar(8)
)
RETURNS Datetime2
AS 
BEGIN
	return  SWITCHOFFSET(CAST(  dbo.Node_2DateTime(@DateStr,@Time) AS DATETIME2) AT TIME ZONE 'UTC', '-03:30'); --dbo.Node_2DateTime(@DateStr,@Time)  AT TIME ZONE 'Iran Standard Time' AT TIME ZONE 'UTC'
END

