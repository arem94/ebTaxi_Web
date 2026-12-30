Create proc [dbo].[Node_Api_Customer_Trip_Details_V4]
	@tripCode int,@tripUUID uniqueidentifier
AS
BEGIN
	declare @chatEnable bit = 0;
	declare @directPayEnable bit = 0;

	select
		@chatEnable     			=isnull(customerChatEnable,0),
		@directPayEnable            =isnull(customerDirectPayEnable,0)
	from Savabet


	declare @sumDirectPayment numeric(18,0) 
	select @sumDirectPayment = sum(amount) 
	from tblPayment
	where tripUUID = @tripUUID 
	and isnull(isDone,0) = 1

	select
		tblTripRequestTemp.id   as tempTripCode ,
		cast((case when isnull(mabser,0)=0 and Contacts.Finished <> 1 
			then isnull(mabdef,0)*dbo.GetCurrencyExchangeRate() 
			else  isnull(mabser,0)*dbo.GetCurrencyExchangeRate() end 
		) as numeric(18,0)) as price,

		(case when isnull(mabser,0)=0 and Contacts.Finished <> 1 
			then dbo.GetPriceStr(isnull(mabdef,0)*dbo.GetCurrencyExchangeRate(),case when Contacts.SerType=0 then null else 0 end) 
			else  dbo.GetPriceStr(isnull(mabser,0)*dbo.GetCurrencyExchangeRate(),1) end 
		) as priceStr,
		'' 		as	priceDesc,
		Contacts.extraFare * dbo.GetCurrencyExchangeRate()      as  extraFare,
		Contacts.ContDate		as	reqDate,
		Contacts.ContTime		as    reqTime,
		Contacts.backToOrigin	as	isBackToOrigin,
		Contacts.extraLoad		as	isMoreLoad,
		Contacts.extraPassenger	as	isMorePeople,
		Contacts.stopTime		as	stopTime,
		Contacts.CarType	as		tripType,
		CarClass.className as tripTypeName,
		CarClass.classImage as tripTypeIcon,
		CarClass.classDesc as tripTypeDesc,
		tblTripRequestTemp.discountCode					 as discountCode,
		Contacts.FromLat	as			oLat,
		Contacts.FromLon	as			oLng,
		Contacts.Tolat		as		d1Lat,
		Contacts.ToLon		as		d1Lng,
		Contacts.toLat2		as		d2Lat,
		Contacts.toLng2		as		d2Lng,
		Moshtarek.MoshAddr		as		oAddress,
		Contacts.maghsad		as		d1Address,
		Contacts.maghsad2		as 	d2Address,
		dbo.GetBalance(EshCode) as  balance,
		isnull(paytype,1)		as	payType,
		Contacts.mapDistance1		as		distance1,
		Contacts.mapDistance2		as		distance2,
		tblTripRequestTemp.duration1				as	duration1,
		tblTripRequestTemp.duration2				as	duration2,
		--dbo.GetDriverPhoneForCustomer(moshtel) as mobile,
		tblTripRequestTemp.mobile				as	mobile,
		Contacts.MoshCode	as		userCode,
		Contacts.uuid as uuid,
		Contacts.taxicode as driverCode,
		Drivers.Name as firstName,
		Drivers.Family as lastName,
		dbo.GetDriverPhoneForCustomer(MobGPS)  as driverPhoneNumber,
		--Drivers.mobile as driverPhoneNumber,
		Khodro.P2 as p2,
		Khodro.p3 as p3,
		Khodro.Ph as pAlphabet,
		Khodro.Piran as pIR,
		Khodro.Color as carColor,
		CarType.Tname as carName,
		Lastlatlon.lat as lat,
		Lastlatlon.lon as lng,
		Lastlatlon.bearing as bearing,
		isnull(Contacts.DriverScore ,0) as driverRate,
		CarClass.classImage as driverPic,
		Contacts.SendTime		as    sendTime,
		Contacts.PUGTime		as    pugTime,
		Contacts.FinishTime		as    finishedTime,
		travelRoute.duration as totalDuration,
		travelRoute.distance as totalDistance,
		travelRoute.path as travelPath,
		dbo.GetTripStatus(contacts.ContId) as tripStatus,
		dbo.GetTripStatusStr(contacts.ContId) as tripStatusStr,
		@chatEnable as chatEnable,
		cast(1 as bit) as directPayEnable,
		cast(1 as bit) as directPayEditable,
		
		
		(
			cast
			(
				(
					case when isnull(mabser,0)=0 and Contacts.Finished <> 1 
					then isnull(mabdef,0)*dbo.GetCurrencyExchangeRate() 
					else isnull(mabser,0)*dbo.GetCurrencyExchangeRate() 
					end 
				)
				as numeric(18,0)
			)
		) 
		- 
		(
			isnull(@sumDirectPayment ,0) *dbo.GetCurrencyExchangeRate()
		) 
		as unpaidPrice,

		isnull(@sumDirectPayment ,0) *dbo.GetCurrencyExchangeRate()  as pp,
		(case when isnull(contacts.payType,0)=1 then 'اعتباری' else 'نقدی' end ) as payTypeName
	from Contacts
		left outer join tblTripRequestTemp on ContId = tripCode
		left outer join Moshtarek on Contacts.MoshCode = Moshtarek.MoshId
		left join Khodro on (Contacts.khodroCode = Khodro.id) --khodroCode
		left join CarType on (CarType.TCode = Khodro.CType)
		left join Drivers on (Contacts.hoshcode = Drivers.ParNo) --hoshcode 
		left join Lastlatlon on (Lastlatlon.taxicod = Contacts.taxicode)
		left join travelRoute on (travelRoute.serviceId = Contacts.ContId)
		left join CarClass on (Contacts.SerType = CarClass.classId)
	where contid  = @tripCode

END

