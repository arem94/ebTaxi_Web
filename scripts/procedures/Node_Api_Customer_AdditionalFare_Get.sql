CREATE proc [dbo].[Node_Api_Customer_AdditionalFare_Get]
  @phoneNumber varchar(11),
  @userCode int,
  @deviceId varchar(20),
  @uuid uniqueIdentifier
AS
BEGIN
  declare @isShowCustomerPriceAllow bit = 1
  select @isShowCustomerPriceAllow= case when isnull(priceDescriptionCustomer,'') = ''  then 1 else 0 end
  from savabet

  if(@isShowCustomerPriceAllow = 1)
 begin
    SELECT floor(extraPriceValue/10) as extraPriceValue
    FROM ExtraPriceList
    order by extraPriceId
  end
end