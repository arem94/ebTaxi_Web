Create proc [dbo].[Node_Api_Panel_Financial_Driver_Edit]
@userCode int, -- taxicode
@mId int,
@docNo varchar(50),
@driverCode int=0,
@carCode int=0,  -- khodrocode
@amount numeric(18,0),
@transactionDate datetime2(7),
@desc varchar(100),
@plaqueStr varchar(15)
as
begin
	UPDATE [dbo].[CreditDebit]
    SET [FishNo] = @docNo
      ,[CarCode] = @driverCode
      ,[Mab] = @amount
      ,[VarizDate] = dbo.Node_2ShamsiDate(@transactionDate)
      ,[UserEdit] = @userCode
      ,[EditDate] = dbo.GetServerDate()
      ,[EditTime] = dbo.GetServerTime()
      ,[Sharh] = @desc
      ,[Khodcode] = @carCode
      ,[Plak] = @plaqueStr
    WHERE MId=@mId

	select 'با موفقیت ویرایش شد' as msg,1 as status

end