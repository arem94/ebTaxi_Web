Create proc [dbo].[Node_Api_Panel_IO_Point_Trip_Cancel]
@companyCode int
,@lineCode int
,@userCode int
,@tripCode int = 0
,@autoSendNextTurn bit = 0
AS
BEGIN
	declare @tripCodeSMS int = 0
    declare @uniqDriverCode int
	declare @smartCodeDef int=0
	declare @carCodeDef int = 0
	declare @BackStatus int = 1
    declare @id int
	declare @carClass int

	declare @lastCarCode int
	declare @lastSmartCode int
	declare @lastDriverCode int
	declare @beforeEnterDate char(10)
	declare @beforeRegTime datetime2(7)
	declare @beforeEnterTime char(8)
	declare @stRegisterId int
	declare @tripTempReqId int
	declare @stCode int
	declare @plaque varchar(15)
	declare @routePathStr varchar(500)

	--دریافت مشخصات لازم از سفر قبلی
	select 
		@carClass = carClass,
		@lastDriverCode = taxiCode,
		@lastSmartCode = hoshCode,
		@stCode = stCode ,
		@tripTempReqId = tripTempReqId,
		@plaque = replace (sharh,'پلاک خودرو : ',''),
		@routePathStr = routePathStr,
		@lastCarCode = KhodroCode 
	from  Contacts
	left outer join khodro on KhodroCode = Khodro.id
	where contId = @tripCode

	--دریافت اخرین زمان ثبت ایتسگاه
	select 
		@beforeEnterDate=strindate,
		@beforeEnterTime=StrInTime,
		@beforeRegTime=regTime,
		@stRegisterId=stRId
	from StRegister 
	where taxiCode=@lastDriverCode
	order by StrOutDate desc,StrOutTime desc


	--لغو سفر رفته
	update Contacts set 
		 [Status]=6 
		,dest=' كنسل توسط اپراتور'
		,Finished=1
		,Finishdate=dbo.FN_MiladiToShamsi(GETDATE()) 
		,FinishTime=convert(char(8),CONVERT(time,GETDATE())) where ContId=@tripCode
	
	exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode

	--در صورت انتخاب انتساب به نفر بعد سفر برای نفر بعد ایستگاه ارسال میشود
	if @autoSendNextTurn=1 
	begin
		declare @newCarCode int
		declare @newDriverCode int
		declare @newSmartCode int

		select @newDriverCode = taxiCode,
		@newSmartCode = smartCode ,
		@newCarCode = carCode  
		from  StRegister where stRId = [dbo].[Node_FindStFirstPriority_StRegId](@stCode,null,@carClass,'')
		
		insert into tblTripRequestTemp (
			 [price]
			,[reqTime]
			,[isBackToOrigin]
			,[isMoreLoad]
			,[isMorePeople]
			,[stopTime]
			,[tripType]
			,[discountCode]
			,[oLat]
			,[oLng]
			,[d1Lat]
			,[d1Lng]
			,[d2Lat]
			,[d2Lng]
			,[oAddress]
			,[d1Address]
			,[d2Address]
			,[distance1]
			,[distance2]
			,[mobile]
			,[userCode]
			,[duration1]
			,[duration2]
			,[tripCode]
			,[extraFare]
			,[disposal]
			,[cooler]
			,[driverSex]
			,[reserveTime]
			,[escortCount]
			,[companyCode]
			,[lineCode]
			,[custName]
			,[oStCode]
			,[d1StCode]
			,[d2StCode]
			,[agentType]
			,[smartCode]
			,[carCode]
			,[driverCode])  
			select 
			[price]
			,[reqTime]
			,[isBackToOrigin]
			,[isMoreLoad]
			,[isMorePeople]
			,[stopTime]
			,[tripType]
			,[discountCode]
			,[oLat]
			,[oLng]
			,[d1Lat]
			,[d1Lng]
			,[d2Lat]
			,[d2Lng]
			,[oAddress]
			,[d1Address]
			,[d2Address]
			,[distance1]
			,[distance2]
			,[mobile]
			,[userCode]
			,[duration1]
			,[duration2]
			,[tripCode]
			,[extraFare]
			,[disposal]
			,[cooler]
			,[driverSex]
			,[reserveTime]
			,[escortCount]
			,[companyCode]
			,[lineCode]
			,[custName]
			,[oStCode]
			,[d1StCode]
			,[d2StCode]
			,[agentType]
			,@newSmartCode
			,@newCarCode
			,@newDriverCode
			from  tblTripRequestTemp
			where id = @tripTempReqId
		
		set @tripTempReqId = @@identity

		
		exec [dbo].[Node_Api_Panel_IO_Point_Trip_Insert] @companyCode,@tripTempReqId,@userCode,@plaque,0,@routePathStr 
		set @tripCodeSMS = @tripCode
	end

	--بازگشت به اولویت ایستگاه 
	insert into StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companycode,lineCode,carCode,smartCode,regTime)
	values(@lastDriverCode,@stCode,@beforeEnterDate,@beforeEnterTime,@companyCode,@lineCode,@lastCarCode,@lastSmartCode,@beforeRegTime)
	
	select @backStatus as [status],'با موفقیت سفر لغو گردید' as [message],@tripCodeSMS as tripCode  

end
