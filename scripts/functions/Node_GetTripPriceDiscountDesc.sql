Create FUNCTION [dbo].[Node_GetTripPriceDiscountDesc]  (@tripCode int)
RETURNS varchar(600)  AS  
BEGIN 

	declare @price int = 0
	declare @discount int = 0 
	declare @maxDiscount int = 0
	select @price= isnull(Mabdef,0),@discount = PerDiscount,@maxDiscount = MaxDiscount from Contacts where ContId = @tripCode
	declare @temp int = 0
	set @temp =cast(floor((@price*cast(isnull(@discount,0)as float) / 100)) as int) 
	if(@temp>@maxDiscount)
		set @temp = @maxDiscount
	
	
	declare @Result varchar(500) = ''
	  declare @haveDestination int = 1
	  select @haveDestination = 0 from  tblAccessibilityTrip
	  left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
	  where tripCode = @tripCode
	  and withoutDestination = 1
	  if(@haveDestination = 0)
	  begin
		set @Result = 'در سفر های در اختیار قیمت پس از پایان سفر مشخص میشود'
	--	select @Result=PriceDescription from Savabet
	  end
	
	
	set @Result = @Result + (
	case when (@discount<>0 and @price<>0) then  
		'مبلغ سرویس '
		+cast(dbo.AddSeperator(@price * dbo.getCurrencyExchangeRate()) as varchar(100)) +' '+dbo.GetCurrencyUnit()
		+ ' میباشد که با احتساب '
		+cast(dbo.AddSeperator(@temp * dbo.getCurrencyExchangeRate()) as varchar(100))+' ' +dbo.GetCurrencyUnit() + ' تخفیف مبلغ دریافتی شما   '
		+
		cast(dbo.AddSeperator((@price-@temp) * dbo.getCurrencyExchangeRate()) as varchar(100))+' ' +dbo.GetCurrencyUnit()
		+' است هزینه تخفیف در حساب شما شارژ میگردد'
	
    when (@discount<>0 and @price=0) then 
		' مقدار'+(case when @discount=100 then ' تخفیف ' else cast(@discount as varchar(10))+' '+'درصد تخفیف ' end)
		+' حداکثر '+cast((@maxDiscount/10) as varchar(15))+' '+'تومان '
		+' برای این سرویس در نظر گرفته شده است '
		+' '+'هزینه تخفیف در پایان سفر درحساب شما شارژ میگردد'
	 else '' end)
	
	return @Result


END

