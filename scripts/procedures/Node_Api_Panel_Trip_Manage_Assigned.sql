Create proc [dbo].[Node_Api_Panel_Trip_Manage_Assigned]
@chanel int = 0
as
begin
	begin try
		declare @opVoiceUrl varchar(500) =null
		declare @enableListenCall tinyint = 0
		select @opVoiceUrl= opVoiceUrl from Savabet
	

		declare @startSt1 int
		declare @startSt2 int
		declare @endSt1 int
		declare @endSt2 int
		
		SELECT @startSt1=isnull(FromSt,0), @endSt1=isnull(ToSt,0),@startSt2=isnull(FromSt2,0),@endSt2=isnull(ToSt2,0)
		FROM [EbTaxi].[dbo].[Chanels] where ChId=@chanel
		
		select top 20
		contId as  tripCode,
		 moshName  as custName,
		MoshTel as custTel,
		contTime as callTime,
		sendTime as sendTime,
		arrivedTime,
		pugTime,
		finishTime as endTime,
		MoshZone as custMobile,
		dbo.Node_2Datetime(ContDate,ContTime) as callDate,
		isnull(cancelType,0) as cancelType,
		
		isnull(mabDef,0) as tripPrice,
		concat(dbo.AddSeperator(cast(isnull(MabDef,0) * dbo.getCurrencyExchangeRate() as numeric(18,0))),' ',dbo.GetCurrencyUnit())	as tripPriceStr,


		sharh as dynamicDesc,
		concat(sharh,dest,' ',case when changeStOp is null then '' else concat('[ تغییر به ',ContactsTemp.stCode,' توسط ',changeStOp,' ]') end)  as [desc],
		SharhSabet as staticDesc,
		taxicode as driverCode,
		ContactsTemp.stCode as originSt,
		Moshtarek.MoshAddr as originAddr,
		maghsad dist1Addr,
		maghsad d1Address,
		stcode2 dist2St,
		St3 dist1St,
		stCode2 d1StCode,
		CONCAT_WS(',',case when accessibilityStr = '' then NULL else accessibilityStr end,(case when ISNULL(ContactsTemp.stopTime,0) > 0 then concat(ISNULL(ContactsTemp.stopTime,0),'دقیقه توقف') else NULL end) )as  tags,

		case when isnull(userChId,0) > 0 then 1 else 0 end as isHand,
		case when sendTo is null then 1 else 0 end as isFree,
		isnull(Presence,0) as isPresence,

		dbo.Node_GetPassengerStar(tripCount) as passengerStar,
		case when isnull(voipId,'') ='' then '' else concat( @opVoiceUrl,voipId) end as opVoiceUrl,
		tariffName,
		status
		from  ContactsTemp
		left outer join Moshtarek on MoshId = MoshCode
		left outer join tblTripAlarmLogs on contId = tripCode and ([policy] = '1' or [policy] = '2')  and taxicode like sendTo
		left outer join tblPassengerTripCount on MoshTel = callerId
		OUTER APPLY (
			SELECT TOP 1 *
			FROM tblTripPrice ttp 
			where  ttp.tripCode = contId
			order by id desc
		) ttp
		left outer join tblTariff on tid = tariffCode

		where (status = 1 or status = 6 )
		and( isnull(@chanel,0) = 0 or( ContactsTemp.stCode >=@startSt1  and ContactsTemp.stCode <=@endSt1)
				or( ContactsTemp.stCode >=@startSt2 and ContactsTemp.stCode <=@endSt2))
 
		order by contid desc
	end try
	begin catch	
	end catch
end