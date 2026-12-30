Create function [dbo].[Node_GetPushMessage](
@tripCode bigint,
@smartCode int=0,
@driverCode int=0,
@carCode int=0,
@policy varchar(10) = '1'
)
Returns nvarchar(max)
as 
begin
	declare @result varchar(max)
   declare @dontShowPrice int
   select  @dontShowPrice=isnull(dontShowDriverTripPrice,0)
    from savabet
    set @result = (select top 1 case when (MabDef>0)and (@dontShowPrice=1)  
		 		then cast(mabDef as int) * dbo.getCurrencyExchangeRate()
				else 0
				end as price,
			case when (MabDef>0)and (@dontShowPrice=0)  
				then concat(dbo.AddSeperator(cast(mabDef as int) * dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())
				else '' --dbo.GetPriceDescription(ContactsTemp.ContId)
				end as priceStr,
			--dbo.Node_GetTripPriceDiscountDesc(contid) as priceDescription,
			'' as priceDescription,

			case when isnull(FromLat,0) = 0 then cast(Stations.Lat as numeric(18,5)) else cast(isnull(FromLat,0) as numeric(18,5)) end  originLat,
			case when isnull(FromLon,0) = 0 then cast(Stations.Long as numeric(18,5)) else cast(isnull(FromLon,0) as numeric(18,5)) end  originLng,

			(case when  isnull(ContactsTemp. userid,0)=0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,1,4,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)=0  and @policy not Like '%F%' then dbo.Node_GetInfoStationService(contid,1,3,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)<>0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,1,2,@driverCode,@carCode,@smartCode)
				  else dbo.Node_GetInfoStationService(contid,1,1,@driverCode,@carCode,@smartCode) end)  as originAddress,
			--isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),'') as originAddress,
      
			isnull(cast(Tolat as numeric(18,5)),0)destLat,
			isnull(cast(ToLon as numeric(18,5)),0)destLng,
			

			(case when  isnull(ContactsTemp. userid,0)=0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,2,4,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)=0  and @policy not Like '%F%' then dbo.Node_GetInfoStationService(contid,2,3,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)<>0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,2,2,@driverCode,@carCode,@smartCode)
				  else dbo.Node_GetInfoStationService(contid,2,1,@driverCode,@carCode,@smartCode) end)  as destAddress,
		
			isnull(cast(toLat2 as numeric(18,5)),0)destLat2,
			isnull(cast(toLng2 as numeric(18,5)),0)destLng2,

			(case when  isnull(ContactsTemp. userid,0)=0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,3,4,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)=0  and @policy not Like '%F%' then dbo.Node_GetInfoStationService(contid,3,3,@driverCode,@carCode,@smartCode)
				  when  isnull(ContactsTemp. userid,0)<>0  and @policy Like '%F%' then dbo.Node_GetInfoStationService(contid,3,2,@driverCode,@carCode,@smartCode)
				  else dbo.Node_GetInfoStationService(contid,3,1,@driverCode,@carCode,@smartCode) end)  as destAddress2,

			--Contacts.maghsad2 as destAddress2,
			
			
			--isnull(maghsad,'') as destAddress,
			
  			isnull(contid,0) as tripCode,
			uuid as uuid,
			encryptId as encryptId,
			[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,

			Replace(Replace(CONCAT_WS(',',isnull(accessibilityStr,''),(case when isnull(backToOrigin,0) <> 0 then 'سفر رفت و برگشت' else NULL end) ,
				(case when isnull(SerType,0) = 1 then 'در اختیار' else NULL end),
				(case when isnull(extraLoad,0) <> 0 then 'دارای بار اضافه' else NULL end) ,
				(case when ISNULL(stopTime,0) > 0 then concat(ISNULL(stopTime,0),'دقیقه توقف') else NULL end),
				(case when isnull(Presence,0)=1 then 'حضوری' when agentType=3 then 'تلفنی'  
					 when agentType=1 then 'اینترنتی'
					 when agentType=0 then 'اینترنتی'else '' end),		
				isnull(sharh,null),
				(case when calcDistance < 1000 then concat(calcDistance , ' متر') 
					when stCode2 = 100 then null 
					else  concat(cast(calcDistance/1000.0 as numeric(18,1)) , ' km') end),

				(case when isnull(extraPassenger,0) <> 0 then 'دارای مسافر اضافه' else NULL end),
				[dbo].[Node_GetPassengerStarStr](tripCount)),',,',','),', ,',',')
				as tags
    FROM ContactsTemp
            LEFT OUTER JOIN moshtarek
            ON ( moshid = moshcode )
            left outer join Stations on(StId=StCode)
			left outer join tblPassengerTripCount  on Moshtarek.MoshTel = tblPassengerTripCount.callerId
			where contid=@tripCode
			
			 for json path,without_array_wrapper)


	declare @msg varchar(500) =''
	declare @type int = 2 
	if @policy = '1' or @policy = '2' or @policy = '3' or @policy = '4' or @policy = '5' or upper(@policy) = 'A'
	begin
		set @type = 2 
	end
	else if @policy = 'J1' or @policy = 'J2' or @policy = 'J3' or @policy = 'J4' or @policy = 'J5' or upper(@policy) = 'JA'
	begin
		set @type = 2 
	end
	else if UPPER(@policy) ='F' or UPPER(@policy) ='F1' or UPPER(@policy) ='F2' or UPPER(@policy) ='F3' or UPPER(@policy) ='F4'
	begin
		set @type = 5 
	end
	else if UPPER(@policy) ='D'
	begin
		set @msg = 'شما یک سفر مستقیم داریم لطفا برای انجام و اطلاعات سفر به صفحه سفرهای من مراجعه کنید'
		set @type = 6
	end

	set @result= Concat('{"type":',@type,',"result":',@result,',"msg":"'+@msg+'"}')

	return @result

end