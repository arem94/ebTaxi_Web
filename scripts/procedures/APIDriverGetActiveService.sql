Create  proc [dbo].[APIDriverGetActiveService]
    @userCode int
,
    @carCode int
,
    @smartCode int
AS
BEGIN
    declare @strjson varchar(max)
    declare @reviewPriceLessAllow tinyint
    declare @supportNumber varchar(15)
    declare @showalarm int
    select @reviewPriceLessAllow=isnull(reviewPriceLessAllow,0), @supportNumber=isnull(supportNumber,0),@showalarm=isnull(periodNewTripAlarm,0)
    from savabet
    set @strjson=(
  select
        isnull(contid,0) serviceId,
        isnull(conttime,'') saveTime,
        isnull(contDate,'') saveDate,
        isnull(moshname,'') guestName,
        dbo.GetCustomerPhoneForDriver(moshtel) as guestTel,
        dbo.GetCustomerPhoneForDriver(MoshZone) as guestMobile,
        -- '04491011850' as guestTel,
        -- '04491011850' as guestMobile,
        dbo.RebuildingNumberSip(moshtel) as guestSipTel,
        dbo.RebuildingNumberSip(MoshZone) as guestSipMobile,
        case when FromLat is null then 0 else cast(isnull(FromLat,0) as numeric(18,5)) end  originLat,
        isnull(cast(FromLon as numeric(18,5)),0) originLng,
        isnull(cast(Tolat as numeric(18,5)),0)destLat,
        isnull(cast(ToLon as numeric(18,5)),0)destLng,
        case when (isnull(maghsad2,'')<>'' and isnull(cast(toLat2 as numeric(18,5)),0)=0) then -1 
  else isnull(cast(toLat2 as numeric(18,5)),0) end secondDestLat,
        isnull(cast(toLng2 as numeric(18,5)),0)secondDestLng,
        isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),'')
  +(case when isnull(Contacts.UserId,0)=0 then ' (از مسيريابي استفاده شود)' else '' end) as originAddress,
        isnull(maghsad,'') as destAddress,
        (isnull(case  when sertype<>1 then  (case when isnull(PerDiscount,0)<>0 then floor(MabDef-(MabDef*PerDiscount / 100)) else MabDef end ) else 0 end ,0)*dbo.getCurrencyExchangeRate()) as price,
        (case when isnull(CancellVoipStatus,100)=0 then '[قبل از اعزام تماس گرفته شود]' else '' end)+Contacts.sharh+' '+(case when PerDiscount<>0 then ' هزينه سرويس با احتساب  '+cast(PerDiscount as varchar(5))+' درصد تخفيف محاسبه شده است ' else '' end + (case when isnull(backToOrigin,0) <> 0 then ' (سفر رفت و برگشت)' else '' end) + (case when isnull(extraLoad,0) <> 0 then ' (دارای بار اضافه)' else '' end) + (case when isnull(extraPassenger,0) <> 0 then ' (دارای مسافر اضافه)' else '' end) )as msg,
        (case when PUGDate is null then 0 else 1 end) as [status] ,
        isnull(sendtime,'')sendTime,
        isnull(sendDate,'')sendDate,
        ISNULL(SerType,0) serviceType,
        ISNULL(stopTime,0) stopTime,
        ISNULL(maghsad2,'') as secondDestAddress,
        (case when isnull(Presence,0)=1 then 2 when isnull(Contacts.FromLat,0)=0 then 1  else 0 end) isCall,
        isnull(MabCredit,0)onlinePay
  , dbo.GetCustomerServiceCount(moshtel) as ServiceCount
  , isnull(Presence,0) as Presence
  , dbo.GetTaximeterStatus(contid) as taxiMeterShowing
  , isnull(minFare,0) as minFare
  , isnull(extraFare,0) as extraFare
  , isnull(voipId,'') as voipId
  , dbo.GetOpVoiceUrl(@userCode)+isnull(voipId,'') as voipUrl
  , (case when (Contacts.UserId=0 and ISNULL(mabdef,0)<>0) then cast(floor(mabdef/10) as varchar(20)) +' '+'تومان'  else dbo.GetPriceDescription(Contacts.ContId) end) as priceDescription
  , dbo.GetEnableChangePriceStatus(contid) as enableChangePrice
  , isnull(backToOrigin,'') as backToOrigin
  , isnull(extraKm,'') as extraKm
  , isnull(extraPassenger,'') as extraPassenger
  , isnull(extraLoad,'') as extraLoad
  , isnull(extraDistance,'') as extraDistance
  , dbo.GetReviewPriceEnableStatus(contid) as reviewPriceEnable
  , @reviewPriceLessAllow as reviewPriceLessAllow,
   @supportNumber as supportNumber,
   (case when (@showalarm=1 and isnull(offAlarm,0)=0) then 0 else 1 end ) as isSeen
    from Contacts
        left outer join CarKhat on(Khat2=Contacts.taxicode)
        left outer join Khodro on(Id=CarId)
        left outer join Moshtarek on (moshid=MoshCode)
    where 
  taxicode=@userCode and isnull(Finished,0)=0 and KhodroCode=@carCode and contdate>'1395/08/25'
        and ((carkhat.ToDate is null)or(len(rtrim(carkhat.ToDate))<10))
        and status=1
    order by  ContId
    for json path)
    select ISNULL( @strjson,'[]')
end 