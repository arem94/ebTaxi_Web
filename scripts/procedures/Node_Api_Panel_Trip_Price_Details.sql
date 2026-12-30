Create procedure [dbo].[Node_Api_Panel_Trip_Price_Details]
@tripCode  int
,@userCode int=0
AS
BEGIN

	declare @tpCode int 
	select top 1 @tpCode = id from tblTripPrice 
	where tripCode = @tripCode
	order by saveTime desc



	select concat(dbo.AddSeperator(cast(finalPrice*dbo.GetCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())  as finalPrice  from  tblTripPrice 
	where id = @tpCode


	select 
		[desc] as [desc],
		case when conditionCode > 0 then  concat('از',tcUnitStr ,' : ',cast(startValue as int),'-',cast(endValue as int)) else '' end title,
		case when ruleId = 4 
		then 
			concat(pricePerUnit,'درصد')
		else 
			concat(dbo.AddSeperator(cast(pricePerUnit*dbo.GetCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())
		end as pricePerUnit,
		concat(dbo.AddSeperator(cast(rangePrice*dbo.GetCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit()) as price,
		endValue-startValue as amount

	from  tblTripPriceDetailsV2
	left outer join  tblTariffConditions on tcId = conditionCode
	where tripPriceCode = @tpCode



	
end
