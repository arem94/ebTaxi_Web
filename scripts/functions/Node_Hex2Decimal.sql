Create FUNCTION [dbo].[Node_Hex2Decimal]
(
    @hexString NVARCHAR(50)
)
RETURNS bigint -- پشتیبانی از مقادیر بزرگ‌تر
AS
BEGIN
    DECLARE @decimalValue bigint

    -- تبدیل رشته هگزادسیمال به دسیمال
--    SET @decimalValue = CAST(CAST('0x' + @hexString AS VARBINARY) AS DECIMAL(38, 0));
	SET @decimalValue = CONVERT(bigint, CONVERT(VARBINARY(16), '0x'+@hexString, 1))

    RETURN @decimalValue;
END;
