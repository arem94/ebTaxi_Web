Create FUNCTION [dbo].[Node_HexOr](@hex1 VARCHAR(2000), @hex2 VARCHAR(2000))
RETURNS VARCHAR(2000)
AS
BEGIN
	declare @binary1 varchar(8000)
	declare @binary2 varchar(8000)
	set @binary1 = dbo.Node_Hex2Binary(@hex1)
	set @binary2 = dbo.Node_Hex2Binary(@hex2)

	declare @if int = len(@binary1)
	if len(@binary2)>len(@binary1)
		set @if = len(@binary2)

	DECLARE @listOfBit varchar(max) = '';
	DECLARE @i INT = 1;
	WHILE @i <= @if
	begin
	    SET @listOfBit = @listOfBit + (case when  (CAST(SUBSTRING(@binary1, @i, 1) as int) | cast(SUBSTRING(@binary2, @i, 1) as int)) = 1 then '1' else '0' end)
		SET @i += 1;
	END;

	return dbo.Node_Binary2Hex(@listOfBit)
END

