Create  proc [dbo].[Node_Api_Driver_Report_Summary]
 @smartCode bigint =0
,@carCode bigint =0
,@driverCode bigint =0
,@natCode char(10)
,@startDate datetime2(7) = null
,@endDate datetime2(7) = null
AS
BEGIN
	if(@startDate is null)
	begin
		declare @currentDay varchar(10) = DBO.Node_2ShamsiDate(getDate())
		SELECT @currentDay = [value] from string_split(@currentDay,'/')
		set @startDate = DATEADD(day, cast(@currentDay as int) *-1,GETDATE())
	end
	declare @startDateStr char(10) = dbo.Node_2ShamsiDate(@startDate)
	
	declare @distance int = 0
	declare @activeTime int = 0

	select @distance = sum(distance)/1000 from  travelRoute
	where taxicode = @driverCode
	
	select 
	@activeTime = isnull( sum(dbo.DiffMin(StartTime,isnull(endtime,convert(char(8),CONVERT(time,GETDATE()))))),0)   
	from EXDriver 
	where DrCode=@driverCode and exdate>dbo.Node_2ShamsiDate( @startDate)



	select 
	sum(mabSer) as grossIncome,
	count(*) as tripCount,
	@distance as distance,
	@activeTime as activityTime
	from Contacts
	where [status] = 1
	and contDate>@startDateStr
	and taxicode = @driverCode
	and KhodroCode=@carCode 
	and [finished] = 1


end
