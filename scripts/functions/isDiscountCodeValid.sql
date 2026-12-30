Create Function [dbo].[isDiscountCodeValid] (@discountCode varchar(100),@userCode int,@originLat numeric(18,6),@originLng numeric(18,6),@destLat numeric(18,6),@destLng numeric(18,6))
returns bit
as
begin
   
	return cast (0 as bit)

end