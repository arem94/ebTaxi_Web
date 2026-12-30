Create proc [dbo].[Node_Api_Panel_Report_Trip_Chart_Daily]
 @companyCode int
,@lineCode int
,@userCode int
,@stCode int
,@fromDate datetime2(7)  = null
,@toDate  datetime2(7) = null


AS
BEGIN
	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate(@fromDate);
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate(@toDate);


	SELECT ContDate as chartLabel, sum(case when contId > 0 then 1 else 0 end) as chartValue
	FROM  Contacts 
	left outer join Stations on stCode = stId
	where ContDate >= @fromDateStr
	and ContDate <= @toDateStr
	and (isnull(@stCode,0) = 0 or StCode = @stCode)
	and (isnull(@lineCode,0) = 0 or lineCode = @lineCode)
	group by ContDate
	order by  ContDate asc


end
