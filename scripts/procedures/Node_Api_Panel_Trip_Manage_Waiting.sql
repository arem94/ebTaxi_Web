Create proc [dbo].[Node_Api_Panel_Trip_Manage_Waiting]
@chanel int =0
as
begin



    declare @startSt1 int
    declare @startSt2 int
    declare @endSt1 int
    declare @endSt2 int

   	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0
	select @opVoiceUrl= opVoiceUrl from Savabet
	
   SELECT @startSt1=isnull(FromSt,0), @endSt1=isnull(ToSt,0),@startSt2=isnull(FromSt2,0),@endSt2=isnull(ToSt2,0)
   FROM [EbTaxi].[dbo].[Chanels] where ChId=@chanel
   begin try
	select  
	contId as tripCode,
	 ContactsTemp.stCode as originSt,
	FreeService as isFree,
	tripCount,
	[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
	moshName custName,
	MoshTel as custTel,
	MoshZone as custMobile,
	ac1.fullAddress as originAddr,
	concat(ac2.fullAddress,' [',ac2.stCode,']') dist1Addr,
	ac1.fullAddress d1Address,
	stcode2 dist2St,
	St3 dist1St,
	stcode2 d1StCode,
	dbo.Node_2Datetime(ContDate,ContTime) as callDate,
	ContTime as callTime,
	sendTime as sendTime,
	arrivedTime,
	pugTime,
	finishTime as endTime,
	maghsad2 as dist2Addr,
	sharh as dynamicDesc,
	concat(sharh,dest,' ',case when changeStOp is null then '' else concat('[ تغییر به ', ContactsTemp.StCode,' توسط ',changeStOp,' ]') end)  as [desc],
	SharhSabet as staticDesc,
	ContactsTemp.userId as opAnswerCode,
	tariffName,
	case when gender = 1 then 3 
		 when gender = 0 then 2
		 else 0 end tripType,
		agentType,
		dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,
	CONCAT_WS(',',	(case when calcDistance < 1000 then concat(calcDistance , ' متر')  else  concat(cast(calcDistance/1000.0 as numeric(18,1)) , ' km') end),
	case when gender = 0 then 'سرویس بانوان' when gender = 1 then 'سرویس آقایان' else null end,
	case when accessibilityStr = '' then NULL else accessibilityStr end,
	concat(totalDuration/60,' دقیقه'),
	(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) 
	)as  tags,
	[status],
	case when isnull(voipId,'') ='' then '' else concat( @opVoiceUrl,voipId) end as opVoiceUrl,
	'' as [queue],
	isnull(cancelType,0) as cancelType,
	case when (select count(*) from tblTripAlarm where tripCode = contId) > 0 then 0 else 1 end as rowType,
	case when (select count(*) from tblTripAlarm where tripCode = contId) > 0 then '#A5D6A7' 
			when status = 2 then '#0400ff56'

	else '#ECEFF1' end  as rowHoverColor,
	case when (select count(*) from tblTripAlarm where tripCode = contId) > 0 then '#81C784'
		when status = 2 then '#0400ff56'
	else '#CFD8DC' end  as rowColor,
	case when (select count(*) from tblTripAlarm where tripCode = contId) > 0 then 1 else 0 end as waitingAccept,
	isnull(mabDef,0) as tripPrice,
	concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,


	User04 as opAnswerName
	from  ContactsTemp 
	left outer join Moshtarek on MoshId = MoshCode
	left outer join ManageTaxi.dbo.users on User01 = ContactsTemp.UserId
	left outer join tblPassengerTripCount on MoshTel = callerId
	left outer join tblTripAddresses as a1 on a1.tripCode = contId and a1.orderRow = 1 and isnull(a1.isArchive,0)=0
	left outer join tblCustAddresses ac1 on a1.custAddressCode = ac1.caId and isnull(ac1.isArchive,0)=0
	left outer join tblTripAddresses as a2 on a2.tripCode = contId and a2.orderRow = 2 and isnull(a2.isArchive,0)=0
	left outer join tblCustAddresses ac2 on a2.custAddressCode = ac2.caId and isnull(ac2.isArchive,0)=0
	OUTER APPLY (
		SELECT TOP 1 *
		FROM tblTripPrice ttp 
		where  ttp.tripCode = contId
		order by id desc
	) ttp
	left outer join tblTariff on tid = tariffCode

	where 	(Status=0 or Status=2 or Status=10 or Status=13) 
	and( isnull(@chanel,0) = 0 or( ContactsTemp.StCode>=@startSt1  and  ContactsTemp.StCode<=@endSt1)
    or(  ContactsTemp.StCode>=@startSt2 and  ContactsTemp.StCode<=@endSt2))
	and moshCode is not null
	and isnull( ContactsTemp.stCode,100) <> 100
	order by ContId asc
		return 1
	end try
	begin catch
		SELECT ERROR_MESSAGE() AS ErrorMessage;  
		return 0
	end catch
end

