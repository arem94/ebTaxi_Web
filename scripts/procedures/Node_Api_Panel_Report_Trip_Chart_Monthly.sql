Create proc [dbo].[Node_Api_Panel_Report_Trip_Chart_Monthly]
 @companyCode int
,@lineCode int = null
,@userCode int
,@stCode int = null
,@date int  = null


AS
BEGIN
	declare @fromDateStr char(10) = concat(@date,'/01/01');
	declare @toDateStr char(10) = concat(@date+1,'/01/01');
	SELECT substring(ContDate,1,7) as chartLabel, count(*) as chartValue
	FROM  Contacts 
	left outer join Stations on stCode = stId
	where ContDate >= @fromDateStr
	and ContDate < @toDateStr
	and (isnull(@stCode,0) = 0 or StCode = @stCode)
	and (isnull(@lineCode,0) = 0 or lineCode = @lineCode)
	group by substring(ContDate,1,7)
	order by substring(ContDate,1,7) asc
end
