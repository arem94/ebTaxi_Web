Create PROCEDURE [dbo].[Node_Api_Customer_Payment_Sep_PG_Request](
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
          ,'SEP-PG'
          ,null
          ,null
		  ,@uniqueId)

	declare @mobile varchar(11)
	select @mobile = MainMob from Eshterakat where EshId = @userCode
	select @uniqueId as resNum,@merchantId as merchantID,(@amount/dbo.GetCurrencyExchangeRate()) as amount,@mobile as mobile
end

