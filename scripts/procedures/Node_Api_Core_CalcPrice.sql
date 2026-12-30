Create procedure [dbo].[Node_Api_Core_CalcPrice](
@distance1 int = 0,
@distance2 int = 0,
@distanceLD2O int = 0,--فاصله مقصد اخر تا مبدا
@duration1 int = 0,
@duration2 int = 0,
@durationLD2O int = 0,--فاصله زمانی مقصد اخر تا مبدا

@stopTime int = 0,
@backToOrigin tinyint = 0,
@userCode varchar(11),
@discountCode varchar(20) null,
@isDisposal tinyint = 0,  --> 0 = معمولي 
			  --> 1 = سرويس در احتيار
@vehicleType tinyint = 0,
@extraKm   int =0,
@extraPassenger int =0,
@extraLoad int =0,
@extraDistance int =0,  
@extraFare int =0,
@cooler int =0,
@classCar int=0,  
@stCode int=0          
)
as
begin
	declare @price float = dbo.CalcPriceByStationCode(
					@stopTime,
					@userCode,
					@backToOrigin,
					@distance1 ,
					@distance2 ,
					isnull(@extraKm,0)  ,
					isnull(@extraPassenger,0),
					isnull(@extraLoad,0),
					isnull(@extraDistance,0),  
					isnull(@extraFare,0),
					isnull(@cooler,0),
					isnull(@classCar,0),
					isnull(@stCode,0),       
					0,
					2)
	select @price as price 
	,isnull(@distance1,0)+@extraKm+(case when isnull(@distance2,0)<>0 then @distance2 else isnull(@extraDistance,0) end)  as distance
	,isnull(@distance1,0) as distance1
	,isnull(@distance2,0) as distance2

	
end