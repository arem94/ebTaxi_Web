Create procedure [dbo].[Node_Api_Customer_Payment_Direct](
@tripUuid uniqueIdentifier,
@amount numeric(18,0),
@merchantCode varchar(100)
)
as
BEGIN
	
	declare @driverCode int
	declare @smartCode int
	declare @passengerCode int
	declare @drvNatCode varchar(15)
	--find driver information
	select @passengerCode = eshCode,@driverCode = taxiCode,@smartCode = hoshCode,@driverCode=taxicode  from  Contacts where uuid  = @tripUUID
	select @drvNatCode = NatCode from  Drivers where ParNo = @smartCode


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
          ,@merchantCode
          ,0
          ,'درانتظار پرداخت'
          ,GetDate()
          ,'PASSENGER'
          ,@passengerCode
          ,'DRIVER'
          ,@driverCode
          ,'KIAN'
          ,null
          ,@tripUuid
		  ,@uniqueId)

	select natCode,mainMob as mobile,firstName,lastName,birthdate,@drvNatCode as drvNatCode,@amount as amount,replace(@uniqueId,'-','') as orderId from Eshterakat where eshId = @passengerCode
End