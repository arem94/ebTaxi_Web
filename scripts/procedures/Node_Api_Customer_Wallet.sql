Create procedure [dbo].[Node_Api_Customer_Wallet](
@userCode int,
@phoneNumber varchar(11),
@deviceId varchar(100))
as
BEGIN

	select 1000  as  minChargeReq,
	100000 as maxChargeReq,
	paymentUrlCustomer as creditUrl,
	dbo.GetBalance(@userCode) as balance,
	10000 as option_1,
	20000 as option_2,
	30000 as option_3
	from Savabet

	

end



