Create proc [dbo].[Node_Api_Core_Driver_Report_Check]
AS
BEGIN
	
	declare @today char(10) 
	set @today = dbo.Node_2ShamsiDate(getDate())

	SELECT 
		sendTo, 
		tripCode, 
		[policy]
	INTO #TempTripAlarm
	FROM tblTripAlarm  
	WHERE 
		sendTo <> 'NOT_FIND' AND
		sendTo IS NOT NULL AND
		[policy] IN ('1','2','3','4','5','6','7','8') AND
		ISNULL(isSend, 0) = 0


	INSERT INTO tblTripPriorityAlarms (tripCode, driverCode, [policy]) 
	SELECT tripCode, sendTo, [policy] FROM #TempTripAlarm


	MERGE INTO tblDriverReport
	USING (select driverCode,carCode,smartCode from  #TempTripAlarm
			left outer join tblActiveDriver on sendTo = driverCode and isActive = 1
			where isNumeric(sendTo)=1
			group by driverCode,carCode,smartCode)  as driverList
	ON tblDriverReport.driverCode = driverList.driverCode and 	tblDriverReport.smartCode = driverList.smartCode and 	tblDriverReport.carCode = driverList.carCode and [day] = @today
	when  MATCHED  then 
		update Set notAcceptMedium = notAcceptMedium + 1
	when NOT MATCHED then 
		insert  (driverCode,carCode,smartCode,notAcceptMedium,[day])
		values (driverList.driverCode, driverList.carCode, driverList.smartCode,1,@today);
END