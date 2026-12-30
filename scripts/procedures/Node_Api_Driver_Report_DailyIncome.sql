Create proc [dbo].[Node_Api_Driver_Report_DailyIncome]
 @smartCode bigint =0
,@carCode bigint =0
,@driverCode bigint =0
,@natCode char(10)
,@startDate datetime2(7) = null
,@endDate datetime2(7) = null
AS
BEGIN
declare @countDay int = 6
if(@startDate is null)
begin
	set @startDate = DATEADD(day,-6,GETDATE())
end
else
begin
	if(@endDate is not null)
		set @countDay = datediff(day,@startDate,@endDate)
end

select   dbo.Node_2DateTime(a.[Date],'') as [day],
count(contid) tripCount ,
isnull(sum(mabser),0) amount
from 
	(SELECT  dbo.Node_2ShamsiDate(DATEADD (day, n, @startDate)) AS [Date]
		FROM (SELECT ROW_NUMBER () 
		OVER (ORDER BY (SELECT NULL)) - 1 AS n 
		FROM sys.all_objects) AS t WHERE n BETWEEN 0 AND @countDay) as a
	left outer join contacts b
	on b.ContDate = a.[Date]
	and	b.taxicode=@driverCode 
	and b.KhodroCode=@carCode 
	and b.[status] = 1 
	and b.[finished] = 1
	group by a.[Date]
	order by a.[Date] asc	 
end
