
Create  proc [dbo].[Node_Api_Driver_Payment_Card2Card]
 @smartCode bigint =0
,@carCode bigint =0
,@natCode char(10)
,@driverCode bigint
,@desc  varchar(100)
,@amount numeric(18,0)
,@bankName varchar(20)	
,@trackingCode varchar(15)
,@last4CardNum varchar(20)

AS
BEGIN

	declare @rate numeric(18,2) 
	select @rate =dbo.GetCurrencyExchangeRate() 
	INSERT INTO [dbo].[FishElamVariz]
           ([CarCode]
           ,[Khodrocode]
           ,[SaveDate]
           ,[SaveTime]
           ,[Amount]
           ,[KartNo]
           ,[PeyGirCode]
           ,[ReplyStatus]
		,[bankName]
		,[desc]
            )
     VALUES
           (@drivercode
           ,@carcode
           ,dbo.FN_MiladiToShamsi(GETDATE())
           ,convert(char(8),CONVERT(time,GETDATE()))
           ,floor(@amount*@rate)
           ,@last4CardNum
           ,@trackingCode
           ,0
		,@bankName
		,@desc
		)
		   
	select 
	1 as status,
	@amount as price,
	@trackingCode as trackingCode,
	'پيام خطا' as error

end

