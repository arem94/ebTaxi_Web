Create procedure [dbo].[Node_Api_Panel_Driver_Accessibility_History_Get]
@ownerCode int,
@accessibilityCode int
as
BEGIN


	select t1.id,case when t2.isEnable = 1 then 0 else 1 end as isEnable,saveTime,title from tblAccessibilities t1
		left outer join ebLogs.dbo.tblAccessibilityOwner t2 on t1.id = t2.accessibilityCode
		left outer join DrvCar t3 on t2.ownerCode = drvCarAutoId 
		where drvCarAutoId = @ownerCode
		and accessibilityCode = @accessibilityCode
		order by saveTime desc
	

END