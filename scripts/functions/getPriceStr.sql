Create FUNCTION [dbo].[GetPriceStr] (@Price int, @ShowPriceType bit)
RETURNS varchar(120)  AS  
BEGIN
	--@ShowPriceType 0: hide price | 1: show price | null: not important

	declare @Result nvarchar(100) = ''
	select @Result= case when @ShowPriceType = 0  then 'هزینه بر اساس تاکسیمتر'
					else isnull(priceDescriptionCustomer,'') end
	from savabet

	if @ShowPriceType = 1 or rtrim(@Result)=''
	begin
		set @Result = dbo.AddSeperator(@Price)+ ' تومان'
	end

	Return @Result
END

