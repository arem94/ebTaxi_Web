Create proc [dbo].[Node_Api_Panel_Report_Driver_Route]
@tripCode int,
@driverCode int,
@endTime datetime2(7),
@startTime datetime2(7),
@userCode int
as
begin
	
	declare @fromDateLocal datetime2(0) = DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@startTime)
	declare @toDateLocal datetime2(0) = DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@endTime)

	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate(@fromDateLocal) 
	declare @fromTimeStr char(8) = dbo.Node_2Time(@fromDateLocal)
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate(@toDateLocal) 
	declare @toTimeStr char(8) =  dbo.Node_2Time(@toDateLocal) 
	
	if(@tripCode>0)
	begin

		select * from (
			select top 50000 id, lat,lon as lng,r_date,r_time,dbo.Node_2DateTime(r_date,r_time) as saveTime,bearing,speed,tripCode,isMock from EbLatLon.dbo.latlon 
			where 
			taxicod = @driverCode
			and cast(rtrim(ltrim(lat)) as float)>10
	
		) as  asfa
		where ( tripCode = @tripCode)
		order by id desc

	end
	else
	begin
	
		select * from (
			select top 50000 id, lat,lon as lng,r_date,r_time,dbo.Node_2DateTime(r_date,r_time) as saveTime,bearing,speed,tripCode,isMock from EbLatLon.dbo.latlon 
			where 
			taxicod = @driverCode
			and cast(rtrim(ltrim(lat)) as float)>10
	
		) as  asfa
		where saveTime > @fromDateLocal
		and saveTime < @toDateLocal
		order by id desc

	end

end