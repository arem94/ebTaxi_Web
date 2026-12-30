select 
trId,
tId,
conditionCode,
priceType,
FORMAT(fromValue, '0.######') as fromValue,
FORMAT(toValue, '0.######') as toValue ,
price,
userCode,
orderNumber,
tcUnitStr as unitStr,
concat(tcName,' از ',tcUnitStr,' ',FORMAT(fromValue, '0.######') ,' تا ', FORMAT(toValue, '0.######'), ' ', tpName, ' ',dbo.AddSeperator( price), case when price <100 and price > 0 then ' درصد' else ' ریال'  end) as ruleStr
from  tblTariffRules
left outer join tblTariffConditions on conditionCode = tcId
left outer join tblTariffParams on tpId = priceType
where tId = @tariffCode
order by orderNumber


