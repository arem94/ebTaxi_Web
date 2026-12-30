Create FUNCTION [dbo].[Node_TimestampUTC2DateTime](@TimeStamp numeric(18,6))
RETURNS DATETIME
BEGIN
	declare @datetime2Value datetime2(7)
	set @TimeStamp = @TimeStamp +12600
	SET @datetime2Value = DATEADD(SECOND, @TimeStamp, '1970-01-01');
	RETURN @datetime2Value;
END;