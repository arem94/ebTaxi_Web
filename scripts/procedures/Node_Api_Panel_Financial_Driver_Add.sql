Create proc [dbo].[Node_Api_Panel_Financial_Driver_Add]
@userCode int, -- taxicode
@creditDebitType int=1 ,  -- 1= debit   2 credit
@docNo varchar(50),
@driverCode int=0,
@carCode int=0,  -- khodrocode
@amount numeric(18,0),
@transactionDate datetime2(7),
@desc varchar(100),
@plaqueStr varchar(15)

as
begin
INSERT INTO [dbo].[CreditDebit]
           ([FishNo]
           ,[Mtype]
           ,[CarCode]
           ,[SabtDate]
           ,[sabttime]
           ,[Mab]
           ,[UserId]
           ,[UserDate]
           ,[VarizDate]
           ,[Sharh]
           ,[Khodcode]
           ,[Plak]
           )
     VALUES
           (@docNo
           ,@creditDebitType
           ,@driverCode
           ,dbo.GetServerDate()
           ,dbo.GetServerTime()
           ,@amount
           ,@userCode
           ,dbo.GetServerDate()
           ,dbo.Node_2ShamsiDate(@transactionDate)
           ,@desc
           ,@carCode
           ,@plaqueStr
           )
	select 'با موفقیت افزوده شد' as msg ,1 as [status]

end