Create proc [dbo].[Node_Api_Panel_IO_Point_Trip_Insert]
 @companyCode int
,@tempTripCode int
,@userCode int                                                           
,@plaque varchar(15) = null
,@isWithOutDest smallInt
,@routePathStr varchar(500)
,@carCode int
,@driverCode int
,@smartCode int
,@oStCode int
,@classCode int
,@customerName varchar(50)
,@customerPhone varchar(11)
,@routePath varchar(2000) = null
AS
BEGIN


	declare @_carCode int 
	declare @_smartCode int
	declare @_driverCode int 
	declare @sourceStation int 
	declare @destlat float 
	declare @destLon float 
	declare @_customerName varchar(50)
	declare @_customerPhone varchar(11) 
	declare @price numeric(18,0) 
	declare @destination varchar(100) 
	declare @extraPassenger int 
	declare @extraLoad int 
	declare @stopTime int 
	declare @distance int
	declare @duration int
	declare @traffic int
	declare @_classCode int 
	declare @calcPriceId int
	declare @extraFare  int = 0
	select 
		@sourceStation = oStCode,
		@destlat  = d1Lat,
		@destLon = d1Lng,
		@_customerName = custName,
		@_customerPhone  = dbo.RemoveFirstZero(mobile),
		@price = price,
		@destination = d1Address,
		@extraPassenger = isMorePeople,
		@extraLoad = isMoreLoad,
		@stopTime = stopTime,
		@distance = distance1,
		@_classCode = tripType,
		@_carCode = carCode,
		@_smartCode = smartCode,
		@_driverCode = driverCode,
		@extraFare = extraFare,
		@calcPriceId = calcPriceId,
		@duration = duration1,
		@traffic = duration1 - (distance1*50/1000)
	from tblTripRequestTemp 
	where id = @tempTripCode

	if(@isWithOutDest=1)
	begin
		SET @_classCode = @classCode
		SET @sourceStation = @oStCode
		set @_customerName = @customerName
		set @_customerPhone = @customerPhone
		if(isnull(@driverCode,0)=0)
		begin
			select @_driverCode = taxiCode,@_smartCode = smartCode ,@_carCode = carCode  from  StRegister where stRId = [dbo].[Node_FindStFirstPriority_StRegId](@sourceStation,null,@_classCode,'')
		end
		else
		begin
			SET @_carCode = @carCode
			SET @_smartCode = @smartCode
			SET @_driverCode = @driverCode
		end
	end


	--برای جلو گیری از ارسال یک خودرو برای دو نفر در صورت همزانی ارسال سفر توسط دو اپراتور
	--بررسی میشود که کد انتخابی در صف حضور دارد یا نه 
	-- برای ارسال سفر حتما باید کد خودرو در صف حضور داشته باشد
	declare @isInQue int = 0
	select 
	@isInQue = case when count(*) > 0 then 1 else 0 end 
	from StRegisterTemp 
	left outer join Khodro on (Khodro.id=StRegisterTemp.carcode)
	where
	(isnull(@companyCode,0) = 0 or Khodro.companyCode=@companyCode)
	and StRegisterTemp.companyCode is not null
--	and (isnull(@lineCode,0) = 0 or lineCode = @lineCode )
	and (isnull(@sourceStation,0) = 0 or StationCode = @sourceStation )
	and (CarClass = @_classCode)
	and stroutdate is null 
	and @_driverCode = TaxiCode
	group by TaxiCode 

	if isnull(@companyCode,0)<>0 
	begin
		if isnull(@tempTripCode,0)<>0 or @isWithOutDest = 1
		begin
			if @isInQue = 1 
			begin
				if(isnull(@_driverCode,0)<>0)
				begin

					declare @mobile varchar(11)
					declare @Ins int
					set @mobile=dbo.RemoveFirstZero(@_customerPhone)
   
					declare @sourceLat float
					declare @sourceLon float
					declare @destStation int

					set @destStation = dbo.Node_FindSt(@destlat,@destLon,1,@companyCode)

					set  @destStation=dbo.Node_FindSt(@destlat,@destLon,1,@companyCode)

					select @sourceLat=cast(Lat as float),@sourceLon=cast(Long as float) from Stations where StId=@sourceStation

					if isnull(@destStation,0)=0
					begin
						set @destStation=@sourceStation
					end

					insert into Moshtarek(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms)
					values
					(dbo.removeFirstZero( @customerPhone)
					,@_customerName
					,dbo.removeFirstZero(@customerPhone)
					,' ایستگاه '+cast(@sourceStation as varchar(10))
					,''
					,''
					,@sourceStation
					,1
					,@userCode
					,dbo.FN_MiladiToShamsi(GETDATE()) 
					,0
					,0
					)
					select  @Ins=max(MoshID) from Moshtarek where Moshtel=dbo.removeFirstZero(@customerPhone) 

					if(isnull(@plaque,'')='')
					begin
						select  @plaque = concat(p2,'',ph,' ',p3,'-',pIran) from khodro where Id = @_carCode
					end


					
			/************************************************************************/
		
					
					DECLARE @custAddressIDs TABLE (caId INT,distance int,duration int,rowId int);
					declare @addresses [AddressModelV4]
					insert into @addresses (fullAddress,findAddress,lat,lng,distance,duration,traffic)
					select StName,StName,lat,Long,0,0,0 from stations
					where stId = @oStCode
					union all
					select @destination,@destination,@destlat,@destLon,@distance,@duration,@traffic 
				

						SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

						begin transaction

							declare @custCode2 int

							declare @normalizedMobile varchar(15) = dbo.Node_NormalizePhone(@customerPhone)
							select @custCode2 = custId from tblCustomer where callTel = @normalizedMobile 

							if(rtrim(ltrim(isnull(@customerPhone,''))) = '')
							begin
								set @custCode2 = 0
							end
							
								
								;WITH src AS (
									SELECT
										fullAddress,
										neighbourhood,
										lat,
										lng,
										phoneNumber,
										addressCode,
										@custCode2 AS custCode,
										dbo.Node_AddressHash(fullAddress) AS hashFullAddress,
										ROW_NUMBER() OVER (
											PARTITION BY dbo.Node_AddressHash(fullAddress)
											ORDER BY rowId
										) AS rn
									FROM @addresses
								)
								
								MERGE tblCustAddresses WITH (HOLDLOCK) AS tgt
								USING (
									 SELECT *
										FROM src
										WHERE rn = 1
								) AS src
								ON tgt.custCode = src.custCode
								AND tgt.hashFullAddress = src.hashFullAddress
								AND isnull(tgt.isArchive,0) = 0

								WHEN NOT MATCHED THEN
									INSERT (
										fullAddress,
										areaName,
										lat,
										lng,
										addressTel,
										stCode,
										custCode,
										hashFullAddress,
										opCode,
										insertTime
									)
									VALUES (
										src.fullAddress,
										src.neighbourhood,
										src.lat,
										src.lng,
										src.phoneNumber,
										src.addressCode,
										src.custCode,
										src.hashFullAddress,
										1,
										getDate()
									);

				
								INSERT INTO @custAddressIDs (caId, rowId, distance, duration)
								SELECT
									tgt.caId,
									src.rowId,
									src.distance,
									src.duration
								FROM @addresses AS src
								JOIN tblCustAddresses AS tgt
								  ON tgt.custCode = @custCode2
								 AND tgt.hashFullAddress = dbo.Node_AddressHash(src.fullAddress)
							     AND isnull(tgt.isArchive,0) = 0;

						commit transaction
					/************************************************************************/

					insert into Contacts(
							  ContDate,
							  ContTime,
							  SendDate,
							  SendTime,
							  MoshCode,
							  StCode,
							  [Status],
							  UserId,
							  SerType,
							  CarType,
							  [priority],
							  sharh,

							  taxiCode,
							  hoshcode,
							  khodroCode,
							  PcName,
							  StReg,
							  SharhInSms,
							  EshCode,
							  Maghsad,
							  PerDiscount,
							  Dest,		
				  	
							  FromLat,
							  FromLon,
							  Tolat,
							  ToLon,
							  Mabdef,
							  Per,
							  stopTime,
	
							  St3,			  
							  MaxDiscount,
							  voipId,
							  extraFare ,
							  backToOrigin ,
							  extraPassenger,
							  extraLoad ,
							  mapDistance1 ,
							  mapDistance2 ,
							  extraKm ,
							  ServiceCompany,
							  discountCode
							  ,serviceGroupCode
							  ,routePathStr

							  ,tripTempReqId
							  ,calcDistance 
							  ,calcPrice
							  )
							  values( 
							   dbo.GetServerDate()
							  ,dbo.GetServerTime()
							  ,	   dbo.GetServerDate()
							  ,dbo.GetServerTime()
							  ,@Ins

							  ,@sourceStation
							  ,1
							  ,@userCode
							  ,(case when @isWithoutDest = 0 then 2 else 0 end)
							  ,0
							  
							  ,10
							  ,'پلاک خودرو : '+@plaque+''
							  ,@_driverCode
							  ,@_smartCode
							  ,@_carCode


							  ,'IO'
							  ,@sourceStation
							  ,0
							  ,null
							  ,@destination

							  ,0
							  ,''
							  ,@sourceLat  
							  ,@sourceLon 
							  ,@destlat
							  
							  ,@destLon 
							 ,@Price
							 ,0
							 ,@stopTime
							 ,@destStation
     						 
							 ,0
							 ,''
							 ,@extraFare 
							 ,0 
							 ,@extraPassenger
							 
							 ,@extraLoad 
							 ,@distance 
							 ,0 
							 ,0 
							 ,@companyCode
							 ,0
							 ,3
							 ,@routePathStr

							 ,@tempTripCode
							 ,@distance
							 ,@price
							 
							 )
     
					declare @tripCode int

					select  @tripCode=max(contId) from contacts where moshcode=@Ins 

					update tblTripPrice set tripCode = @tripCode where id = @calcPriceId

					update StRegister set StrOutDate=dbo.GetServerDate()
						 ,StrOutTime=dbo.GetServerTime()
						 ,smartCode=@_smartCode
						 ,carCode=@_carCode
						 ,ExitType=0
						 ,tripCode=@tripCode
						  where TaxiCode=@_driverCode
						  and StrOutDate is null
						  and isnull(companyCode,0)=isnull(@companyCode,0)

					update StRegisterTemp set StrOutDate=dbo.GetServerDate()
						 ,StrOutTime=dbo.GetServerTime()
						 ,smartCode=@_smartCode
						 ,carCode=@_carCode
						 ,ExitType=0
						 ,tripCode=@tripCode
						  where TaxiCode=@_driverCode
						  and StrOutDate is null
						  and isnull(companyCode,0)=isnull(@companyCode,0)

					insert into tblTripPath (routepath,distance,duration,traffic,tripCode,routeSummary)
					values(@routePath,@distance,@duration,@traffic,@tripCode,@routePathStr)

					insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,orderRow)
					select @tripCode,caId,distance,duration,rowId from @custAddressIDs
			

					declare @msg varchar(max) = dbo.Node_GetPushMessage(@tripCode,
								0,
								@_driverCode,
								0,
								'D')
					exec dbo.Node_Api_Core_Driver_Message_Send @_driverCode ,@msg ,120
			
			
					declare @driverName varchar(100)
					declare @drvMobile varchar(11)
					declare @_plaque varchar(30) 
					select @_plaque = concat(pIran,' - ',p2,ph,p3) from  Khodro  where Id = @_carCode
			
					select 
					@driverName = concat (Name,Family) ,
					@drvMobile = Mobile
					from  Drivers
					where ParNo = @_smartCode
			
					declare @smsText varchar(500)=concat('تاکسیران گرامی کد ',@_driverCode,' سفر به مقصد ',@destination,'  از مسیر ',@routePathStr,' در تاریخ ',dbo.GetServerDate(),' ساعت ',dbo.GetServerTime(),' به مبلغ ',dbo.AddSeperator(@price/10),' تومان به شما اختصاص یافت.')
					declare @smsReciver varchar(11)-- = @drvMobile
					if(isnull(@plaque,'')<>'')
					begin
						set @_plaque = @plaque
						set @driverName = 'متفرقه'
					--	set @drvMobile = 'پشتیبانی'
					end
					
					insert into tblSms (receiver,msgText) values (@customerPhone,concat('مهمان گرامی تاکسی زرد 133 با پلاک ',@plaque,' و شماره تماس ',@drvMobile,' برای شما اعزام شد'))
					 

					select @tripCode as tripCode,
					@_driverCode as driverCode,
					@driverName as drvName,
					@drvMobile as drvMobile,
					@_plaque as plaque,
					@smsText as smsText,
					@drvMobile as smsReciver,
					@customerPhone as custSms


					return 1
				end
				else
				begin
					select 'راننده یافت نشد' as msg
					return 0
				end
			end
			else
			begin
				select 'این راننده در صف حضور ندارد' as msg
				return -1
			end

		 end
		else 
		begin
			select 'هزینه سفر محاسبه نشده است' as msg
			return -2		
		end
	end
	else
	begin
		select 'این کاربر مجاز به ثبت سفر نمیباشد' as msg
		return -3
	end


end