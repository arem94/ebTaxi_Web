Create proc [dbo].[Node_Api_Operator_Driver_Turn_Alarm] 
@stCode int,
@opCode int
as
begin	
	select top 100 dbo.Node_2Time(processTime) as time,tripCode,replace(policy,'A' ,'همه') as policy,
	replace(sendTo,'NOT_FIND','تاکسیرانی نبود')  as driverCode
	from  tblTripAlarmLogs
	where sendTo is not null
	and policy in ('1','2','3','4','5','6','7','8')
	and stCode = @stCode

	order by id desc

end
