	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate))) 
	declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate)))
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 
	declare @toTimeStr char(8) =  dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 

	declare @opVoiceUrl varchar(500) =null

	select @opVoiceUrl= opVoiceUrl from Savabet

	select
	
	ContId as tripCode,
    case 
	  when [status]=0 then 'اعزام نشده'  
      when [status]=1 and [Finished] = 1 then 'اتمام شده'

	  when [status]=1 then 'اعزام شده' 
	  when [status]=6 then 'كنسل شده'  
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
    dbo.Node_2DateTime(ISNULL(contacts.SendDate,0),ISNULL(contacts.SendTime,0)) as sendDate,
	dbo.Node_2DateTime(ISNULL(finishDate,0),ISNULL(finishTime,0)) as endDate,
    ISNULL(CarType.Tname,'') as carType,
    ISNULL(Khodro.Color,'') as carColor,
	isnull(Presence,0) as isPresence,
	case when sendTo is null then 1 else 0 end as isFree,
    ISNULL(contacts.taxicode,0) as driverCode,
    ISNULL(MobCar,0) as drvMobile,
    isnull(custCode,0) as custCode,
    isnull(MoshName,0) as custName,
    isnull(moshTel,0) custMobile,
    isnull(Moshtel,0) custTel,
    concat( isnull(Contacts.sharh,''),case when changeStOp is null then '' else concat('[ تغییر به ',Contacts.stCode,' توسط ',changeStOp,' ]') end,' - ',cancelType.[Type])  as tripDesc,
	contTime as callTime,
	contacts.sendTime as sendTime,
	isnull(StRegister.StrInTime,'') as stRInTime,

	arrivedTime,
	pugTime,
	finishTime as endTime,
	contacts.sharh as dynamicDesc,

    isnull(sharhSabet,'') as defDesc,
    isnull(dest,0) sysDesc,
    isnull(SerType,0) tripType,
	Moshtarek.MoshAddr as originAddr,
	Contacts.stCode as originSt,
    isnull(maghsad,0) d1Address,
    Contacts.stcode2 as d1StCode,
    isnull(maghsad2,0) d2Address,
    isnull(stcode2,0) d2StCode,
    isnull(cancelType.Type,'') as cancelType,
    isnull(Mabdef,0) tripPrice,
    isnull(MabSer,0) finalPrice,
	concat(dbo.AddSeperator(isnull(MabSer,0) * dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())	as finalPriceStr,
	concat(dbo.AddSeperator(isnull(Mabdef,0) * dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())	as tripPriceStr,
	dbo.Node_GetTripPriceDiscountDesc(contid) as priceDesc,

    isnull(Ph,0) ph,
    isnull(P2,0) p2,
    isnull(P3,0) p3,
    isnull(Piran, 0) pIran,
    isnull(Drivers.Name, '') drvName,
    isnull(Drivers.Family, '') drvFamily,
    isnull(stopTime,0) stopTime,
    --(case when (dbo.GetEnableChangePriceOpr()=1 and isnull(Finished,0)=0) then 1 else 0   end) as priceChangeEnable,
    0 as priceChangeEnable,
	case when isnull(voipId,'') ='' then '' else concat( @opVoiceUrl,voipId) end as voipUrl,
    isnull(extraKm,0) as extraKm,
	extraFare,
    isnull(minFare,0) as minFare,
    isnull(backToOrigin,0) as backToOrigin,
    isnull(extraLoad,0) as extraLoad,
    isnull(extraPassenger,0) as extraPassenger,
    isnull(PayType,0) as payType,
    isnull(a.user04,0) as opTel,
    isnull(b.user04,0) as opBisim,
    isnull(finished,0) as finished,
    isnull(Contacts.EshCode,0) as eshCode,
	CONCAT(p2,ph,p3,'-',Piran) as plaque,
	@fromDateStr fromDateStr,
	@fromTimeStr fromTimeStr,
	@toDateStr toDateStr ,
	isnull(accessibilityStr,'') as tags ,
	@toTimeStr toTimeStr ,
	routePathStr,
	calcDistance,
	dbo.[Node_GetDriverShiftByTime](Contacts.taxiCode,hoshCode,dbo.Node_2datetime(contdate,conttime)) as shiftName,
	dbo.Node_GetDriverGroupName(Contacts.taxiCode,hoshCode) as groupName,
	Drivers.natCode,
	tblTripPath.distance as distance,
	tblTripPath.duration as duration,
	tblTripPath.traffic as trafficDuration,
	0 as nightTariff,
	0 as dayTariff,
	0 as weatherPercent,
	extraFare as extraFareStr

  from Contacts
    left outer join Moshtarek on(MoshID=MoshCode)
    left outer join manageTaxi.dbo.Users a on(a.User01=Contacts.UserId)
    left outer join manageTaxi.dbo.Users b on(b.User01=Contacts.UserchId)
    left outer join khodro on(id=KhodroCode)
    left outer join DrvCar on(Carcode=Id and drvcode = hoshCode  and  DrvCar.toDate is null)
    left outer join CarKhat on(CarId=Id and CarKhat.toDate is null)
    left outer join Drivers on(ParNo=hoshCode)
    left outer join CarType on (CarType.TCode=Khodro.CType)
    left outer join CancelType on (Contacts.cancelTypeDrv=cancelType.id)
	left outer join tblTripAlarmLogs on contId = tripCode and ([policy] = '1' or [policy] = '2')  and taxicode like sendTo
	left outer join tblPassengerTripCount on MoshTel = callerId
	left outer join StRegister on (Contacts.contid = StRegister.tripCode) 
	left outer join (select top 1 * from  tblTripPath order by id desc) tblTripPath on (tblTripPath.tripCode = contid )

    where ContId is not null
    and (status=0 or status=1 or status=3 or status=4 or status=6 or status=7 or status=8 or status=9 or status=10 or status=11 or status=12 or status=13)
    and((isnull(@custCode,0)=0)or(Contacts.EshCode=@custCode))
    and((isnull(@mobile,'')='')or(MoshTel=@mobile)or(MoshZone=@mobile))
    and(
		isnull(@custName,'')=''
		or(MoshName  like '%'+@custName+'%')
		or(MoshAddr  like '%'+@custName+'%')
		or(maghsad  like '%'+@custName+'%')
		or(maghsad2  like '%'+@custName+'%')
		or(Dest  like '%'+@custName+'%')
		or(SharhSabet  like '%'+@custName+'%')
		or(Contacts.sharh  like '%'+@custName+'%')
		or(cancelType.[type]  like '%'+@custName+'%')
		or(a.user04 like '%'+@custName+'%')
		or(accessibilityStr like '%'+@custName+'%')		
		or(encryptId like '%'+@custName+'%')		

	)
    and(@toDate is null or (concat(@toDateStr,' ',@toTimeStr) >= concat(contDate,' ',contTime)))
	and(@fromDate is null or (concat(@fromDateStr,' ',@fromTimeStr) <= concat(contDate,' ',contTime)))
    and((isnull(@oStCode,0)=0)or(Contacts.StCode=@oStCode))
    and((isnull(@driverCode,0)=0)or(Contacts.taxicode=@driverCode))
    and((isnull(@smartCode,0)=0)or(drivers.ParNo=@smartCode))

    and((isnull(@tripCode,0)=0)or( Contacts.contId=@tripCode))
	and (isnull(@p2,'')='' or Khodro.P2 = @p2)
	and (isnull(@p3,'')='' or Khodro.P3 = @p3)
	and (isnull(@ph,'')='' or Khodro.Ph = @ph)
	order by ContId desc 
	OFFSET @Offset*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY