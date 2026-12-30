Create proc [dbo].[Node_Api_Driver_Report_Station_Trip]
   @driverCode bigint = 0
 , @smartCode bigint = 0
 , @carCode bigint = 0
 , @stCode int = 0
AS
BEGIN
	
	declare @viewLast10StService int = 0 
	declare @viewDistInLast10Trip int = 0
	
	select 
	 @viewLast10StService = isnull(viewLast10StService,0)
	,@viewDistInLast10Trip = isnull(viewDistInLast10Trip,0) 
	from Savabet

	select top 25 
	dbo.Node_2DateTime(contDate,isnull(sendTime,contTime)) as callTime, 
	isnull(taxiCode,0) as driverCode,
--	maghsad+ case when Presence = 1 then ' (حضوری)' else '' end as [description]
	case when Presence = 1 then ' (حضوری)' else 
		concat(Moshtarek.MoshAddr,case when status = 6 then concat(' (لغو ',isnull(cancelType.Type,'توسط مهمان'),')')
			
		else '' end 
		,case when ContactsTemp.gender=0 then  '[خانم]' else '' end
		,case when accessibilityStr is null or accessibilityStr = '' then '' else ' ['+accessibilityStr+'] ' end
		,case when dest is null or accessibilityStr = ''  then '' else ' ['+dest+'] ' end
		,' [مقصد : ',maghsad,']') end as [description],
	case when isnull(driverPolicyAccept,0) = 0  then 'آزاد' else   concat('نوبت ',driverPolicyAccept,' ایستگاه ',driverStationAccept) end as driverTurnOver,
	case when status = 6 then -1
				 when isnull(taxiCode,0) = 0 then 0
				 when isnull(Presence,0) = 1 then 1
				 when isnull(userChId,0) > 0  then 2 
				 when isnull(FreeService,0) = 1 then 3
				 else 4 end as acceptType
	from  ContactsTemp
	left outer join cancelType on cancelType.id = cancelTypeDrv
	left outer join Moshtarek on moshCode= moshId
	where StCode = @stCode
	
	and (Status = 6 or status = 1)
	and  isnull(Presence,0) = 0
	and @viewLast10StService = 1
	order by ContDate desc,ContTime desc

END