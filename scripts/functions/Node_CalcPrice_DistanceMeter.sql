
Create function [dbo].[Node_CalcPrice_DistanceMeter](
@tariffCode int ,
@value numeric(18,2) 
)
RETURNS @SPLIT_VALUES TABLE(FilledAmountInInterval numeric(18,3),pricePerUnit  numeric(18,2),priceType int,startValue  numeric(18,6),endValue  numeric(18,6)) 
As
begin
	set @value = @value /1000.00
	declare @c_totalPrice numeric(18,2)
	declare @pricingType int = 1
	declare @defualtPrice int = 0
	declare @inPeriod int = 0
	select @defualtPrice = pricePerKM from  tblTariff where tId =@tariffCode;

	select top 1 @defualtPrice = price ,@inPeriod = 1 from  tblTariffRules
	where tId = @tariffCode 
	and priceType = 1
	and (isnull(fromValue ,0) = 0 or @value  >= fromValue)
	and (isnull(toValue ,0) = 0 or @value  <= toValue);
	

	WITH SortedPoints AS (
		-- 1. استخراج تمام نقاط منحصر به فرد (شروع و پایان بازه‌ها)
		select 0 as point, @defualtPrice as price
		union
	
		SELECT DISTINCT isnull(fromValue,0) AS Point,
		price 
		FROM tblTariffRules
		where	tId= @tariffCode  and
		conditionCode = @pricingType 

		UNION

		SELECT DISTINCT isnull(toValue,0) AS Point,
		price 
		FROM tblTariffRules
		where	tId= @tariffCode  and
		conditionCode = @pricingType 

		union 
		select @value as point, @defualtPrice as price

	) 

	,
	NumberedPoints AS (
		-- 3. شماره‌گذاری نقاط مرتب شده برای ارجاع به نقطه بعدی
		SELECT
			distinct Point
		FROM SortedPoints
	),
	v2 as(
		SELECT Point,ROW_NUMBER() OVER (ORDER BY Point) AS RowNum
		FROM NumberedPoints
	
	),
	v3 as (
		SELECT
			np1.Point AS IntervalStart,
			np2.Point AS IntervalEnd
		FROM v2 np1
		JOIN v2 np2 ON np1.RowNum + 1 = np2.RowNum -- اتصال به نقطه بعدی
	)
	,v4 as (

		select 
		IntervalStart,
		IntervalEnd,
		CASE
			WHEN @value < ui.IntervalStart THEN 0
			WHEN @value >= ui.IntervalEnd THEN (ui.IntervalEnd - ui.IntervalStart)
			ELSE (@value - ui.IntervalStart)
		END AS FilledAmountInInterval,
		@defualtPrice as pricePerUnit
		FROM v3 ui

	)
	,v5 as (

			select FilledAmountInInterval
			,intervalStart
			,IntervalEnd
			,isnull( 
			(
				select top 1 price from  tblTariffRules
				where tId = @tariffCode
				and (isnull(fromValue ,0) = 0 or intervalStart  >= fromValue)
				and (isnull(toValue ,0) = 0 or IntervalEnd  <= toValue)
				and priceType = 2
				and conditionCode = @pricingType
				order by priceType
			),pricePerUnit) as pricePerUnit
			from v4
	)
	insert into @SPLIT_VALUES
	select FilledAmountInInterval,case when @inPeriod = 1 then @defualtPrice else pricePerUnit end,1,intervalStart,IntervalEnd from V5
	where FilledAmountInInterval > 0

	RETURN
end
