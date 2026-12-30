
declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime))) 
declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))) 

declare @pageSize int = 200
	if @offset = -1 
	begin
		set @pageSize = 100000
		set @offset = 0
	end
	else
		set @pageSize = 200

select t1.natCode,bDate,mobile,sheba,
		khat2 as driverCode,
		drvCode as smartCode,
		carCode,
		cancelCnt + successCnt as tripCount,
		successCnt,
		cancelCnt,
		sum(successCnt) OVER () AS successCount,
		sum(cancelCnt) OVER () AS cancelCount,
        sum(cancelCnt+successCnt) OVER () AS totalCount,

        ROW_NUMBER() over (order by t1.natCode desc) as rowNumber,
		concat(Name,' ',Family) as driverName,
		dbo.Node_GetDriverPlaqueStr(khat2) as plaque ,
		case when t3.Type = 1 then 'مالک' else 'کمکی' end as driverType
from (
	select t8.natCode,sum(successCnt) as successCnt, sum(cancelCnt) as cancelCnt from (
		select natCode,0 as successCnt,0 as cancelCnt from carKhat t5
		left outer join (select *,ROW_NUMBER() OVER (PARTITION BY carCode ORDER BY toDate, drvCarAutoID desc) AS rn from drvCar) t6 on t5.CarId = t6.Carcode and rn = 1 
		left outer join drivers t7 on t6.drvCode = t7.parNo
		where (	
					(t5.FromDate <= @fromDateStr and @fromDateStr <= t5.ToDate  )
					or
					(t5.FromDate <= @toDateStr and @toDateStr <= t5.ToDate  )
					or 
					(t5.FromDate <= @toDateStr and isnull(t5.toDate,'1   /  /  ') = '1   /  /  ')
			  )
		union all
		select natCode,sum(case when status <> 6 then 1 else 0 end) successCnt,sum(case when status = 6 then 1 else 0 end)  as cancelCnt from  Contacts 
		left outer join drivers on parNo = hoshCode
		where contDate >= @fromDateStr and contDate <= @toDateStr
		and isnull(cancelTypeDrv,-1) <> 1 

		group by natCode
	) t8 group by t8.natCode
) as t1 
left outer join (select *,ROW_NUMBER() OVER (PARTITION BY natCode ORDER BY parno desc) AS rn3 from drivers) t2 on t1.natCode =  t2.natCode and rn3 = 1
left outer join (select *,ROW_NUMBER() OVER (PARTITION BY drvCode ORDER BY toDate,drvCarAutoId desc) AS rn from drvCar) t3 on t2.parNo = t3.drvCode and rn = 1
left outer join carKhat t4 on t3.Carcode = t4.CarId and  t4.ToDate is null

where 
		(isnull(@fromServiceCount,0)=0 or (cancelCnt + successCnt)>=@fromServiceCount)
		and (isnull(@toServiceCount,0)=0 or (cancelCnt + successCnt)<=@toServiceCount)

		and (isnull(@lineCode,0) = 0 or @lineCode = isnull(t4.KhatId,0) )
		and
		(
			(
				(isnull(@fromCode,0)=0 or t4.Khat2>=@fromCode)
				and
				(isnull(@toCode,0)=0 or t4.Khat2<=@toCode )
			) or 
			(
				(isnull(@fromCode,0)=0 or  t4.codeInLine>=@fromCode)
				and
				(isnull(@toCode,0)=0 or t4.codeInLine<=@toCode)
			)
		)
order by t1.natCode  desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT  @pageSize  ROWS ONLY
