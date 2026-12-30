Create function [dbo].[Node_GetPriceStr] (@tripCode int)
RETURNS varchar(300)  AS  
BEGIN 
  declare @Result varchar(300)=''
  declare @defPrice numeric(18,0)
  
  set @defPrice = isnull(dbo.[Node_GetTripPrice](@tripCode),0)

  declare @haveDestination int = 1
  select @haveDestination = 0 from  tblAccessibilityTrip
  left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
  where tripCode = @tripCode
  and withoutDestination = 1

  if(@haveDestination = 0 or @defPrice = 0 )
  begin
	set @Result = 'پس از اتمام سفر'
--	select @Result=PriceDescription from Savabet
  end
  else
  begin
	set @Result = CONCAT(dbo.AddSeperator(@defPrice * dbo.getCurrencyExchangeRate()),' ' , dbo.GetCurrencyUnit())
  end
  Return  isnull(@Result,'') 

END