Create proc [dbo].[Node_Api_Driver_Payment_Parameters]
(@driverCode BigInt,@carCode Bigint,@smartCode Bigint,@natCode varchar(10))
as 
begin
  declare @iban varchar(26) =null
  select @iban = sheba from  drivers where parNo = @smartCode

  select 
  onlinePay as canOnlinePayment,
  isnull(driverCanCard2card,0) as canCard2card,
  isnull(driverCanAddIBAN,0)  as canAddIBAN,
  @iban as IBAN, 
  dbo.GetMaximumCharge()  as maxCharge,
  dbo.GetMinimumCharge()  as minCharge,
  isnull(paymentPrice1,0)*dbo.GetCurrencyExchangeRate() as opt1 ,
  isnull(paymentPrice2,0)*dbo.GetCurrencyExchangeRate() as opt2,
  isnull(paymentPrice3,0)*dbo.GetCurrencyExchangeRate() as opt3,
  paymentUrlDriver as paymentUrl,
  isnull(dbo.GetDriverCreditPrice(@driverCode,@carCode),0) as balance,
  ownerName,
  cardNumber,
  cardBankName,
  accountOwnerName,
  accountNumber,
  accountBankName,
  'برای واریز بدهی خود لطفا قسمت های مشخص شده را کامل و دقیق تکمیل نمایید در غیر این صورت واریزی به حساب شما منظور نخواهد شد' as card2CardInfo,
  isnull(driverCanAddReceipt,0) as canAddReceipt
  from savabet

end
