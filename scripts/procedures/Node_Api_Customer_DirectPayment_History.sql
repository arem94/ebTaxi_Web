Create procedure [dbo].[Node_Api_Customer_Payment_Direct_History](
@tripUuid uniqueIdentifier)
as
BEGIN
     
	select [status],
	statusStr,
	requestTime as paymentTime,
	amount,
	trackingCode  from tblPayment where tripUUID = @tripUuid  order by id desc
end
