Create FUNCTION [dbo].[Node_2DateTime](@DateStr varchar(10),@Time varchar(8)=null)
RETURNS DATETIME
BEGIN

	declare @jYear INT 
	declare @jMonth INT
	declare @jDay INT 
	declare @jHour INT
	declare @jMinute INT
	declare @jSecond INT

	if( len(rtrim(ltrim(isnull(@Time,''))))<8)
		set @Time = '00:00:00' 

	if(len(rtrim(ltrim(isnull(@DateStr,''))))=10 and len(rtrim(ltrim(isnull(@Time,''))))=8 )
	begin
	

		select top 1 @jYear = cast(value as int) from STRING_SPLIT( @DateStr,'/')
		select top 2 @jMonth = cast(value as int) from STRING_SPLIT( @DateStr,'/') 
		select top 3 @jDay = cast(value as int) from STRING_SPLIT( @DateStr,'/') 

		select top 1 @jHour = cast(value as int) from STRING_SPLIT( @Time,':')
		select top 2 @jMinute = cast(value as int) from STRING_SPLIT(@Time,':') 
		select top 3 @jSecond = cast(value as int) from STRING_SPLIT(@Time,':') 

		DECLARE @countKYears INT = 0;
		DECLARE @countAllYears INT;
		DECLARE @countNYears INT;
		DECLARE @lastSecond1348 BIGINT;
		DECLARE @secondNYear BIGINT;
		DECLARE @secondKYear BIGINT;
		DECLARE @secondM31 BIGINT;
		DECLARE @secondM30 BIGINT;
		DECLARE @secondCurrentYear BIGINT;
		DECLARE @secondCurrentMonth BIGINT;
		DECLARE @totalSeconds BIGINT;
		DECLARE @gregorianDate DATETIME;

		DECLARE @Year INT = 1348;
 
		SELECT @countKYears = count(*) 
		FROM (VALUES
		    (1350),
		    (1354),
		    (1358),
		    (1362),
		    (1366),
		    (1370),
		    (1375),
		    (1379),
		    (1383),
		    (1387),
		    (1391),
		    (1395),
		    (1399),
		    (1403),
		    (1408),
		    (1412),
		    (1416),
		    (1420),
		    (1424),
		    (1428),
		    (1432),
		    (1436),
		    (1441),
		    (1445),
		    (1449),
		    (1453),
		    (1457),
		    (1461),
		    (1465),
		    (1469),
		    (1474),
		    (1478),
		    (1482),
		    (1486),
		    (1490),
		    (1494),
		    (1498)
		) AS numbers(number)
		where number < @jYear




		SET @countAllYears = @jYear - 1348 - 1;
		SET @countNYears = @countAllYears - @countKYears;

		SET @lastSecond1348 = 6739200;
		SET @secondNYear = 31536000;
		SET @secondKYear = 31622400;
		SET @secondM31 = 2678400;
		SET @secondM30 = 2592000;

		SET @secondCurrentMonth = @jDay * 86400;
		SET @secondCurrentYear = case when @jMonth - 1 < 6 THEN
		    (@secondM31 * (@jMonth - 1)) + @secondCurrentMonth
		ELSE
		    (@secondM31 * 6) + (@secondM30 * (@jMonth - 1 - 6)) + @secondCurrentMonth
		END 

		SET @totalSeconds = (@secondKYear * @countKYears) + (@secondNYear * @countNYears) + @lastSecond1348 + @secondCurrentYear;
		SET @totalSeconds = @totalSeconds + (@jHour * 3600) + (@jMinute * 60) + @jSecond;
		SET @totalSeconds = @totalSeconds * 1000;

-- A	djust for timezone offset (assuming UTC+3:30)
--		SET @totalSeconds = @totalSeconds - (3 * 3600 + 30 * 60) * 1000;
--		set @totalSeconds = @totalSeconds + (86400 * 1000)

		-- Convert total milliseconds to DATETIME
		--SET @gregorianDate = DATE_ADD('1970-01-01 00:00:00', INTERVAL (@totalSeconds / 1000) SECOND);
	
		DECLARE @days int = @totalSeconds / 86400000;
		DECLARE @remaining_seconds INT = @totalSeconds % 86400000/1000;
		SET @gregorianDate =DATEADD(SECOND, @remaining_seconds, DATEADD(DAY, @days, '1970-01-01 00:00:00'))

		RETURN @gregorianDate;
	end
	
	RETURN NUll;
	
END;


