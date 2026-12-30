Create PROCEDURE [dbo].[Node_Api_Driver_Payment_Sep_PG_Request](
								 @driverCode int,
								 @amount int,
								 @merchantId varchar(100))
as	

begin
	declare @uniqueId uniqueIdentifier = newId()
	INSERT INTO [dbo].[tblPayment]
          ([amount]
          ,[trackingCode]
          ,[refrenceNum]
          ,[merchantCode]
          ,[status]
          ,[statusStr]
          ,[requestTime]
          ,[payerType]
          ,[payerId]
          ,[reciverType]
          ,[reciverId]
          ,[gatewayType]
          ,[doubleCheck]
          ,[tripUUID]
		  ,[uuid])
    VALUES
          (@amount
          ,null
          ,null
          ,@merchantId
          ,0
          ,'درانتظار پرداخت'
          ,GetDate()
          ,'DRIVER'
          ,@driverCode
          ,'COMPANY'
          ,null
          ,'SEP-PG'
          ,null
          ,null
		  ,@uniqueId)

	select  @uniqueId as resNum,@merchantId as merchantID,@amount as amount, dbo.Node_DriverCode2CarMobile(@driverCode) as mobile
end




