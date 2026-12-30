Create function [dbo].[Node_CalcPrice_StoppingSec](
@tariffCode int ,
@value int 
)
RETURNS @SPLIT_VALUES TABLE(FilledAmountInInterval int,pricePerUnit  numeric(18,2),priceType int,startValue int,endValue int)
As
begin
	declare @c_totalPrice numeric(18,2)
	declare @pricingType int = 3
	declare @defualtPrice int = 0
	select @defualtPrice = pricePerStoppingMin from  tblTariff where tId =@tariffCode;
	select top 1 @defualtPrice = price  from  tblTariffRules
	where tId = @tariffCode 
	and priceType = 1
	and conditionCode = @pricingType
	and (isnull(fromValue ,0) = 0 or @value/60  >= fromValue)
	and (isnull(toValue ,0) = 0 or @value/60  <= toValue);
	

	WITH SortedPoints AS (
		-- 1. استخراج تمام نقاط منحصر به فرد (شروع و پایان بازه‌ها)
		select 0 as point, @defualtPrice as price
		union
	
		SELECT DISTINCT isnull(fromValue,0)*60 AS Point,
		price 
		FROM tblTariffRules
		where	tId= @tariffCode  and
		conditionCode = @pricingType 

		UNION

		SELECT DISTINCT isnull(toValue,0)*60 AS Point,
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
				and (isnull(fromValue ,0) = 0 or intervalStart  >= fromValue*60)
				and (isnull(toValue ,0) = 0 or IntervalEnd  <= toValue*60)
				and priceType = 2
				and conditionCode = @pricingType
				order by priceType
			),pricePerUnit) as pricePerUnit
			from v4
	)
	insert into @SPLIT_VALUES
	select FilledAmountInInterval,pricePerUnit/60,3 ,intervalStart,IntervalEnd from V5

	RETURN

end


