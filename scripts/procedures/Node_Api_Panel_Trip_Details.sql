Create proc [dbo].[Node_Api_Panel_Trip_Details]
@tripCode int,
@userCode int
As
Begin

	declare @centerLat numeric(18,6)
	declare @centerLng numeric(18,6)

	select @centerLat = centerLat,@centerLng = centerLon from  MapCities
	
	declare @opVoiceUrl varchar(500) =null
	select @opVoiceUrl= opVoiceUrl from Savabet

	select top 1
	ContId as tripCode,
    case 
	  when [status]=0 then 'اعزام نشده' 
	  when [status]=1 and [Finished] = 1 then 'اتمام شده'

	  when [status]=1 then 'اعزام شده' 
	  when [status]=6 then 'كنسل شده' 
	  when [Finished] = 1 then 'اتمام شده'
	  else dbo.getStrStatus([status])  end as statusStr,


    [status],
	case when isnull(userChId,0) <> 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
			 when Presence = 1 then 'سفر حضوری'
			 when FreeService = 1 then 'دریافت آزاد'
			 else 'دریافت اولویت' end as acceptTypeStr,
	agentType,
	dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,
	[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
	tripCount,
	dbo.Node_2DateTime(ISNULL(ContDate,0),ISNULL(ContTime,0)) as callDate,
    dbo.Node_2DateTime(ISNULL(SendDate,0),ISNULL(SendTime,0)) as sendDate,
	dbo.Node_2DateTime(ISNULL(finishDate,0),ISNULL(finishTime,0)) as endDate,
    ISNULL(CarType.Tname,'') as carType,
    ISNULL(Khodro.Color,'') as carColor,
	isnull(Presence,0) as isPresence,
	case when sendTo is null then 1 else 0 end as isFree,
    ISNULL(tripTemp.taxicode,0) as driverCode,
    ISNULL(MobCar,0) as drvMobile,
    isnull(MoshCode,0) as custCode,
    isnull(MoshName,0) as custName,
    isnull(MoshZone,0) custMobile,
    isnull(Moshtel,0) custTel,
    concat( isnull(tripTemp.sharh,''),case when changeStOp is null then '' else concat('[ تغییر به ',tripTemp.stCode,' توسط ',changeStOp,' ]') end)  as tripDesc,
	contTime as callTime,
	sendTime as sendTime,
	arrivedTime,
	pugTime,
	seenTime,
	finishTime as endTime,
	tripTemp.sharh as dynamicDesc,
    isnull(sharhSabet,'') as defDesc,
    concat(
		case when cancelTypeDrv is not null then concat( 'راننده درخواست  ',(select type from cancelType where cancelTypeDrv = id),' ارسال و سپس	') else null end, isnull(dest,0)
		,' | ',case when status = 0 then ''
			 when Presence = 1 then 'سفر حضوری'
			 when isnull(userChId,-1) = 0 then 'ارسال مستقیم توسط سیستم '
			 when isnull(userChId,-1) > 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
			 when FreeService = 1 then 'دریافت آزاد'
			 else 'دریافت توسط راننده' end,' | ',
	dbo.Node_GetAgentTypeStr(agentType),' | ',
	dbo.GetTripStatusStr(tripTemp.ContId),' | ',
	case  when status = 0 then '' 
		  when isnull(driverPolicyAccept,0) = 0 then 'آزاد' 
		  else   concat('نوبت ',driverPolicyAccept,' ایستگاه ',driverStationAccept) end,' | ',
		  accessibilityStr
 

	) sysDesc,
    isnull(SerType,0) tripType,
	Moshtarek.MoshAddr as originAddr,
	tripTemp.stCode as originSt,
    isnull(maghsad,0) d1Address,
    tripTemp.stcode2 as d1StCode,
    isnull(maghsad2,0) d2Address,
    isnull(stcode2,0) d2StCode,
    isnull(cancelType.Type,'') as cancelType,
    isnull(Mabdef,0) tripPrice,
    isnull(MabSer,0) finalPrice,
	concat(dbo.AddSeperator(cast(isnull(MabSer,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as finalPriceStr,
	concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,
	dbo.Node_GetTripPriceDiscountDesc(contid) as priceDesc,

    isnull(Ph,0) ph,
    isnull(P2,0) p2,
    isnull(P3,0) p3,
    isnull(Piran, 0) pIran,
    isnull(Drivers.Name, '') drvName,
    isnull(Drivers.Family, '') drvFamily,
    isnull(tripTemp.stopTime,0) stopTime,
	isnull(travelRoute.path,tblTripPath.routePath) as path,
	tblTripPath.routePath as pathNeshan,
	travelRoute.path as pathDriver,


    (case when (dbo.GetEnableChangePriceOpr()=1 and isnull(Finished,0)=0) then 1 else 0 end) as priceChangeEnable,
    0 as priceChangeEnable,
	case when isnull(voipId,'') ='' then '' else concat( @opVoiceUrl,voipId) end as voipUrl,
    isnull(extraKm,0) as extraKm,
    isnull(tripTemp.extraFare,0) as fareExtra,
    isnull(tripTemp.fareAlternative,0) as fareAlternative,
    isnull(minFare,0) as minFare,
    isnull(PayType,0) as payType,
    isnull(a.user04,0) as opTel,
    isnull(b.user04,0) as opBisim,
    isnull(finished,0) as finished,
    isnull(tripTemp.EshCode,0) as eshCode,
	CONCAT(p2,ph,p3,'-',Piran) as plaque,
	isnull(accessibilityStr,'') as tags,
	calcDistance,
	concat(dbo.AddSeperator(calcDistance),' متر' )	calcDistanceStr,
	totalDistance,
	totalDuration,
	concat(tripTemp.totalDuration/60,' دقیقه') 	durationStr,
	concat(cast( tblTripPath.traffic/60.0 as numeric(18,1)) ,' دقیقه') as trafficStr,
	calcPrice,
	
	concat(dbo.AddSeperator(cast(calcPrice*dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit() )	calcPriceStr,
	isnull(pugLat,@centerLat) initLat,
	isnull(pugLon,@centerLng) initLng,
	driverTaxiMeterPrice,
	tblTripPath.routeSummary as routePathStr,
	concat(cast(travelRoute.distance/1000.0 as numeric(18,2)),' کیلومتر') as distanceTaxiMeterStr,
	concat((travelRoute.duration-travelRoute.stopTime)/60,' دقیقه') as durationTaxiMeterStr,
	concat(travelRoute.stopTime/60,' دقیقه') as stopTimeTaxiMeterStr,
	fromLat,
	fromLon as fromLng,
	toLat,
	toLon as toLng,
	ttp.tariffCode ,
	isnull(stepPriceStage,0) as stepPriceStage,
	isnull(stepCount,0) as stepPriceCount,
	isnull(stepPrice,0) as stepPriceValue,

	(select string_agg(accessibilityCode,',')
	 from (
			select accessibilityCode 
			from tblAccessibilityTrip 
			where tripCode = @tripCode 
			group by accessibilityCode  
		  )as a
     ) as accessibilities
	
	from (select * from Contacts where contid= @tripCode) as tripTemp

    left outer join Moshtarek on(MoshID=MoshCode)
    left outer join manageTaxi.dbo.Users a on(a.User01=tripTemp.UserId)
    left outer join manageTaxi.dbo.Users b on(b.User01=tripTemp.UserchId)
    left outer join khodro on(id=KhodroCode)
    left outer join DrvCar on(Carcode=Id and drvcode = hoshCode  and  DrvCar.toDate is null)
    left outer join CarKhat on(CarId=Id and CarKhat.toDate is null)
    left outer join Drivers on(ParNo=DrvCode)
    left outer join CarType on (CarType.TCode=Khodro.CType)
    left outer join CancelType on (tripTemp.cancelType=cancelType.id)
	left outer join CancelType cancelDriver on (tripTemp.cancelTypeDrv=cancelType.id)
	left outer join EbLogs.dbo.tblTaxiMeter as tm on contid = tm.tripCode
	left outer join tblTripAlarmLogs on contId = tblTripAlarmLogs.tripCode and ([policy] = '1' or [policy] = '2')  and taxicode like sendTo
	left outer join tblPassengerTripCount on MoshTel = callerId
	left outer join travelRoute on contid = serviceId
	left outer join tblTripPath on contid= tblTripPath.tripCode
	OUTER APPLY (
		SELECT TOP 1 *
		FROM tblTripPrice ttp 
		where  ttp.tripCode = contId
		order by id desc
	) ttp
	left outer join tblTariff on ttp.tariffCode = tid

	where
    ((isnull(@tripCode,0)=0)or( tripTemp.contId=@tripCode))

	order by tblTripPath.id desc 

end
