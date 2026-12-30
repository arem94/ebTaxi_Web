Create proc [dbo].[Node_Api_Panel_Driver_UnLock]
@lockCode int,
@toTime datetime2(7),
@desc varchar(100),
@userCode int,
@archive tinyint

AS
BEGIN

	UPDATE [dbo].[LockTaxi]
    SET 
      [TLToDate] = dbo.Node_2ShamsiDate(@toTime)
      ,[TLToTime] = dbo.Node_2Time(@toTime)
      ,[TLArc] = @archive
      ,[ArcDate] = dbo.Node_2ShamsiDate(GETDATE())
      ,[ArcTime] =dbo.Node_2Time(GETDATE())
      ,[OpenUser] = @userCode
      ,[OpenSharh] =@desc
	WHERE [TLId] = @lockCode
		
	select cast(1 as bit) as  status, 'با موفقیت قفل گردید' as msg

END


