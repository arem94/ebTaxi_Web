
Create PROCEDURE [dbo].[Node_Api_Customer_Payment_Sep_Request](
								 @userCode int,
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
          (@amount / dbo.GetCurrencyExchangeRate()
          ,null
          ,null
          ,@merchantId
          ,0
          ,'درانتظار پرداخت'
          ,GetDate()
          ,'CUSTOMER'
          ,@userCode
          ,'COMPANY'
          ,null
          ,'SEP'
          ,null
          ,null
		  ,@uniqueId)

	select  @uniqueId as resNum,@merchantId as merchantID,(@amount/dbo.GetCurrencyExchangeRate()) as amount
end

