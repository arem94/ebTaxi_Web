Create proc [dbo].[Node_Api_Driver_Trip_Manage]
 @driverCode int
,@carCode int
,@smartCode int
AS
BEGIN
    declare @reviewPriceLessAllow tinyint
    declare @supportNumber varchar(15)
    declare @showalarm int
	declare @chatEnable bit = 0
	declare @showPassengerCountForDriver INT =0
    select @showPassengerCountForDriver = ISNULL(ShowPassengerCountForDriver,0),@chatEnable=customerChatEnable,@reviewPriceLessAllow=isnull(reviewPriceLessAllow,0), @supportNumber=isnull(supportNumber,0),@showalarm=isnull(periodNewTripAlarm,0)
    from savabet;
	

	select
		CONCAT_WS(',',
		(case when isnull(accessibilityStr,'') <> '' then accessibilityStr else NULL end) ,
		(case when isnull(backToOrigin,0) <> 0 then 'سفر رفت و برگشت' else NULL end) ,
		(case when isnull(extraLoad,0) <> 0 then 'دارای بار اضافه' else NULL end) ,
		(case when isnull(SerType,0) = 1 then 'در اختیار' else NULL end),
		(case when ISNULL(Contacts.stopTime,0) > 0 then concat(ISNULL(Contacts.stopTime,0),'دقیقه توقف') else NULL end),
				(case when ISNULL(Contacts.totalDuration,0) > 0 then concat(ISNULL(Contacts.totalDuration,0)/60,'دقیقه') else NULL end),

		(Case when reserveId is not null then 'رزور' else NULL end),
		(case when calcDistance < 1000 then concat(calcDistance , ' متر') 
					when stCode2 = 100 then null 
					else  concat(cast(calcDistance/1000.00 as numeric(18,2)) , ' km') end),
		(Case when tblTripRequestTemp.escortCount > 0 then concat(tblTripRequestTemp.escortCount,'همراه')  else NULL end),
	--	case when calcPrice > 0 then concat('حدود کرایه ',cast(calcPrice*dbo.getCurrencyExchangeRate() as numeric(18,0)),' ',dbo.GetCurrencyUnit()) else null end,

		(case when isnull(extraPassenger,0) <> 0 then 'دارای مسافر اضافه' else NULL end)
		) as tags,




        isnull(contid,0) tripCode,
		Contacts.uuid,
		encryptId,

		dbo.Node_2DateTime(ContDate,callTime) as callTime,
		dbo.Node_2DateTime(ContDate,contTime) as saveTime,
		dbo.Node_2DateTime(sendDate,sendtime) as sendTime,
		dbo.Node_2DateTime(ContDate,seenTime) as seenTime,
		dbo.Node_2DateTime(PUGDate,PUGTime) as pugTime,
		arrivedTime as arrivedTime,


        case when isForAnotherPerson = 1 then isnull(otherPersonName,'') else isnull(moshname,'') end guestName,
        case when Presence=1 then 'CALL:0' 
			 when isForAnotherPerson = 1
			 then concat('CALL:',otherPersonPhoneNumber) 
			 else concat('CALL:',dbo.GetCustomerPhoneForDriver(moshtel)) end as guestTel,
        case when Presence=1 then 'CALL:0' 
			 when isForAnotherPerson = 1 
			 then concat('CALL:',dbo.GetCustomerPhoneForDriver(moshtel))
			 else concat('CALL:',dbo.GetCustomerPhoneForDriver(MoshZone)) end  as guestMobile,

	    case when FromLat is null then 0 else cast(isnull(FromLat,0) as numeric(18,5)) end  originLat,
        isnull(cast(FromLon as numeric(18,5)),0) originLng,
		isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),'') as originAddress,
      
		isnull(cast(Tolat as numeric(18,5)),0)destLat,
		isnull(cast(ToLon as numeric(18,5)),0)destLng,
		isnull(maghsad,'') as destAddress,

        case when (isnull(maghsad2,'')<>'' and isnull(cast(toLat2 as numeric(18,5)),0)=0) then -1 
			else isnull(cast(toLat2 as numeric(18,5)),0) end secondDestLat,
        isnull(cast(toLng2 as numeric(18,5)),0)secondDestLng,
		ISNULL(maghsad2,'') as secondDestAddress,
		'مبلغ سفر : ' as prePrice,
		 
		case when dbo.[Node_GetTripPrice](Contacts.ContId) =0 then 1 else dbo.[Node_GetTripPrice](Contacts.ContId) * dbo.getCurrencyExchangeRate() end as price,
		dbo.[Node_GetPriceStr](Contacts.ContId) as priceStr,
		
	 	concat('مسیر : ',tblTripPath.routeSummary ,
		dbo.Node_GetTripPriceDiscountDesc(contid))  as priceDesc,
   
		
        (case when isnull(Contacts.UserId,0)=0 and isnull(Presence,0)=0 then 'از مسيريابي استفاده شود' else '' end) + ' '+
	    (case when isnull(CancellVoipStatus,100)=0 then 'قبل از اعزام تماس گرفته شود' else '' end) +' '+
		concat([dbo].[Node_TripDuplicateDescription](contid),' - ',	isnull(contacts.sharh,'')) as [description],
	
        CASE WHEN @showPassengerCountForDriver = 1 THEN dbo.GetCustomerServiceCount(moshtel) ELSE 0 END as tripCount, 

		(case when isnull(Presence,0)=1 then 2 when isnull(Contacts.FromLat,0)=0 then 1  else 0 end) communication,
		isnull(voipId,'') as voipId,
		[dbo].[Node_GetVoiceUrl](isnull(voipId,''),0) as voipUrl,
		0 as enableChangePrice,

		isnull(backToOrigin,0) as backToOrigin,
		isnull(extraLoad,0) as extraLoad,
		ISNULL(contacts.stopTime,0) as stopTime,
		isnull(extraPassenger,0) as extraPassenger,
		extraKm,
		'' as endTripMsg,
		15 as maxExtraDistance,
		tblTripPath.routePath as path,
		--'' as path,
		tblTripPath.routeSummary as routeSummary,

		concat(cast(tblTripPath.distance /1000.00 as numeric(18,2)) , ' km') as computedDistanceStr,
		tblTripPath.distance as computedDistance,

		tblTripPath.duration as computedDuration,
		concat(ISNULL(tblTripPath.duration ,0)/60,'دقیقه') as computedDurationStr,

		tblTripPath.traffic as computedTraffic,
		concat(ISNULL(tblTripPath.traffic,0)/60,'دقیقه') as computedTrafficStr,
		 
		 9 as autoTmStartAfter,

		dbo.GetReviewPriceEnableStatus(contid) as reviewPriceEnable,
		@reviewPriceLessAllow as reviewPriceLessAllow,
		(case when (@showalarm=1 and isnull(offAlarm,0)=0) then 0 else 1 end ) as isSeen ,
		isnull(payType,0)isOnlinePayment,
		(case when isnull(Presence,0)=1 or isnull(Contacts.FromLat,0)=0 then cast(0 as bit) else @chatEnable end) as chatEnable,
		isnull(Contacts.extraFare,0) as extraFare,
		isnull(extraDistance,0) as extraDistance ,	
	--	case when isnull(Mabdef,0) > 0 then 0 else 1 end as softTMEnable   
		--dbo.GetTaximeterStatus(Contacts.ContId) as softTMEnable   
		0  as softTMEnable   
		from Contacts
	left outer join tblReserve on contId = tblReserve.tripCode
	left outer join tblTripRequestTemp on tblReserve.reqId = tblTripRequestTemp.id
    left outer join CarKhat on(Khat2=Contacts.taxicode)
    left outer join Khodro on(Khodro.Id=CarId)
    left outer join Moshtarek on (moshid=MoshCode)
	left outer join CarClass on (SerType = classId)
	left outer join tblTripPath on (tblTripPath.tripCode = contid  and isnull(isArchive,0) = 0)
    where 
	(
		taxicode=@driverCode 
		and isnull(Finished,0)=0 
		and KhodroCode=@carCode 
		and contdate>'1395/08/25'
        and ((carkhat.ToDate is null)or(len(rtrim(carkhat.ToDate))<10))
        and status=1
	)


    order by  ContId
end