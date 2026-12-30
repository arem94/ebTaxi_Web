Create proc [dbo].[Node_Api_Panel_IO_Point_ReportServiceCountPerHour]
 @companyCode int
,@lineCode int
,@userCode int
,@stCode int
,@date datetime2(7) = null
AS
BEGIN
	declare @dateSearch char(10) = dbo.Node_2ShamsiDate(@date);

	WITH Numbers AS (
	    SELECT 0 AS Number
	    UNION ALL
	    SELECT Number + 1
	    FROM Numbers
	    WHERE Number < 23
	)


	SELECT Number as hourLabel, sum(case when contId > 0 then 1 else 0 end) as hourCount
	FROM Numbers left outer join Contacts on 
	ContDate = @dateSearch
	and cast(substring(Conttime,1,2) as int) = Number
	left outer join stations on stId = stCode
	where 
	( 
		(isnull(@stCode,-1) = -1 or StCode = @stCode)
		and
		(isnull(@lineCode,-1)  = -1 or lineCode = @lineCode)
	)
	group by Number

end

