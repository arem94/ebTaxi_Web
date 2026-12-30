Create proc [dbo].[Node_Api_Driver_Trip_Score_Reason]
 @driverCode Bigint
,@smartCode Bigint
,@carCode Bigint
,@tripCode int
AS
BEGIN

	declare @isInPerson int = 0
	select @isInPerson = 1 from  tblAccessibilityTrip
	left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
	where tripCode = @tripCode
	and withoutDestination = 1


	if(@isInPerson=1)
	begin
		select 11 as code ,'قیمت خوب نبود' as title 
	end
	else
	begin
		select 10 as code ,'عدم رضایت از مشتری' as title 
		union all
		select 11 as code ,'قیمت خوب نبود' as title 
		union all
		select 12 as code ,'عدم رضایت از ثبت سفر اپراتور' as title 

	end
end