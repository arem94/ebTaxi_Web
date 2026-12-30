Create proc [dbo].[Node_Api_Panel_Setting_Tariff_View_V2]
@userCode int,
@classCode int,
@degree int,
@fromTime datetime2(7),
@toTime datetime2(7),
@lineCode int,
@isShowArchive int
as
begin
	SELECT
		t.[tid] as tariffCode,
		t.addedBy,
		t.tariffName ,
		t.companyCode ,
		t.lineCode ,
		t.classCode ,
		t.degree ,
		t.fromSt ,
		t.toSt ,
		t.pricePerKM ,
		t.incomePrice ,
		t.pricePerStoppingMin ,
		t.pricePerTrafficMin ,
		t.pricePerMovingMin ,
		t.maxStopSpeed ,
		t.specialPercent ,
		t.useInTaximeter ,
		t.useInCustomer ,
		t.useInOperator ,
		t.roundNumber ,
		t.startTime,
		t.endTime,
	    CarClass.className,
		coname as companyName,
		khName as lineName
  FROM [EbTaxi].[dbo].[tblTariff]  as t 
  	left outer join CarClass on classCode = classId
	left outer join Company on companyCode = coId
	left outer join Khat on lineCode = KhCode

	where ((([endTime] > GETDATE() or [endTime] is null) and isnull(@isShowArchive,0) = 0) or isnull(@isShowArchive,0) = 1)
	and (isnull(@classCode,0) = 0  or @classCode = t.classCode)
	and (isnull(@lineCode,0) = 0  or @lineCode = t.lineCode)
    and(@fromTime is null or (@fromTime <=[endTime] and @fromTime >= startTime))
	and (t.archiveTime is null or t.archiveTime > getDate())

end


