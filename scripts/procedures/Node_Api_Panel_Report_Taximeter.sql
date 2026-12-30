Create proc [dbo].[Node_Api_Panel_Report_Taximeter]
@offset int = 0,
@ph char(1),
@p2 int,
@p3 int,
@smartCode bigint,
@carCode int,
@natCode varchar(10),
@lineNum int,
@driverCode BigInt,
@firstName varchar(50),
@lastName varchar(50),
@fromTime date
as
begin

	--declare @fromDateStr date =  @fromTime
	----dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime))) 
	--declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime)))
	
	
	select 
	distance,
	movingTime,
	stopTime,
	price,
	tariffCode,
	driverCode,
	smartCode,
	startDate,
	endDate,
	uuid as tmUuid,
	chairPosition,
	Drivers.Name as firstName,
	Drivers.Family as lastName,
	Drivers.Mobile as drvMobile,
	Khodro.MobGPS as carMobile,
	incomePrice,
	pricePerKM,
	sex,
	pricePerStopingMin as pricePerStoppingMin,
	tariffName as tmType,
	p2,
	p3,ph,pIran,khodro.color,
	Tname as carType
	,path
	from ebLogs.dbo.tblTaxiMeter t1
	left outer join Drivers on Drivers.ParNo = smartCode
	left outer join CarClassTaximeter on tariffCode = tId
	left outer join Khodro on  Khodro.id =carCode
	left outer join CarType on CType = TCode
	left outer join CarKhat on CarKhat.CarId = Khodro.Id and isnull(CarKhat.ToDate,'') = ''
	left outer join ebLogs.dbo.tblTaxiMeterPath t2 on t2.tmId = t1.tmId
	where 
	( isnull(@carCode,'')='' or Khodro.id = @carCode ) 
	and 
	(isnull(@lineNum,'')='' or CarKhat.KhatId = @lineNum ) 
	and 
	(@fromTime is null or cast(t1.startDate as date) = @fromTime ) 
	and 
	( isnull(@driverCode,'')='' or CarKhat.Khat2 = @driverCode ) 
	and 
	( isnull(@p2,'')='' or p2 = @p2 ) 
	and 
	(isnull(@p3,'')='' or p3 = @p3  ) 
	and 
	(isnull(@ph,'')='' or ph LIKE '%'+@ph+'%'   ) 
	and 
	(Khodro.id in (select carCode from DrvCar
						left outer join Drivers on DrvCode = parNo 
						where
						([Name] LIKE '%'+@firstName+'%'   or isnull(@firstName,'')='') 
						and
						([Family] LIKE '%'+@lastName+'%'  or isnull(@lastName,'')='') 
						and
						([NatCode] LIKE '%'+@natCode+'%' or isnull(@natCode,'')='') 
						and 
						([ParNo] = @smartCode or isnull(@smartCode,'')='')
					)
					or (isnull(@lastName,'')=''
					and isnull(@firstName,'')=''
					and isnull(@natCode,'')=''
					and isnull(@smartCode,'')='')
	)
	order by t1.Id desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end
