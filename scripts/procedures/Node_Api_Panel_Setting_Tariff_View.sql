Create proc [dbo].[Node_Api_Panel_Setting_Tariff_View]
@userCode int,
@classCode int,
@carType int,
@fromTime datetime2(7),
@toTime datetime2(7),
@lineCode int,
@isShowArchive int
as
begin


	select 
	t.useInAppSevice,
	t.useInCallSevice,
	t.useInTaximeter,
	t.tariffName,
	t.classCode,
	t.lineCode,
	t.companyCode,
	Khat.KhName as lineName,
	company.Coname as companyName,
	t.minPriceDay,
	t.minPriceNight,
	t.incomePrice,
	t.pricePerKM,
	t.pricePerStopingMin,
	t.pricePerMovingMin,
	t.freeDistance,
	t.freeStopTime,
	t.freeMoveTime,
	t.roundNumber,
	t.maxStopSpeed,
	t.startStation,
	t.endStation,
	t.nightFrom,
	t.nightTo,
	t.increasePersentNight as nightPercent,
	t.increasePersentDay as dayPercent,
	t.weatherAddedPercent as specialPercent,
	t.coolerPrice,
	t.insurancePrice,
	t.extraPassenger,
	t.extraLoad,
	t.returnServicePerc as back2originPercent,
	t.percentSecondPathFromStartPrice,
	t.tId,
	CarClass.className,
	t.saveDate,
	t.archiveDate,
	t.parkingPrice,
	t.staticPrice,
	t.toArea,
	t.carDegree,
	case when (archiveDate > GETDATE() or archiveDate is null) then 0 else 1 end as isArchive
	from  CarClassTaximeter as t
	left outer join CarClass on classCode = classId
	left outer join Company on CoId = CompanyCode
	left outer join Khat on KhCode  = lineCode
	where (((archiveDate > GETDATE() or archiveDate is null) and isnull(@isShowArchive,0) = 0) or isnull(@isShowArchive,0) = 1)
	and (isnull(@classCode,0) = 0  or @classCode = t.classCode)
	and (isnull(@carType,0) = 0  or @carType = t.carType)
	and (isnull(@lineCode,0) = 0  or @lineCode = t.lineCode)
    and(@fromTime is null or (@fromTime <=archiveDate and @fromTime >= saveDate))

end

