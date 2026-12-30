Create Table #tmpPriceDetails(
		rangePrice numeric(18,2),
		pricePerUnit numeric(18,2),
		conditionCode int,
		ruleId int,
		priceType int,
		startValue numeric(18,2),
		endValue numeric(18,2),
		[desc] varchar(100),
		rowId int 
	);
insert into #tmpPriceDetails
select 
	JSON_VALUE(value, '$.rangePrice') as rangePrice,
	JSON_VALUE(value, '$.pricePerUnit') as pricePerUnit,
	JSON_VALUE(value, '$.conditionCode') as conditionCode,
	JSON_VALUE(value, '$.ruleId') as ruleId,
	JSON_VALUE(value, '$.priceType') as priceType,
	JSON_VALUE(value, '$.startValue') as startValue,
	JSON_VALUE(value, '$.endValue') as endValue,
	JSON_VALUE(value, '$.desc') as [desc],
	[key]+1 AS rn
from  OPENJSON(@priceDetails);


--به روزرسانی جزییات قیمت دهی
insert into tblTripPrice (tripCode,distancePrice,movingPrice,trafficPrice,stopTimePrice,increasePrice,staticPrice,minPrice,finalPrice,saveTime,tariffCode)
select @tripCode,@totalPriceDistance,@totalPriceMoving,@totalPriceTraffic ,@totalPriceStopping,0,0,0,@totalPrice,getDate(),@tariffCode
declare @tpCode int = @@IDENTITY

INSERT INTO [dbo].[tblTripPriceDetailsV2]
		   ([rangePrice]
		   ,[pricePerUnit]
		   ,[conditionCode]
		   ,[priceType]
		   ,[ruleId]
		   ,[startValue]
		   ,[endValue]
		   ,[desc]
		   ,[tripPriceCode])
select rangePrice , pricePerUnit,conditionCode,ruleId,priceType,startValue,endValue,[desc],@tpCode
from  #tmpPriceDetails

			
				