create  procedure [dbo].[APICalcPriceByStationCodeAll](
@distance1 int = 0,
@distance2 int = 0,
@stopTime int = 0,
@backToOrigin tinyint = 0,
@userCode varchar(11),
@discountCode varchar(20) null,
@typeService tinyint = 0,  --> 0 = معمولي 
			  --> 1 = سرويس در احتيار
@vehicleType tinyint = 0,
@extraKm   int =0,
@extraPassenger int =0,
@extraLoad int =0,
@extraDistance int =0,  
@extraFare int =0,
@cooler int =0,
@classCar int=0,  
@stCode int=0 ,     
@stCodeDest int=0 ,
@stCodeDest2 int=0 

)
as
declare @price float = dbo.CalcPriceByStationCodeAll(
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
				3,
                isnull(@stCodeDest,0),       
                isnull(@stCodeDest2,0)       
				)
select @price as price 
,isnull(@distance1,0)+@extraKm+(case when isnull(@distance2,0)<>0 then @distance2 else isnull(@extraDistance,0) end)  as distance
,isnull(@distance1,0) as distance1
,isnull(@distance2,0) as distance2


