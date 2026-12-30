Create proc [dbo].[Node_Api_Panel_Trip_Manage_FixiedBottom]
@chanel int = 0
as
begin
    declare @startSt1 int
    declare @startSt2 int
    declare @endSt1 int
    declare @endSt2 int
	declare @10minago datetime2(7) = dateadd(MINUTE,-4,getDate())
   	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0
	select @opVoiceUrl= opVoiceUrl from Savabet
	
   SELECT @startSt1=isnull(FromSt,0), @endSt1=isnull(ToSt,0),@startSt2=isnull(FromSt2,0),@endSt2=isnull(ToSt2,0)
   FROM [EbTaxi].[dbo].[Chanels] where ChId=@chanel
   begin try
		--درخواست های لفو 
		select  
		contId as tripCode,
		stCode as originSt,
		FreeService as isFree,
		[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
		moshName custName,
		MoshTel as custTel,
		MoshZone as custMobile,
		Moshtarek.MoshAddr as originAddr,
		maghsad dist1Addr,
		maghsad d1Address,
		stcode2 dist2St,
		St3 dist1St,
		St3 d1StCode,
		dbo.Node_2Datetime(ContDate,ContTime) as callDate,
		ContTime as callTime,
		sendTime as sendTime,
		arrivedTime,
		pugTime,
		finishTime as endTime,
		maghsad2 as dist2Addr,
		sharh as dynamicDesc,
		tariffName,
		concat('درخواست لغو سفر توسط راننده',' ',taxiCode,' ',CancelType.Type,' [در حال بررسی توسط اپراتور ',tblSupportRequest.opCode,' قبول شده در : ',dbo.Node_2Time(tblSupportRequest.acceptTime) ,']',sharh) as [desc],
		SharhSabet as staticDesc,
		ContactsTemp.userId as opAnswerCode,
		    isnull(SerType,0) tripType,
			agentType,
			dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,

		[status],
		case when isnull(ContactsTemp.voipId,'') ='' then '' else concat( @opVoiceUrl,ContactsTemp.voipId) end as opVoiceUrl,
		'' as [queue],
		1 as cancelType,
		2 as rowType,
		'#F06292' as rowColor,
		'#EC407A' as rowHoverColor,
		CONCAT_WS(',',case when accessibilityStr = '' then NULL else accessibilityStr end,(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) )as  tags,
		case when (select count(*) from tblTripAlarm where tripCode = ContactsTemp.contId) > 0 then 1 else 0 end as waitingAccept,
		isnull(mabDef,0) as tripPrice,
		concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,

		User04 as opAnswerName
		from  tblSupportRequest 
		left outer join ContactsTemp on tripCode = contId 
		left outer join Moshtarek on MoshId = MoshCode
		left outer join ManageTaxi.dbo.users on User01 = ContactsTemp.UserId
		left outer join tblPassengerTripCount on MoshTel = callerId
		left outer join CancelType on cancelTypeDrv = CancelType.id
		OUTER APPLY (
			SELECT TOP 1 *
			FROM tblTripPrice ttp 
			where  ttp.tripCode = contId
			order by id desc
		) ttp
		left outer join tblTariff on tid = tariffCode

		where 	
		(isnull(@chanel,0) = 0 or( StCode>=@startSt1  and StCode<=@endSt1)
		or( StCode>=@startSt2 and StCode<=@endSt2))
		and tblSupportRequest.finishedTime is null 
		and tblSupportRequest.tripCode is not null
		and moshCode is not null
		and isnull(tblSupportRequest.opCode,0)<>1
		and status <> 6

		union all 

		--GPS مشکوک 
		select top 3
		contId as tripCode,
		stCode as originSt,
		FreeService as isFree,
		[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
		moshName custName,
		MoshTel as custTel,
		MoshZone as custMobile,
		Moshtarek.MoshAddr as originAddr,
		maghsad dist1Addr,
		maghsad d1Address,
		stcode2 dist2St,
		St3 dist1St,
		St3 d1StCode,
		dbo.Node_2Datetime(ContDate,ContTime) as callDate,
		ContTime as callTime,
		sendTime as sendTime,
		arrivedTime,
		pugTime,
		finishTime as endTime,
		maghsad2 as dist2Addr,
		tariffName,

		sharh as dynamicDesc,
		'نیاز به بررسی سفر مشکوک به اشتباه ثبت GPS مبدا / مقصد ' as [desc],
		SharhSabet as staticDesc,
		ContactsTemp.userId as opAnswerCode,
		    isnull(SerType,0) tripType,
			agentType,
			dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,

		[status],
		case when isnull(ContactsTemp.voipId,'') ='' then '' else concat( @opVoiceUrl,ContactsTemp.voipId) end as opVoiceUrl,
		'' as [queue],
		1 as cancelType,
		3 as rowType,
		'#FFD600' as rowColor,
		'#FFF0A1' as rowHoverColor,
		CONCAT_WS(',',case when accessibilityStr = '' then NULL else accessibilityStr end,(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) )as  tags,
		case when (select count(*) from tblTripAlarm where tripCode = ContactsTemp.contId) > 0 then 1 else 0 end as waitingAccept,
		isnull(mabDef,0) as tripPrice,
		concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,

		User04 as opAnswerName
		from  tblSupportRequest 
		left outer join ContactsTemp on tripCode = contId 
		left outer join Moshtarek on MoshId = MoshCode
		left outer join ManageTaxi.dbo.users on User01 = ContactsTemp.UserId
		left outer join tblPassengerTripCount on MoshTel = callerId
		left outer join CancelType on cancelTypeDrv = CancelType.id
		OUTER APPLY (
			SELECT TOP 1 *
			FROM tblTripPrice ttp 
			where  ttp.tripCode = contId
			order by id desc
		) ttp
		left outer join tblTariff on tid = tariffCode

		where 	
		(isnull(@chanel,0) = 0 or( StCode>=@startSt1  and StCode<=@endSt1)
		or( StCode>=@startSt2 and StCode<=@endSt2))
		and finishedTime is null 
		and driverCode is null
		and (Status = 0 or status = 1 or status = 2)


		union all 

		--سفر بدون ایستگاه
		select  top 1
		contId as tripCode,
		stCode as originSt,
		FreeService as isFree,
		[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
		moshName custName,
		MoshTel as custTel,
		MoshZone as custMobile,
		Moshtarek.MoshAddr as originAddr,
		maghsad dist1Addr,
		maghsad d1Address,
		stcode2 dist2St,
		St3 dist1St,
		St3 d1StCode,
		dbo.Node_2Datetime(ContDate,ContTime) as callDate,
		ContTime as callTime,
		sendTime as sendTime,
		arrivedTime,
		pugTime,
		finishTime as endTime,
		maghsad2 as dist2Addr,
		tariffName,
		sharh as dynamicDesc,
		concat('سفر بدون ایستگاه ',sharh) as [desc],
		SharhSabet as staticDesc,
		ContactsTemp.userId as opAnswerCode,
		    isnull(SerType,0) tripType,
			agentType,
			dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,

		[status],
		case when isnull(ContactsTemp.voipId,'') ='' then '' else concat( @opVoiceUrl,ContactsTemp.voipId) end as opVoiceUrl,
		'' as [queue],
		1 as cancelType,
		3 as rowType,
		'#64B5F6' as rowColor,
		'#90CAF9' as rowHoverColor,
		CONCAT_WS(',',case when accessibilityStr = '' then NULL else accessibilityStr end,(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) )as  tags,
		case when (select count(*) from tblTripAlarm where tripCode = ContactsTemp.contId) > 0 then 1 else 0 end as waitingAccept,
		isnull(mabDef,0) as tripPrice,
		concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,

		User04 as opAnswerName
		from  ContactsTemp 
		left outer join Moshtarek on MoshId = MoshCode
		left outer join ManageTaxi.dbo.users on User01 = ContactsTemp.UserId
		left outer join tblPassengerTripCount on MoshTel = callerId
		OUTER APPLY (
			SELECT TOP 1 *
			FROM tblTripPrice ttp 
			where  ttp.tripCode = contId
			order by id desc
		) ttp
		left outer join tblTariff on tid = tariffCode

		where 	
		(isnull(@chanel,0) = 0 or( StCode>=@startSt1  and StCode<=@endSt1)
		or( StCode>=@startSt2 and StCode<=@endSt2))
		and moshCode is not null
		and stCode = 100
		and [status] = 0


		union all 

		--درخواست تغییر ایتسگاه
		select  
		top 5
		contId as tripCode,
		stCode as originSt,
		FreeService as isFree,
		[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
		moshName custName,
		MoshTel as custTel,
		MoshZone as custMobile,
		Moshtarek.MoshAddr as originAddr,
		maghsad dist1Addr,
		maghsad d1Address,
		stcode2 dist2St,
		St3 dist1St,
		St3 d1StCode,
		dbo.Node_2Datetime(ContDate,ContTime) as callDate,
		ContTime as callTime,
		sendTime as sendTime,
		arrivedTime,
		pugTime,
		finishTime as endTime,
		maghsad2 as dist2Addr,
		tariffName,
		sharh as dynamicDesc,
		concat('درخواست تغییر ایستگاه به ',tblWrongStReport.suggestStCode,' توسط راننده',tblWrongStReport.driverCode,sharh) as [desc],
		SharhSabet as staticDesc,
		ContactsTemp.userId as opAnswerCode,
		    isnull(SerType,0) tripType,
			agentType,
			dbo.Node_GetAgentTypeStr(agentType) as agentTypeStr,

		[status],
		case when isnull(ContactsTemp.voipId,'') ='' then '' else concat( @opVoiceUrl,ContactsTemp.voipId) end as opVoiceUrl,
		'' as [queue],
		0 as cancelType,
		3 as rowType,
		'#64B5F6' as rowColor,
		'#90CAF9' as rowHoverColor,
		CONCAT_WS(',',case when accessibilityStr = '' then NULL else accessibilityStr end,(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) )as  tags,
		case when (select count(*) from tblTripAlarm where tripCode = ContactsTemp.contId) > 0 then 1 else 0 end as waitingAccept,
		isnull(mabDef,0) as tripPrice,
		concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,

		User04 as opAnswerName
		from tblWrongStReport
		left outer join ContactsTemp on tripCode = contId 
		left outer join Moshtarek on MoshId = MoshCode
		left outer join ManageTaxi.dbo.users on User01 = ContactsTemp.UserId
		left outer join tblPassengerTripCount on MoshTel = callerId
		OUTER APPLY (
			SELECT TOP 1 *
			FROM tblTripPrice ttp 
			where  ttp.tripCode = contId
			order by id desc
		) ttp
		left outer join tblTariff on tid = tariffCode

		where 	
		(isnull(@chanel,0) = 0 or( StCode>=@startSt1  and StCode<=@endSt1)
		or( StCode>=@startSt2 and StCode<=@endSt2))
		and checked  is null 
		and moshCode is not null
		and saveDate > @10minago
		order by ContId asc


		return 1
	end try
	begin catch
		SELECT ERROR_MESSAGE() AS ErrorMessage;  
		return 0
	end catch
end