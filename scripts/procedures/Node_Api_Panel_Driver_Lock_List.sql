Create  proc [dbo].[Node_Api_Panel_Driver_Lock_List]
@smartCode bigInt,
@driverCode bigInt,
@desc varchar(100)
AS
BEGIN

	declare @findDriverCode int =dbo.Node_Smartcode2DriverCode(@smartCode)
	select
	TlId as lockCode,
	LockTaxi.TlSharh as lockDesc,
	dbo.Node_2DateTime(LockTaxi.TLFromDate,LockTaxi.TLFromTime) fromTime,
	dbo.Node_2DateTime(LockTaxi.TLToDate,LockTaxi.TLToTime) toTime,
	locker.user04  as opLocker,
	unlocker.user04 as opUnlocker,
	openSharh as unlockDesc,
	(case when TLArc=1 or (TLToDate<=dbo.GetServerDate() and TLToTime <= dbo.GetServerTime()) 
		  then 1
		  else
		  0
		  end) as isArchive,
	smartCode
	from LockTaxi
	left outer join ManageTaxi.dbo.Users locker on Luser = locker.user01
	left outer join ManageTaxi.dbo.Users unlocker on openUser = unlocker.user01

	where 
	(smartCode= @smartCode or  TLCode= @findDriverCode or isnull(@smartCode,0) = 0)
	and
	(TLCode= @driverCode or isnull(@driverCode,0) = 0  )	
	and 
	(TlSharh like '%'+@desc+'%' or isnull(@desc,'') = '')
	order by TLId desc
END










