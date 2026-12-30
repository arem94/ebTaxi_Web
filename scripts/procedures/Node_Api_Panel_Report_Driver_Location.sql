Create proc [dbo].[Node_Api_Panel_Report_Drivers_Location]
@stCode int = 0,
@driverCode int = 0,
@active tinyint = 1,
@inActive tinyint = 1,
@inLine tinyint = 1,
@inTrip tinyInt = 1,
@userCode int
as
begin
	declare @5minago datetime2(7) = DateAdd(MINUTE,-5, getDate())
	declare @5minagoStr char(10) = dbo.Node_2Time(@5minago)


	select *,case when saveTime > @5minago then s1 else 0 end as [status] from (
		select 
		Lastlatlon.id,
		latOrginal as lat,
		lngOrginal as lng,
		taxiCod as driverCode,
		dbo.Node_GetDriverName(taxiCod) as driverName,
		dbo.Node_GetDriverPhoneNumber(taxiCod) as driverMobile,
		dbo.Node_GetDriverPlaqueStr(taxiCod) as driverPlaque,
		serviceCode as tripCode,
		concat(CarType.Tname,' ',Khodro.Color) as carType,
		speed,
		cast(1 as bit) as isOrginal,
		bearing,
		dbo.Node_2DateTime(r_date,	r_time) as saveTime, 
		dbo.Node_GetDriverStatus(taxiCod)  as s1
		from Lastlatlon 
		left outer join Khodro on Khodro.id = Lastlatlon.carCode
		left outer join CarType on Khodro.CType = CarType.TCode
		left outer join carKhat on khat2 = taxiCod

		where latOrginal  <> -1
		and latOrginal is not null
		and ((r_date=dbo.GetServerDate() and r_time >= @5minagoStr)  or @driverCode <> 0)
		and	(isnull(@driverCode,0) = 0 or taxicod = @driverCode)
		and (isnull(@stCode,0) = 0 or dbo.Node_isLocationInSt(@stCode,lat,lon,10) = 1)
		and carKhat.ToDate is null

		union all
		select 
		Lastlatlon.id,
		latFake as lat,
		lngFake as lng,
		taxiCod as driverCode,
		dbo.Node_GetDriverName(taxiCod) as driverName,
		dbo.Node_GetDriverPhoneNumber(taxiCod) as driverMobile,
		dbo.Node_GetDriverPlaqueStr(taxiCod) as driverPlaque,
		serviceCode as tripCode,
		concat(CarType.Tname,' ',Khodro.Color) as carType,
		speed,
		cast(0 as bit) as isOrginal,

		bearing,
		dbo.Node_2DateTime(r_date,	r_time) as saveTime, 
		dbo.Node_GetDriverStatus(taxiCod)  as s1
		from Lastlatlon 
		left outer join Khodro on Khodro.id = Lastlatlon.carCode
		left outer join CarType on Khodro.CType = CarType.TCode
		left outer join carKhat on khat2 = taxiCod

		where latFake is not null
		and lat = latFake
		and ((r_date=dbo.GetServerDate() and r_time >= @5minagoStr)  or @driverCode <> 0)
		and	(isnull(@driverCode,0) = 0 or taxicod = @driverCode)
		and (isnull(@stCode,0) = 0 or dbo.Node_isLocationInSt(@stCode,lat,lon,10) = 1)
		and carKhat.ToDate is null


	) as temp
	where 	
	 ((@inActive = 1 and s1 = 0)
		or (@active = 1 and s1 = 1)
		or (@inLine = 1 and s1 = 2)
		or (@inTrip = 1 and s1 = 3))

	order by id desc
end
