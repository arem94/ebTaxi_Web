Create proc [dbo].[Node_Api_Driver_Trip_History]
 @driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
,@natCode char(10)
AS
BEGIN

  select top 40  
   isnull(contid,0) tripCode,
		contacts.uuid as uuid,
		isnull(encryptId,'') as encryptId,
		dbo.Node_2DateTime(ContDate,contTime) as callTime,
		dbo.Node_2DateTime(sendDate,sendtime) as sendTime,
		dbo.Node_2DateTime(PUGDate,PUGTime) as pugTime,
        isnull(moshname,'') guestName,
		cast(case when Contacts.[status]=6 then 1 else 0 end as bit) as isCanceled,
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
        MabSer* dbo.getCurrencyExchangeRate() as price,
		concat(dbo.AddSeperator(MabSer* dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())	as priceStr,
	
		dbo.Node_GetTripPriceDiscountDesc(contid) as priceDesc,
 
        (case when isnull(Contacts.UserId,0)=0 then 'از مسيريابي استفاده شود' else '' end) + ' '+
	    (case when isnull(CancellVoipStatus,100)=0 then 'قبل از اعزام تماس گرفته شود' else '' end) +' '+
		Contacts.sharh as [description],
		CONCAT_WS(',',(case when isnull(backToOrigin,0) <> 0 then 'سفر رفت و برگشت' else NULL end) ,
		(case when isnull(extraLoad,0) <> 0 then 'دارای بار اضافه' else NULL end) ,
		(case when isnull(SerType,0) = 1 then 'در اختیار' else NULL end),
		(case when ISNULL(contacts.stopTime,0) > 0 then concat(ISNULL(contacts.stopTime,0),'دقیقه توقف') else NULL end),
		(case when isnull(Presence,0)=1 then 'حضوری' when agentType=3 then 'تلفنی'  
					 when agentType=1 then 'اینترنتی'
					 when agentType=0 then 'اینترنتی'else '' end),

		(case when isnull(extraPassenger,0) <> 0 then 'دارای مسافر اضافه' else NULL end)) as tags, 
		(case when isnull(Presence,0)=1 then 2 when isnull(Contacts.FromLat,0)=0 then 1  else 0 end) communication,
 		arrivedTime ,
		isnull(payType,0)isOnlinePayment,
		isnull(contacts.extraFare,0) as extraFare,
		isnull(extraKm,'') as extraKm, 
		isnull(extraDistance,'') as extraDistance  ,
		ISNULL(travelRoute.[path],'') as [path]
  from contacts 
  left outer join CarKhat on(Khat2=contacts.taxicode)
  left outer join Khodro on(Id=CarId)
  left outer join Moshtarek on (moshid=MoshCode) 
  left outer join travelRoute on (contacts.contId = travelRoute.serviceId )
  where contacts.taxicode=@driverCode
  and KhodroCode=@carCode 
  and HoshCode=@smartCode
  and contdate>'1395/08/01' and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))
  and Finished=1 and (Contacts.[status]=1 or Contacts.[status]=6 or Contacts.[status]=16 or Contacts.[status]=17)
  order by  ContId desc 
end