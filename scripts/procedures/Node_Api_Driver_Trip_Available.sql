Create proc [dbo].[Node_Api_Driver_Trip_Available]
@driverCode bigInt,
@smartCode bigInt,
@carCode bigInt,
@natCode char(10),
@companyCode int = 1
AS
BEGIN



    declare @enableMultyQue tinyInt =0
    declare @freeSerDistance int
    declare @showTimeInFreeService tinyint
	declare @dontShowPrice int
    select @freeSerDistance = freeSerDistance, @showTimeInFreeService=isnull(showTimeInFreeService,0)
		 , @enableMultyQue=isnull(EnableMultyQueInService,0)
		 ,@dontShowPrice=isnull(dontShowDriverTripPrice,0)
    from savabet
    DECLARE @NewLineChar AS CHAR(2) = CHAR(13) + CHAR(10)
	begin try
		select * from (
   			select distinct
				1 as tripType,
				Ltrim(Rtrim(Isnull(contactsTemp.sharh, ' '))) [desc],
            
				case when FromLat is null then 0 else cast(isnull(FromLat,0) as numeric(18,5)) end  originLat,
				isnull(cast(FromLon as numeric(18,5)),0) originLng,
				--isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),'') as originAddress,
				(case when  isnull(contactsTemp.userid,0)=0 then dbo.Node_getInfoStationService(contid,1,3,@driverCode,@carCode,@smartCode) else dbo.Node_getInfoStationService(contid,1,1,@driverCode,@carCode,@smartCode) end)  originAddress,
				isnull(cast(Tolat as numeric(18,5)),0)destLat,
				isnull(cast(ToLon as numeric(18,5)),0)destLng,
				--isnull(maghsad,'') as destAddress,
				(case when  isnull(contactsTemp.userid,0)=0 then dbo.Node_getInfoStationService(contid,2,3,@driverCode,@carCode,@smartCode) else dbo.Node_getInfoStationService(contid,2,1,@driverCode,@carCode,@smartCode) end)  destAddress,

				case when (isnull(maghsad2,'')<>'' and isnull(cast(toLat2 as numeric(18,5)),0)=0) then -1 
					else isnull(cast(toLat2 as numeric(18,5)),0) end secondDestLat,
				isnull(cast(toLng2 as numeric(18,5)),0)secondDestLng,
				--ISNULL(maghsad2,'') as secondDestAddress,
				(case when  isnull(contactsTemp.userid,0)=0 then dbo.Node_getInfoStationService(contid,3,3,@driverCode,@carCode,@smartCode) else dbo.Node_getInfoStationService(contid,3,1,@driverCode,@carCode,@smartCode) end)  secondDestAddress,

		
				isnull(contid,0) as tripCode,
				uuid as uuid,
				encryptId as encryptId,

				case when (MabDef>0)and (@dontShowPrice=0)  
					then cast(mabDef as int) * dbo.getCurrencyExchangeRate()
					else 0
					end as price,
				case when (MabDef>0) and (@dontShowPrice=1) 
					then concat(dbo.AddSeperator(cast(mabDef as int) *  dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())
					else  '' -- dbo.GetPriceDescription(Contacts.ContId)
					end as priceStr,
				 dbo.Node_GetTripPriceDiscountDesc(contid) as  priceDesc,
				 --'' as priceDesc,
				 stcode as stCode,
				[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,
				Replace(Replace(CONCAT_WS(',',isnull(accessibilityStr,''),'اولویت',(case when isnull(backToOrigin,0) <> 0 then 'سفر رفت و برگشت' else NULL end) ,
					(case when isnull(SerType,0) = 1 then 'در اختیار' else NULL end),
					(case when isnull(extraLoad,0) <> 0 then 'دارای بار اضافه' else NULL end) ,
					(case when ISNULL(stopTime,0) > 0 then concat(ISNULL(stopTime,0),'دقیقه توقف') else NULL end),
					(case when  isnull(contactsTemp.gender,-1) =0 then 'خانم'
							  when isnull(contactsTemp.gender,-1) =1  then 'آقا'
							  else null end),
					(case when isnull(Presence,0)=1 then 'حضوری' when agentType=3 then 'تلفنی'  
					 when agentType=1 then 'اینترنتی'
					 when agentType=0 then 'اینترنتی'else '' end),
					 		case when calcPrice > 0 then concat('حدود کرایه ',cast(calcPrice * dbo.getCurrencyExchangeRate() as numeric(18,0)) ,' ',dbo.GetCurrencyUnit()) else null end,

					(case when isnull(extraPassenger,0) <> 0 then 'دارای مسافر اضافه' else NULL end),
					(case when calcDistance < 1000 then concat(calcDistance , ' متر')  else  concat(cast(calcDistance/1000.0 as numeric(18,1)) , ' km') end),
						concat('مدت سفر ',totalDuration/60,' دقیقه'),
					[dbo].[Node_GetPassengerStarStr](tripCount)),',,',','),', ,',',')
					as tags
				 from  contactsTemp 
				 LEFT OUTER JOIN moshtarek ON ( moshid = moshcode )
				 left outer join tblPassengerTripCount  on Moshtarek.MoshTel = tblPassengerTripCount.callerId
		
				 where [Status] = 0 and
				 (isnull(ServiceCompany ,0) = 0 or isnull(ServiceCompany ,0) = @companyCode ) 
				 and dbo.Node_isDriverInPriorityList(@driverCode,ContId)>0 
             	 and case when (select count(*) from tblTripAlarm where tripCode = contId) > 0 then 1 else 0 end = 1
				 and dbo.[Node_isAllowDriverTripStation](stCode,@driverCode)=1   
                 and(dbo.checkIsValidTraffical(@carCode,ContId)=1)
				 and dbo.Node_DriverHaveTripAccessibility(ContId,@driverCode) = 1
				union all
   
				SELECT
					0 as tripType,
					Ltrim(Rtrim(Isnull(contactsTemp.sharh, ' '))) [desc],
            
					case when FromLat is null then 0 else cast(isnull(FromLat,0) as numeric(18,5)) end  originLat,
					isnull(cast(FromLon as numeric(18,5)),0) originLng,
					--isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),'') as originAddress,
					(case when  isnull(contactsTemp.userid,0)=0 then dbo.getInfoStationService(contid,1,4) else dbo.getInfoStationService(contid,1,2) end)  originAddress,
      
					isnull(cast(Tolat as numeric(18,5)),0)destLat,
					isnull(cast(ToLon as numeric(18,5)),0)destLng,
					--	isnull(maghsad,'') as destAddress,
					--(case when  isnull(Contacts. userid,0)=0 then dbo.getInfoStationService(contid,2,4) else dbo.getInfoStationService(contid,2,2) end) as destAddress,
					(case when  isnull(contactsTemp.userid,0)=0 then dbo.getInfoStationService(contid,2,4) else dbo.getInfoStationService(contid,2,2) end)  destAddress,

					case when (isnull(maghsad2,'')<>'' and isnull(cast(toLat2 as numeric(18,5)),0)=0) then -1 
						else isnull(cast(toLat2 as numeric(18,5)),0) end secondDestLat,
					isnull(cast(toLng2 as numeric(18,5)),0)secondDestLng,
   				    (case when  isnull(contactsTemp.userid,0)=0 then dbo.getInfoStationService(contid,3,4) else dbo.getInfoStationService(contid,3,2) end)  secondDestAddress,
			
					isnull(contid,0) as tripCode,
					uuid as uuid,
					encryptId as encryptId,

					case when (MabDef>0)and (@dontShowPrice=0)
		 				then cast(mabDef as int) *  dbo.getCurrencyExchangeRate()
						else 0
						end as price,
					case when (MabDef>0)and (@dontShowPrice=0)
						then concat(dbo.AddSeperator(cast(mabDef as int) *  dbo.getCurrencyExchangeRate()),' ',dbo.GetCurrencyUnit())
						else '' --dbo.GetPriceDescription(Contacts.ContId)
						end as priceStr,
					dbo.Node_GetTripPriceDiscountDesc(contid)  as priceDesc,
					--'' as priceDesc,
					stcode as stCode,
					[dbo].[Node_GetPassengerStar](tripCount) as passengerStar,

					Replace(Replace(CONCAT_WS(',',isnull(accessibilityStr,''),'آزاد',
					    (case when @showTimeInFreeService = 1  then substring(ContTime,0,6)  else NULL end) ,
						(case when isnull(backToOrigin,0) <> 0 then 'سفر رفت و برگشت' else NULL end) ,
						(case when isnull(SerType,0) = 1 then 'در اختیار' else NULL end),
						(case when isnull(extraLoad,0) <> 0 then 'دارای بار اضافه' else NULL end) ,
						(case when ISNULL(stopTime,0) > 0 then concat(ISNULL(stopTime,0),'دقیقه توقف') else NULL end),
						(case when isnull(contactsTemp.gender,-1) =0  then 'خانم'
							  when isnull(contactsTemp.gender,-1) =1  then 'آقا'
							  else null end),
						(case when isnull(Presence,0)=1 then 'حضوری' when agentType=3 then 'تلفنی'  
						 when agentType=1 then 'اینترنتی'
						 when agentType=0 then 'اینترنتی'else '' end),
						case when ltrim(rtrim(sharh)) = '' then null else isnull(sharh,null) end,
						(case when isnull(extraPassenger,0) <> 0 then 'دارای مسافر اضافه' else NULL end),
								case when calcPrice > 0 then concat('حدود کرایه ',cast(calcPrice * dbo.getCurrencyExchangeRate() as numeric(18,0)) ,' ',dbo.GetCurrencyUnit()) else null end,

						(case when calcDistance < 1000 then concat(calcDistance , ' متر')  else  concat(cast(calcDistance/1000.0 as numeric(18,1)) , ' km') end),
						concat('مدت سفر ',totalDuration/60,' دقیقه'),
						[dbo].[Node_GetPassengerStarStr](tripCount)),',,',','),', ,',',')
						as tags
				FROM contactsTemp
					LEFT OUTER JOIN moshtarek
					ON ( moshid = moshcode )
					left outer join Stations on(StId=StCode)
					left outer join tblPassengerTripCount  on Moshtarek.MoshTel = tblPassengerTripCount.callerId

				WHERE  contactsTemp.status = 0
				
					AND Isnull(freeservice, 0) = 1
					AND( 
					dbo.[Node_DistanceDriver2Passenger](@driverCode,fromLat,FromLon) < dbo.[Node_GetFreeDistanceByTrip](StCode,ContId)
					--or
					--dbo.[DistanceCarToStation](@driverCode,StCode) < dbo.[Node_GetFreeDistanceByTrip](StCode,ContId)
					)
					AND dbo.Checklockforeshterak(@driverCode, contactsTemp.eshcode) = 0
	             	AND ( ( contactsTemp.cartype = 0 )
					OR ( dbo.Getcarclass(@driverCode) = contactsTemp.cartype ) )
				
				AND ( (isnull(gender,-1)=-1) 
				       or ( (isnull(gender,-1)=0)and(dbo.[Node_FindGenderBySmartCode](@smartCode) = 0 ))
				       or ( (isnull(gender,-1)=1)and(dbo.[Node_FindGenderBySmartCode](@smartCode) = 1 ))
				    )
				

				AND Isnull(cancelType, 0) = 0
					and ( (@enableMultyQue=0)or(Dbo.GetCarQue(@driverCode)=contactsTemp.qcode) )
					and (isnull(ServiceCompany ,0) = 0 or isnull(ServiceCompany ,0) = @companyCode )   
                and(dbo.checkIsValidTraffical(@carCode,ContId)=1)
				and dbo.Node_DriverHaveTripAccessibility(ContId,@driverCode) = 1
				
	
	   ) as a

	    order by tripType desc,tripCode desc

	end try
	begin catch
	end catch


END 