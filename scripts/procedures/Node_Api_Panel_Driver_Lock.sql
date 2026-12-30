Create proc [dbo].[Node_Api_Panel_Driver_Lock]
@smartCode int,
@fromTime datetime2(7),
@toTime datetime2(7),
@desc varchar(100),
@userCode int

AS
BEGIN

	declare @carCode int 
	declare @driverCode int 
	declare @carLine int 
	
	select @driverCode = dbo.Node_Smartcode2DriverCode(@smartCode)
	, @carCode = dbo.Node_DriverCode2CarCode(@driverCode)
	, @carLine = dbo.Node_DriverCode2LineCode(@driverCode)





	INSERT INTO [dbo].[LockTaxi]
           ([TLCode]
           ,[TLFromDate]
           ,[TLFromTime]
           ,[TLToDate]
           ,[TLToTime]
           ,[TLSharh]
           ,[TLArc]
           ,[ArcDate]
           ,[ArcTime]
           ,[LUser]
           ,[OpenUser]
           ,[LType]
           ,[Tkhat]
           ,[TPer]
           ,[WebUpdate]
           ,[OpenSharh]
           ,[CompanyId]
		   ,[carCode]
		   ,[smartCode])
     VALUES
           (@driverCode
           ,dbo.Node_2ShamsiDate(@fromTime)
           ,dbo.Node_2Time(@fromTime)
           ,dbo.Node_2ShamsiDate(@toTime)
           ,dbo.Node_2Time(@toTime)
           ,@desc
           ,0
           ,Null
           ,Null
           ,@userCode
           ,null
           ,1
           ,@carLine
           ,null
           ,1
           ,null
           ,null
		   ,@carCode
		   ,@smartCode)

	select cast(1 as bit) as  status, 'با موفقیت قفل گردید' as msg
END