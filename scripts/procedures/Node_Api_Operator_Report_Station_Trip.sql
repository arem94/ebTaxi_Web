Create proc [dbo].[Node_Api_Operator_Report_Station_Trip]
@stCode int = 0,
@opCode int =0
AS
BEGIN
	
	declare @viewLast10StService int = 0 
	declare @viewDistInLast10Trip int = 0
	
	select 
	 @viewLast10StService = isnull(viewLast10StService,0)
	,@viewDistInLast10Trip = isnull(viewDistInLast10Trip,0) 
	from Savabet

	select top 10 
	ContTime as callTime, 
	taxiCode as driverCode,
--	maghsad+ case when Presence = 1 then ' (حضوری)' else '' end as [description]
	case when Presence = 1 then ' (حضوری)' else Moshtarek.MoshAddr  end as [description],
    case 
	  when [status]=0 then 'اعزام نشده'  
	  when [status]=1 then 'اعزام شده' 
	  when [status]=6 then 'كنسل شده'  
    else 'نا مشخص'  end as statusStr,
	[status] ,
	case when isnull(driverPolicyAccept,0) = 0 then 'آراد'  else   concat('نوبت ',driverPolicyAccept,' ایستگاه ',driverStationAccept) end as driverTurnOver,
	
	case when isnull(userChId,0) <> 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
			 when Presence = 1 then 'سفر حضوری'
			 when FreeService = 1 then 'دریافت آزاد'
			 else 'دریافت اولویت' end as acceptTypeStr,

	case when isnull(userChId,0) <> 0 then 0
			 when Presence = 1 then 3
			 when FreeService = 1 then 2
			 else 1 end as acceptType,
	agentType

	from  Contacts
	left outer join Moshtarek on moshCode= moshId
	where StCode = @stCode
	and @viewLast10StService = 1
	order by ContDate desc,ContTime desc

END