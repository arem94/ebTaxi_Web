Create FUNCTION [dbo].[Node_Timestamp2DateTime](@TimeStamp numeric(18,6))
RETURNS DATETIME
BEGIN
	declare @datetime2Value datetime2(7)
	SET @datetime2Value = DATEADD(SECOND, @TimeStamp, '1970-01-01');
	RETURN @datetime2Value;
END;