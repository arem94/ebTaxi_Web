Create proc [dbo].[Node_Api_Panel_Cars]
@userCode int,
@offset int = 0,
@ph char(1),
@p2 int,
@p3 int,
@smartCode bigint,
@carCode int,
@natCode varchar(10),
@lineNum int,
@driverCode BigInt,
@toDriverCode bigint = null,
@firstName varchar(50),
@lastName varchar(50),
@onlyLocked tinyint = null,
@companyCode int,
@lineCode int,
@classCode int,
@carType int,
@pageSize int = null

as
begin

	if(isnull(@pageSize,0) = 0)
		set @pageSize = 100

	if(@offset=-1)
	begin
		set @offset = 0
		set @pageSize = 100000
	end


	select 
	id as carCode,
	p2,
	ph,
	p3,
	pIran,
	shasi as chassisNum,
	KartNo as vinNum,
	Badane as engineNum,
	model as buildYear,
	Color as color,
	ctype as carType,
	Tname as carTypeName,
	sokht as oilType,
	BimeNo as insuranceNum,
	dbo.Node_2DateTime( BimeDate,'') as insuranceDate,
	dbo.Node_2DateTime( MFaniDate,'') as technicalDate,
	khatId as lineCode,
	khat2 as driverCode,
	dbo.Node_2DateTime( FromDate,'')  as fromDate,
	dbo.Node_2DateTime( ToDate,'')  as toDate,
	sharh as description,
	CarKhat.codeInLine as drv3Car,
	QueCodeVoip as queVoip,
	sipCode as sipNum,
	PriceDayDriver as dailyCommission,
	PercentCallDriver as callPercent,
	PercentIntDriver as appPercent,
	PriceCallDriver as callPrice,
	PriceIntDriver as appPrice,
	khName as lineName,
	mobGps as carPhone,
	carClass  as classCode,
	CarKhat.Shenase as trackingPayment,
	khodro.IMEI as deviceId,
	Khodro.companyCode,
	case when isnull(dbo.Node_isDriverLock(khat2),'')='' then 0 else 1 end as  isLock,
	Khodro.ParDate as operatorLisenceDate,
	Khodro.ParNo1 as operatorLisenceNum,
	COUNT(*) OVER () AS totalCount
	from Khodro
	left outer join CarType on Khodro.CType =  CarType.TCode
	left outer join CarKhat on CarKhat.CarId = Khodro.Id and isnull(CarKhat.ToDate,'') = ''
	left outer join khat on Khat.KhCode = CarKhat.KhatId
	where 
	(Khodro.id = @carCode or isnull(@carCode,'')='') 
	and 
	(CarKhat.KhatId = @lineNum or isnull(@lineNum,'')='') 
	and 
	(Khodro.CarClass = @classCode or isnull(@classCode,'')='') 
	and 
	(Khodro.CType = @carType or isnull(@carType,'')='') 
	and 
	(
		(CarKhat.Khat2 = @driverCode or isnull(@driverCode,'')='') 
		or 
		(CarKhat.codeInLine = @driverCode or isnull(@driverCode,'')='')
		or
		(isnull(@toDriverCode,0)>0 and CarKhat.Khat2 >= @driverCode and CarKhat.Khat2 <= @toDriverCode)
	)

	and 
	(p2 = cast(@p2 as char(2))  or isnull(@p2,'')='') 
	and 
	(p3 = cast(@p3 as char(3)) or isnull(@p3,'')='') 
	and 
	(ph LIKE '%'+@ph+'%'   or isnull(@ph,'')='') 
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
	and 
	(isnull(@onlyLocked ,0) = 0 or (isnull(dbo.Node_isDriverLock(khat2),'')<>'' and isnull(@onlyLocked,0) =1))
	and dbo.Node_IsMemberOfCompany(@userCode,Khodro.companyCode) = 1 
	order by khat2 desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT @pageSize ROWS ONLY
end

