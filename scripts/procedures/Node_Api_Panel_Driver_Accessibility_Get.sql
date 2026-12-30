Create procedure [dbo].[Node_Api_Panel_Driver_Accessibility_Get]
@ownerCode int
as
BEGIN
	select  t4.id as aCode,
			t4.title,
			cast (isnull(t5.isEnable ,0) as bit) as isEnable
	from tblAccessibilities t4
	left outer join (
		select t1.id,t2.isEnable from tblAccessibilities t1
		left outer join tblAccessibilityOwner t2 on t1.id = t2.accessibilityCode
		left outer join DrvCar t3 on t2.ownerCode = drvCarAutoId 
		where drvCarAutoId = @ownerCode
	) as t5 on t4.id = t5.id	
	--where t4.id not in (2,7,3,12)

END



