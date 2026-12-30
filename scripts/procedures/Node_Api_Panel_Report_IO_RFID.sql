Create proc [dbo].[Node_Api_Panel_Report_IO_RFID]
@toTime datetime2(7),
@fromTime datetime2(7),
@stCode int,
@userCode int,
@driverCode int = 0,
@offset int = 0
AS
BEGIN


	declare @pageSize int = 200
	if @offset = -1 
	begin
		set @pageSize = 100000
		set @offset = 0
	end
	else
		set @pageSize = 200

	select 
		tblRFIDLogs.RFID,
		concat(isnull(name,''),isnull(family,'')) drvName,
		natCode,
		stCode,
		dbo.Node_Smartcode2DriverCode(parno) as driverCode,
		saveTime,
		actionTime,
		ROW_NUMBER() over (order by rId  desc) as rowNumber
	from tblRFIDLogs
	left outer join drivers on tblRFIDLogs.RFID = drivers.RFID
	where saveTime <= @toTime
	and saveTime >= @fromTime
	and (ISNULL(@stCode,0) = 0 or stCode = @stCode)
	and (ISNULL(@driverCode,0) = 0 or dbo.Node_Smartcode2DriverCode(parno) = @driverCode)

	order by rId desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT  @pageSize  ROWS ONLY

END