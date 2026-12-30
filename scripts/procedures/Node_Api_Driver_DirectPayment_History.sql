
Create proc [dbo].[Node_Api_Driver_DirectPayment_History]
@driverCode bigInt,
@smartCode bigInt,
@carCode bigInt,
@tripUUId UniqueIdentifier
AS
BEGIN
  select amount,
  trackingCode,
  status,
  statusStr,
  requestTime,
  tripUUID 
  from tblPayment where @driverCode = reciverId and reciverType = 'DRIVER'
END 
