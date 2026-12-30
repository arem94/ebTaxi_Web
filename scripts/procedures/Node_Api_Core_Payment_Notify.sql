Create procedure [dbo].[Node_Api_Core_Payment_Direct_Notify]
@paymentUUID uniqueIdentifier,
@trackingCode nvarchar(100)
AS
BEGIN

	update tblPayment 
	set 
	trackingCode = @trackingCode,
	acceptTime = getDate(),
	status = 1,
	statusStr = 'پرداخت موفق'
	where uuid = @paymentUUID

end
