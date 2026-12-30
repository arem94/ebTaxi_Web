Create proc [dbo].[Node_Api_Operator_Trip_Details_V2]
@opCode int,
@tripCode bigint ,
@reqCode int = 0,
@callResultId int  = 0
as
begin

	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0

	select @opVoiceUrl= opVoiceUrl from Savabet

	declare @distance int
	select @distance = dbo.Distance(ost.Lat,ost.Long,dst.Lat,dst.Long) from  Contacts
	left outer join Stations ost on ost.StId = stCode
	left outer join Stations dst on dst.StId = stCode2
	where contid  = @tripCode



	if(@callResultId > 0)
	begin
		select 
		concat(user04,'-',opCode	)  as custName,
		dbo.Node_2ShamsiDate(dbo.Node_TimestampUTC2DateTime(startTime)) as callDate,
		dbo.Node_2Time(dbo.Node_TimestampUTC2DateTime(startTime)) as callTime,
		user05 drvMobile,
		dbo.Node_NormalizePhone( caller) as custMobile,
		dbo.Node_NormalizePhone( caller) as  custTel,
		concat( @opVoiceUrl,voiceId)  as voipUrl,
		concat('شماره تماس مهمان : ',tblCallResult.caller) as tripDesc,
		concat('',case when opCode is null then 'عدم اتصال به اپراتور' else  isnull(optionStr,'عدم ثبت توسط اپراتور')  end ) as statusStr,
		6 as [status]
		from  tblCallResult 
		left outer  join tblCallResultOptions on  opResult = optionId
		left outer join ManageTaxi.dbo.users on opCode = user01
		where tblCallResult.id = @callResultId
	end
	else
	begin
		select distinct
		travelRoute.taxiCode,
		cast( isnull(fromLat,0) as numeric(18,6)) as pugLat,
		cast( isnull(fromLon,0) as numeric(18,6)) as pugLng,
		pugTime,
		pugDate,
		startLat as sendLat,
		startLng as sendLng,
		endLat,endLng,
		travelRoute.path,
		isnull(travelRoute.duration/60,0)  as duration, 


		contacts.stopTime  as stopTime, 
		travelRoute.movingTime/60  as movingTime, 
		travelRoute.distance  as distance, 
		dbo.AddSeperator(travelRoute.price*dbo.GetCurrencyExchangeRate()) as price,
		dbo.AddSeperator(travelRoute.movingPrice*dbo.GetCurrencyExchangeRate()) as movingPrice,
		dbo.AddSeperator(travelRoute.stoppingPrice*dbo.GetCurrencyExchangeRate()) as stoppingPrice,
		dbo.AddSeperator(cast(travelRoute.distancePrice*dbo.GetCurrencyExchangeRate() as numeric(18,0))) as distancePrice,
		dbo.AddSeperator(travelRoute.extraFare*dbo.GetCurrencyExchangeRate()) as extraFare,
		dbo.GetCurrencyUnit() as currencyUnit,
		travelRoute.increasePersent  as increasePersent, 
		isnull(dbo.AddSeperator(travelRoute.firstPrice*dbo.GetCurrencyExchangeRate()),0) as firstPrice,
		dbo.AddSeperator((travelRoute.distancePrice-travelRoute.firstPrice)*dbo.GetCurrencyExchangeRate())as afterPrice,
	
		travelRoute.freeStopTime/60  as freeStopTime, 
		dbo.AddSeperator(travelRoute.incomePrice*dbo.GetCurrencyExchangeRate()) as incomePrice,
		dbo.AddSeperator(travelRoute.minPrice*dbo.GetCurrencyExchangeRate()) +' ' +dbo.GetCurrencyUnit()as minPrice,
		dbo.AddSeperator(travelRoute.pricePerMovingMin*dbo.GetCurrencyExchangeRate()) +' ' +dbo.GetCurrencyUnit()as pricePerMovingMin,
		isnull(dbo.AddSeperator((travelRoute.firstPricePerKM*dbo.GetCurrencyExchangeRate())),0) as firstPricePerMeter,
		dbo.AddSeperator((travelRoute.pricePerKM*dbo.GetCurrencyExchangeRate())) as pricePerMeter,
		isnull(travelRoute.firstKM ,0) as firstMeter, 
		dbo.AddSeperator(travelRoute.stopPricePerMin*dbo.GetCurrencyExchangeRate()) +' ' +dbo.GetCurrencyUnit()as stopPricePerMin,
		travelRoute.freeDistance  as freeDistance, 
		case when isnull(userChId,0) <> 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
				 when Presence = 1 then 'سفر حضوری'
				 when FreeService = 1 then 'دریافت آزاد'
				 else 'دریافت اولویت' end as acceptTypeStr,
		agentType,
		dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,
		dbo.GetTripStatusStr(contacts.ContId) as tripStatusStr,
		case when isnull(driverPolicyAccept,0) = 0 then  'آزاد' else   concat('نوبت ',driverPolicyAccept,' ایستگاه ',driverStationAccept) end as driverTurnOver,
		isnull(c.user04,0) as opChangeSt,
		a.userSip as opSipCode,
		isnull(travelRoute.neshanDistance,0) as neshanDistance, 
		encryptId,
		case when t1.distance > 40000 and t2.driverCode is null then 'نیاز به بررسی مجدد' else CancelType.Type end as statusStr,
		6 as [status],

		ISNULL(ContDate,0) as callDate,
		ISNULL(ContTime,0)  as callTime,
		ISNULL(SendDate,0)  as sendDate,
		ISNULL(SendTime,0)  as sendTime,
		ISNULL(finishDate,0)  as endDate,
		ISNULL(finishTime,0)  as endTime,
		ISNULL(CarType.Tname,'') as carType,
		ISNULL(Khodro.Color,'') as carColor,
		ISNULL(contacts.taxicode,0) as drvCode,
		ISNULL(dbo.[Node_NormalizePhone]( Drivers.Mobile),0) as drvMobile,
		isnull(MoshCode,0) as custCode,
		isnull(MoshName,0) as custName,
		dbo.[Node_NormalizePhone] (isnull(MoshZone,0)) custMobile,
		isnull(Moshtel,0) custTel,
		concat(case when @distance<2600 then
		'این سفر داخلی است و احتمال این که کنسلی جهت سوء استفاده باشد لذا اول با مهمان تماس بگیرید و در صورت تایید مهمان سپس ان را کنسل نمایید'
		when  t1.distance>40000 then 'با توجه به مسافت بالای این سفر جهت اطمینان خاطر از صحت موقعیت های ثبت شده مبدا و مقصدهای این سفر را مجدد بررسی نمایید'
		else '' end, isnull(Contacts.sharh,'')) as tripDesc,
		isnull(sharhSabet,'') as defDesc,
		isnull(dest,0) sysDesc,
		isnull(SerType,0) tripType,
		ContId as tripCode,
		isnull(moshaddr,0) as oAddress,
		isnull(stcode,0) as oStCode,
		isnull(maghsad,0) d1Address,
		Contacts.st3 as d1StCode,
		isnull(maghsad2,0) d2Address,
		isnull(stcode2,0) d2StCode,
		isnull(cancelType.Type,'') as cancelType,
		isnull(Mabdef,0) tripPrice,
		isnull(MabSer,0) finalPrice,
		isnull(Ph,0) ph,
		isnull(P2,0) p2,
		isnull(P3,0) p3,
		isnull(Piran, 0) pIran,
		isnull(Drivers.Name, '') drvName,
		1 as cityCode,'مشهد' as cityName, 36.285000 as centerLat,	59.611280 as centerLng ,
		contacts.accessibilityStr as accessibilitiesStr,
		(select STRING_AGG(accessibilityCode,',') from  tblAccessibilityTrip where tripCode = contid) as accessibilities,
		concat(
			concat(totalDuration/60,' دقیقه'),',',
			case when calcPrice > 0 then concat('حدود کرایه ',cast(calcPrice*dbo.getCurrencyExchangeRate() as numeric(18,0)),' ',dbo.GetCurrencyUnit()) else null end,',',
			isnull(Contacts.accessibilityStr,'')
		) as tags,
		isnull(Drivers.Family, '') drvFamily,
		(case when (dbo.GetEnableChangePriceOpr()=1 and isnull(Finished,0)=0) then 1 else 0   end) as priceChangeEnable,
	--	0 as priceChangeEnable,
		isnull(extraKm,0) as extraKm,
		isnull(Contacts.extraFare,0) as extraFareContact,
		isnull(minFare,0) as minFare,
		isnull(backToOrigin,0) as backToOrigin,
		isnull(extraLoad,0) as extraLoad,
		isnull(extraPassenger,0) as extraPassenger,
		isnull(PayType,0) as payType,
		isnull(a.user04,0) as opTel,
		isnull(b.user04,0) as opBisim,
		isnull(finished,0) as finished,
		case when isnull(Contacts.voipId,'') ='' then '' else concat( @opVoiceUrl,Contacts.voipId) end as voipUrl,

		isnull(EshCode,0) as eshCode
		from Contacts
		  left outer join Moshtarek on(MoshID=MoshCode)
		  left outer join manageTaxi.dbo.Users a on(a.User01=Contacts.UserId)
		  left outer join manageTaxi.dbo.Users b on(b.User01=Contacts.UserchId)
		  left outer join manageTaxi.dbo.Users c on(c.User01=Contacts.changeStOp)
		  left outer join khodro on(id=KhodroCode)
		  left outer join DrvCar on(DrvCar.Carcode=Contacts.KhodroCode and Contacts.hoshCode = DrvCar.DrvCode  )
		  left outer join CarKhat on(CarId=Id)
		  left outer join Drivers on(Contacts.hoshCode = Drivers.ParNo)
		  left outer join CarType on (CarType.TCode=Khodro.CType)
		  left outer join CancelType on (Contacts.cancelTypeDrv=cancelType.id)
		  left outer join travelRoute on serviceId = contId 
		  left outer join tblTripPath t1 on t1.tripCode = contId and isnull(t1.isArchive,0) = 0
		  left outer join tblSupportRequest t2 on contid  = t2.tripCode
	
		where contId = @tripCode
	end

end