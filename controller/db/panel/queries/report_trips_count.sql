declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate))) 
	declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate)))
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 
	declare @toTimeStr char(8) =  dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 


	select 
	 ContDate as saveDateStr
	 ,count(*) as totalCount
	,sum(case when status = 6 then 1 else 0 end)as cancelCount
	,sum(case when status <> 6 then 1 else 0 end)as successCount 
	,sum(case when agentType = 0 then 1 else 0 end)as fromNativeApp 
	,sum(case when( agentType = 2 or agentType = 1) then 1 else 0 end)as fromWebApp 
	,sum(case when isnull(agentType,3) = 3 then 1 else 0 end)as fromCall 
	,sum(case when agentType = 0 and status = 6 then 1 else 0 end)as fromNativeAppCancel 
	,sum(case when (agentType = 1 or agentType = 2 )and status = 6 then 1 else 0 end)as fromWebAppCancel
	,sum(case when isnull(agentType,3) = 3 and status = 6 then 1 else 0 end)as fromCallCancel 
	,sum(mabSer) as allPrice
	,sum(sum(case when status <> 6 then 1 else 0 end)) OVER () AS monthSuccessCount
	,sum(sum(case when status = 6 then 1 else 0 end)) OVER () AS monthCancelCount
	,sum(count(*)) OVER () AS monthTotalCount

	from Contacts 
	where 
	(@toDate is null or (@toDateStr >= contDate ))
	and(@fromDate is null or (@fromDateStr <=contDate))
	and(isnull(@fromDriverCode,0)=0 or (@fromDriverCode <=taxicode))
	and(isnull(@toDriverCode,0)=0 or (@toDriverCode >=taxicode))
	and(isnull(@fromStCode,0)=0 or (@fromStCode <=StCode))
	and(isnull(@toStCode,0)=0 or (@toStCode >=StCode))
	and isnull(cancelTypeDrv,-1) <> 1 
	group by ContDate
	order by contDate

	