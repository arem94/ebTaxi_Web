Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Rules]
@tariffCode int
as
begin
	select tblTariffRules.trId,conditionCode,fromValue,toValue,priceType,price
	,concat(tcName,' از ',tcUnitStr,' ',fromValue ,' تا ', toValue, ' ', tpName, ' ',dbo.AddSeperator( price), case when price <100 and price > 0 then ' درصد' else ' ریال'  end) as ruleStr from  tblTariffRules
	left outer join tblTariffConditions on conditionCode = tcId
	left outer join tblTariffParams on tpId = priceType
	where tId = @tariffCode
end

