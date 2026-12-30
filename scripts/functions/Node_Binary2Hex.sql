Create FUNCTION [dbo].[Node_Binary2Hex](@binary varchar(8000))
RETURNS varchar(4000)
AS
BEGIN

	DECLARE @len INT = LEN(@binary) -- طول رشته
	set  @binary = @binary + REPLICATE('0', (@len%4)) 
	DECLARE @i INT = 1 -- شمارنده حلقه
	DECLARE @parts TABLE (part VARCHAR(4)) -- جدول موقت برای ذخیره بخش‌ها
	
	WHILE @i <= @len -- تا زمانی که شمارنده کمتر از طول رشته باشد
	BEGIN
	    INSERT INTO @parts (part) -- بخش 4 تایی رشته را در جدول موقت وارد کن
	    SELECT 
		case  
		when [value]='0000' then '0'
		when [value]='0001' then '1'
		when [value]='0010' then '2'
		when [value]='0011' then '3'
		when [value]='0100' then '4'
		when [value]='0101' then '5'
		when [value]='0110' then '6'
		when [value]='0111' then '7'
		when [value]='1000' then '8'
		when [value]='1001' then '9'
		when [value]='1010' then 'A'
		when [value]='1011' then 'B'
		when [value]='1100' then 'C'
		when [value]='1101' then 'D'
		when [value]='1110' then 'E'
		when [value]='1111' then 'F' end from (select SUBSTRING(@binary, @i, 4) as value) as a
		 -- با استفاده از تابع SUBSTRING
	    SET @i = @i + 4 -- شمارنده را 4 واحد افزایش بده
	END
	
	declare @result varchar(4000) = ''
	select @result = @result+isnull(part,'') from @parts
	
	
	RETURN @result
END
