Create proc [dbo].[Node_Api_Panel_Shift_Pattern_Release]
@userCode int,
@fromDate date,
@toDate date
as
begin


	Update tblShiftDetails set archiveDate = getDate(),archiveUser = @userCode


	--DECLARE @fromDate DATE = '2024-10-23';
	--DECLARE @toDate   DATE = '2024-12-05';
	
	;WITH Dates AS (
	    SELECT @fromDate AS shiftDate
	    UNION ALL
	    SELECT DATEADD(DAY, 1, shiftDate)
	    FROM Dates
	    WHERE shiftDate < @toDate
	),
	NumberedDates AS (
	    SELECT 
	        shiftDate,
	        ROW_NUMBER() OVER (ORDER BY shiftDate) AS rn
	    FROM Dates
	)

	INSERT INTO tblShiftDetails (
      shiftCode, shiftGroupCode, shiftDate, forceAbsence, forcePresence,createDate,createUser
	)
	SELECT 
    p.shiftCode,
    p.shiftGroupCode,
    d.shiftDate,
    p.forceAbsence,
    p.forcePresence,
	getDate(),
	@userCode
	FROM NumberedDates d
	JOIN tblShiftPattern p
	    ON ((d.rn - 1) % (SELECT max(dayNumber)  FROM tblShiftPattern  where shiftGroupCode = p.shiftGroupCode)) + 1 = p.dayNumber
	OPTION (MAXRECURSION 0);	


	select 1 as status ,'با موفقیت وارد شد' as msg
end
