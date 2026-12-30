

Create procedure [dbo].[Node_Api_Driver_Accessibility_Get]
@carCode int,
@driverCode int,
@smartCode int
as
BEGIN
	declare @classCode int
	set @classCode = dbo.Node_GetDriverCarClass(@driverCode)

	select 	'همکار گرامی،مستحضر باشید تنظیم کلیه موارد این بخش الزامی است و اختصاص سرویس ها برای شما بر اساس تنظیمات این بخش میباشد.' as accessibilityDesc

	select  t4.id as aCode,
			t4.title,
			cast (isnull(t5.isEnable ,0) as bit) as isEnable
	from tblAccessibilities t4
	left outer join (
		select t1.id,t2.isEnable,t3.lockAccessibilities from tblAccessibilities t1
		left outer join tblAccessibilityOwner t2 on t1.id = t2.accessibilityCode
		left outer join DrvCar t3 on t2.ownerCode = drvCarAutoId 
		where DrvCode = @smartCode
		and CarCode = @carCode 
		and (Todate is null
		or toDate = '1   /  /  ')
	) as t5 on t4.id = t5.id
	where showDriver = 1
	and t4.id not in  (Select value from STRING_SPLIT(isnull(t5.lockAccessibilities,''),','))
	and (classCode is null or @classCode in (select value from string_split(classCode,',')))
	order by sortOrder desc


END