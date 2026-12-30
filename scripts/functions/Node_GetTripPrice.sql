
create FUNCTION [dbo].[Node_GetTripPrice]  (@tripCode int)
RETURNS int  AS  
BEGIN 
	declare @price int = 0
	declare @discount int = 0 
	declare @maxDiscount int = 0
	select @price= Mabdef,@discount = PerDiscount,@maxDiscount = MaxDiscount from Contacts where ContId = @tripCode
	set @price = isnull(@price,0)
	declare @temp int = 0
	set @temp =cast(floor((@price*isnull(@discount,0) / 100)) as int) 
	if(@temp>@maxDiscount)
		set @temp = @maxDiscount
	
	return @price - @temp
END