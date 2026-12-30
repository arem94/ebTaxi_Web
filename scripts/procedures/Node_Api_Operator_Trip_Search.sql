Create proc [dbo].[Node_Api_Operator_Trip_Search]
  @mobile varchar(10)='',
  @custName varchar(50)='',
  @custAddr varchar(100)='',
  @taxiCode int=0,
  @stCode int=0,
  @custCode int=0,
  @callDate varchar(10)='',
  @fromTime varchar(10)='',
  @toTime varchar(10)='',
  @onlyMyForm int = 0 ,
  @notFinished int = 0,
  @tripCode int = 0,
  @opCode int=0
As
Begin
  declare @before3Day varchar(10) = dbo.DateBeforeNext(-3,dbo.GetServerDate())

	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0
	declare @canCopyForm tinyint = 0
	select @enableListenCall = enableListenCall from ManageTaxi.dbo.Users where user01 = @opCode

	if @enableListenCall= 1
	begin
		select @opVoiceUrl= opVoiceUrl
		from Savabet
	end

		select @canCopyForm = canCopyForm
		from Savabet

	select top 50
    case 
	  when [status]=0 then 'اعزام نشده'  
	  when [status]=1 then 'اعزام شده' 
	  when [status]=6 then 'كنسل شده'
      when [status]=2 then 'رزرو'
    else 'نا مشخص'  end as statusStr,

	 -- else dbo.getStrStatus([status])  end as statusStr,
    [status],
	ISNULL(ContactsTemp.voipId,0) as voipId,
	ISNULL(ContactsTemp.MoshCode,0) as MoshCode,
	ISNULL(callDate,0) as callDate,
    ISNULL(callTime,0)  as callTime,
    ISNULL(ContDate,0) as saveDate,
    ISNULL(ContTime,0)  as saveTime,
    ISNULL(SendDate,0)  as sendDate,
    ISNULL(SendTime,0)  as sendTime,
    ISNULL(finishDate,0)  as endDate,
    ISNULL(finishTime,0)  as endTime,
    ISNULL(CarType.Tname,'') as carType,
    ISNULL(Khodro.Color,'') as carColor,
    ISNULL(taxicode,0) as drvCode,
    tariffName as tariffName,
   dbo.Node_NormalizePhone(drivers.mobile)  as drvMobile,
    isnull(MoshCode,0) as custCode,
    isnull(MoshName,0) as custName,
    dbo.Node_NormalizePhone(isnull(MoshZone,0)) custMobile,
    dbo.Node_NormalizePhone(Moshtel) custTel,
    isnull(ContactsTemp.sharh,'') as tripDesc,
	concat(isnull(sharhSabet,''),cast(calcDistance/1000.00 as numeric(18,2)),'km') as defDesc,
    concat((case when  isnull(gender,-1) =0 then 'خانم'
							  when isnull(gender,-1) =1  then 'آقا'
							  else null end),isnull(dest,0)) sysDesc,
    isnull(SerType,0) tripType,
    ContId as tripCode,
    (select top 1 fullAddress from tblTripAddresses left outer join tblCustAddresses t2 on custAddressCode = caId and isnull(t2.isArchive,0) = 0 where tripCode = contid  and isnull(tblTripAddresses.isArchive,0) = 0 order by orderRow) as oAddress,
 --   '' as oAddress,
    isnull(stcode,0) as oStCode,
    --isnull(maghsad,0) d1Address,
 
    (select String_Agg(fullAddress ,' - ')
    from tblTripAddresses left outer join tblCustAddresses t2 on custAddressCode = caId and isnull(t2.isArchive,0) = 0 
    where tripCode = contid and isnull(tblTripAddresses.isArchive,0) = 0 
    and orderRow > 1) as d1Address,

    ContactsTemp.stcode2 as d1StCode,
   '' d2Address,
	CancellVoipStatus,

    isnull(st3,0) d2StCode,
	concat(isnull(cancelType.Type,''),' در حال بررسی توسط : ',tblSupportRequest.opCode) as cancelType,
    isnull(Mabdef,0) tripPrice,
    isnull(MabSer,0) finalPrice,
    isnull(Ph,0) ph,
    isnull(P2,0) p2,
    isnull(P3,0) p3,
    isnull(Piran, 0) pIran,
    isnull(Drivers.Name, '') drvName,
    isnull(Drivers.Family, '') drvFamily,
    isnull(ContactsTemp.stopTime,0) stopTime,
    --(case when (dbo.GetEnableChangePriceOpr()=1 and isnull(Finished,0)=0) then 1 else 0   end) as priceChangeEnable,
    0 as priceChangeEnable,
	isnull(@canCopyForm,0) as canCopyForm,
	case when isnull(ContactsTemp.voipId,'') ='' then '' else concat( @opVoiceUrl,ContactsTemp.voipId) end as voipUrl,
    isnull(extraKm,0) as extraKm,
    isnull(extraFare,0) as extraFare,
    isnull(minFare,0) as minFare,
    isnull(backToOrigin,0) as backToOrigin,
    isnull(extraLoad,0) as extraLoad,
    isnull(extraPassenger,0) as extraPassenger,
    isnull(PayType,0) as payType,
    isnull(a.user04,0) as opTel,
    isnull(b.user04,0) as opBisim,
    isnull(finished,0) as finished,
    isnull(EshCode,0) as eshCode,
		case when status = 0 then ''
			 when isnull(userChId,-1) = 0 then 'ارسال مستقیم توسط سیستم '
			 when isnull(userChId,-1) > 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
			 when Presence = 1 then 'سفر حضوری'
			 when FreeService = 1 then 'دریافت آزاد'
			 else 'دریافت توسط راننده' end as acceptTypeStr,
	agentType,
	dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,
	dbo.GetTripStatusStr(ContactsTemp.ContId) as tripStatusStr,
	case  when status = 0 then '' 
		  when isnull(driverPolicyAccept,0) = 0 then 'آزاد' 
		  else   concat('نوبت ',driverPolicyAccept,' ایستگاه ',driverStationAccept) end as driverTurnOver,
    concat( ' تغییر از ' ,Moshtarek.LastSt,' به ',stCode,' توسط ', isnull(c.user04,0)) as opChangeSt,
    concat(
	
        case when isnull(mabser,mabdef) > 0 then concat(cast(isnull(mabser,mabdef)*dbo.getCurrencyExchangeRate() as numeric(18,0)),' ',dbo.GetCurrencyUnit()) 
        else null end
        ,',',
		isnull(ContactsTemp.accessibilityStr,'')
	) as tags,
	a.userSip as opSipCode,
	calcDistance as tripDistance

  from ContactsTemp
    left outer join Moshtarek on(MoshID=MoshCode)
    left outer join manageTaxi.dbo.Users a on(a.User01=ContactsTemp.UserId)
    left outer join manageTaxi.dbo.Users b on(b.User01=ContactsTemp.UserchId)
	left outer join manageTaxi.dbo.Users c on(c.User01=ContactsTemp.changeStOp)
    left outer join khodro on(id=KhodroCode)
    left outer join Drivers on(ParNo=hoshcode)
    left outer join CarType on (CarType.TCode=Khodro.CType)
    left outer join CancelType on (ContactsTemp.cancelTypeDrv=cancelType.id)
	left outer join tblSupportRequest on tblSupportRequest.tripCode = contid  
	OUTER APPLY (
		SELECT TOP 1 *
		FROM tblTripPrice ttp 
		where  ttp.tripCode = ContactsTemp.contId
		order by id desc
	) ttp
	left outer join tblTariff on ttp.tariffCode = tblTariff.tid
	

  where ContId is not null
   
--    and((CarKhat.todate is null) or(len(rtrim(ltrim(CarKhat.todate)))<>10))
--    and((DrvCar.IsActive is null) or (DrvCar.IsActive=1))

    and((@custCode=0)or(ContactsTemp.EshCode=@custCode))
    and((@custAddr='')or(MoshAddr like '%'+@custAddr+'%'))
    and((@mobile='')or(MoshTel=@mobile)or(MoshZone=@mobile))
    and((@custName='')or(MoshName  like '%'+@custName+'%'))
    and((@callDate='')or(ContDate=@callDate))
    and((@fromTime='')or(ContTime>=@fromTime and ContTime<=@toTime))
    and((@stCode=0)or(ContactsTemp.StCode=@stCode))
    and((@taxiCode=0)or(ContactsTemp.taxicode=@taxiCode))
    and((@onlyMyForm=0)or( ContactsTemp.UserId=@opCode))
    and((@notFinished=0)or( isnull(finished,0)=0))
    and((@tripCode=0)or( ContactsTemp.contId=@tripCode))
  --  and(ContDate>@before3Day)
  ORDER BY ContId desc

end