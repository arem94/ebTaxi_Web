
	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime))) 
	declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime)))
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))) 
	declare @toTimeStr char(8) =  dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))) 


	declare @pageSize int = 200
	if @offset = -1 
	begin
		set @pageSize = 100000
		set @offset = 0
	end
	else
		set @pageSize = 200

	select driverCode ,
	  	smartCode,
		1 as rowNumber,
		tripCount,
		cancelTripCount,
		lineCode,
		natCode,
		sum(tripCount) OVER () AS totalCount,
		sum(cancelTripCount) OVER () AS totalCancelCount,
		(sum(tripCount) OVER () - sum(cancelTripCount) OVER ()) AS successCount,
		mobile,
		driverName,
		driverType,
		plaque ,
		p2,p3,ph,
		carCode
	from (
	select khat2 as driverCode ,isnull(smartCode,dbo.Node_DriverCode2OwnerSmartCode(khat2)) as smartCode,
		ROW_NUMBER() over (order by isnull(tripCount,0)  desc) as rowNumber,
		isnull(tripCount,0) as tripCount,
		isnull(cancelTripCount,0) as cancelTripCount,
		KhatId as lineCode,
		Drivers.NatCode as natCode,
		sum(tripCount) OVER () AS totalCount,
		sum(cancelTripCount) OVER () AS totalCancelCount,
		(sum(tripCount) OVER () - sum(cancelTripCount) OVER ()) AS successCount,
		drivers.Mobile as mobile,
		concat(drivers.Name,' ',drivers.Family) as driverName,
		case when t3.Type = 1 then 'مالک' else 'کمکی' end as driverType,
		
		dbo.Node_GetDriverPlaqueStr(khat2) as plaque ,
		p2,p3,ph,
		isnull(a.carCode,carId) as carCode,
		CRow

	from carKhat 
	full outer join (
		select 
		taxicode as driverCode, 
		hoshCode as smartCode,
		count(*) as tripCount,
		sum(case when status= 6 then 1 else 0 end) as cancelTripCount,
		khodroCode as carCode
		from Contacts
		left outer join stations on stCode = Stations.StId
		where ( (@toDateStr >= contDate ))
			and( (@fromDateStr <=contDate ))
			and (isnull(@lineCode,0) = 0 or @lineCode = isnull(lineCode,0))
			and ((
					(isnull(@fromCode,0)=0 or taxiCode>=@fromCode)
					and
					(isnull(@toCode,0)=0 or taxiCode<=@toCode )
				))
			and isnull(cancelTypeDrv,-1) <> 1 
		group by taxicode,hoshCode,khodroCode
	) as a on a.driverCode = khat2 and a.carCode = carkhat.carId and 
		(	
			(carKhat.FromDate <= @fromDateStr and @fromDateStr <= carKhat.ToDate  )
			or
			(carKhat.FromDate <= @toDateStr and @toDateStr <= carKhat.ToDate  )
			or 
			(carKhat.FromDate <= @toDateStr and isnull(carKhat.toDate,'1   /  /  ') = '1   /  /  ')
		)
	left outer join drvCar as t3 on DrvCode = isnull(smartCode,dbo.Node_DriverCode2OwnerSmartCode(khat2)) and t3.carCode = carKhat.carId and t3.toDate is null
	left outer join drivers on isnull(smartCode,dbo.Node_DriverCode2OwnerSmartCode(khat2)) = parno
	left outer join khodro on a.carCode = khodro.id
	where 
		(isnull(@fromServiceCount,0)=0 or tripCount>=@fromServiceCount )
		and (isnull(@toServiceCount,0)=0 or tripCount<=@toServiceCount)

		and (isnull(@lineCode,0) = 0 or @lineCode = isnull(CarKhat.KhatId,0) )
		and
		(
			(
				(isnull(@fromCode,0)=0 or CarKhat.Khat2>=@fromCode)
				and
				(isnull(@toCode,0)=0 or CarKhat.Khat2<=@toCode )
			) or 
			(
				(isnull(@fromCode,0)=0 or  CarKhat.codeInLine>=@fromCode)
				and
				(isnull(@toCode,0)=0 or CarKhat.codeInLine<=@toCode)
			)
		)
		) sss	group by driverCode ,
	  	smartCode,
		tripCount,
		cancelTripCount,
		lineCode,
		natCode,

		mobile,
		driverName,
		driverType,
		plaque ,
		p2,p3,ph,
		carCode
		

		order by isnull(tripCount,0) desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT  @pageSize  ROWS ONLY
