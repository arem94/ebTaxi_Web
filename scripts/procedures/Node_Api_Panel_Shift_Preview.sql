Create proc [dbo].[Node_Api_Panel_Shift_Preview]
@userCode int,
@lineCode int,
@stCode int
as
begin
	DECLARE @cols NVARCHAR(MAX) = '';
	DECLARE @query NVARCHAR(MAX) = '';
	
	-- گرفتن لیست ستون‌های pivot (shiftCodeها)
	SELECT @cols = STRING_AGG(QUOTENAME(shiftName), ',')
	FROM (SELECT DISTINCT shiftName,lineCode,stCode FROM tblShiftDetails 
		left outer join tblShiftHeader on shiftCode = tblShiftHeader.id
		where isnull(forceAbsence,0) = 0 
		and (tblShiftHeader.archiveDate is null or tblShiftHeader.archiveDate >= getDate())
		and (isnull(@lineCode,0) = 0 or lineCode = @lineCode)
		and (isnull(@stCode,0) = 0 or stCode = @stCode)
		
		) AS x;
	

	-- ساخت کوئری pivot داینامیک
	SET @query = '
	WITH agg AS (
	    SELECT 
	        shiftDate,
			shiftName,
	        STRING_AGG(CAST(shiftGroupName AS VARCHAR(50)), '','') AS shiftGroupCodes
	    FROM tblShiftDetails
		left outer join tblShiftGroups on shiftGroupCode = tblShiftGroups.id
		left outer join tblShiftHeader on shiftCode = tblShiftHeader.id
	
		where tblShiftDetails.archiveDate is null
		and isnull(forceAbsence,0) = 0
	    GROUP BY shiftDate, shiftName
	)
	
	SELECT dbo.Node_2ShamsiDate(shiftDate) as [تاریخ], ' + @cols + '
	FROM agg
	PIVOT (
	    MAX(shiftGroupCodes)
	    FOR shiftName IN (' + @cols + ')
	) AS p
	ORDER BY shiftDate;
	';

	-- اجرای کوئری
	EXEC sp_executesql @query;
	
end
