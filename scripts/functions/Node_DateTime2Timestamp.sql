Create FUNCTION [dbo].[Node_DateTime2Timestamp](@TimeStamp datetime2(7))
RETURNS  numeric(18,0)
BEGIN
	declare @datetime2Value numeric(18,0)
	SET @datetime2Value = DATEDIFF(SECOND,'1970-01-01',@TimeStamp);
	RETURN @datetime2Value;
END;
