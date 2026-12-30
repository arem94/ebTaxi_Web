Create PROCEDURE [dbo].[Node_Api_Survey_Trip_View](@refNum varchar(10))	
AS
BEGIN

declare @headerFactor	varchar(70)	
declare @descFactor	varchar(100)	
declare @addrFactor	varchar(150)	
declare @telFactor	varchar(100)	
declare @survetPanelHeader	varchar(100)	
declare @videoUrl	varchar(100)	
declare @customerAppLink	varchar(150)	
declare @safeCallNumber	varchar(20)	
declare @rulesUrl	varchar(400)	
declare @showSignupDriver	tinyint	
declare @driverRegisterLink	nvarchar(500)	
declare @customerDirectAppLink nvarchar(500)
declare @surveyPaymentUrl nvarchar(200)

   select @headerFactor=isnull(headerFactor,''),@descFactor=isnull(descFactor,''),@addrFactor=isnull(addrFactor,'')
   ,@telFactor=isnull(telFactor,'') ,@survetPanelHeader=isnull(survetPanelHeader,'') 
    ,@videoUrl=isnull(videoUrl,'') ,@customerAppLink=isnull(customerAppLink,'') ,@safeCallNumber=isnull(safeCallNumber,'')
	,@rulesUrl=isnull(surveyRulesUrl,''),@showSignupDriver=isnull(showSignupDriver,0) ,
	@driverRegisterLink = driverRegisterLink,
	@customerDirectAppLink = customerDirectAppLink,@surveyPaymentUrl=surveyPaymentUrl from Savabet
    
   select 
      CarType.tname as cartype
	  ,p3+ph+p2+' ايران '+Piran as plak
	  ,isnull(name,'')+' '+isnull(family,'') as driverName
	  , isnull(color,'') as color
	  ,ContactsTemp.taxicode
	  , (case when isnull(@safeCallNumber,'')<>'' then @safeCallNumber else isnull(mobgps,'') end ) as driverMob
	  ,moshaddr+(case when isnull(moshzang,'') <>'' then ' زنگ '+moshzang else '' end) as addr
	  ,isnull(maghsad,'') as destination1
	  ,isnull(maghsad2,'') as destination2
	  ,(case when isnull(mabser,0)=0 then 'ثبت نشده' else cast(floor(mabser/10) as varchar(10)) +' '+'تومان' end ) as price,
	  isnull(mabser,0) as mabser,
	  isnull(finished,0) as finished,
	  isnull(natcode,'') as natCode,
	  isnull(DriverScore,0) as DriverScore,
	  isnull(MoshName,'') as passengerName,
	  contid as serviceCode,
	  contdate as serviceDate,
	  isnull(PUGTime,'') as enterTime,
	  isnull(FinishTime,'') as exitTime,
	  isnull(Dest,'') as Dest
	  ,@headerFactor as headerFactor
	  ,@descFactor as descFactor
	  ,@addrFactor as addrFactor
	  ,@telFactor as telFactor
	  ,@survetPanelHeader as survetPanelHeader
	  ,isnull(floor(isnull(distance,0)/1000),0) as distance
	  --,isnull(Contacts.stopTime,0) as stopTime
	  ,isnull(sharh,'') as descTript
	  ,isnull(@videoUrl,'') as videoUrl
	  ,isnull(@customerAppLink,'') as customerAppLink
	  ,isnull(@customerDirectAppLink,'') as customerDirectAppLink
	  ,isnull(feedbackText,'') as feedbackText
	  ,isnull(travelRoute.serviceId,0) as serviceId
      ,isnull(travelRoute.[path],'') as [path]
      ,isnull(travelRoute.duration,0) as duration
      ,isnull(travelRoute.stoptime,0) as  stoptime
      ,isnull(travelRoute.startDate,'') as startDate
      ,isnull(travelRoute.startTime,'') as startTime
      ,isnull(travelRoute.endDate,'') as endDate
      ,isnull(travelRoute.endTime,'') as endTime
	  ,@showSignupDriver as showSignupDriver 
	  ,(case when ((rtrim(@surveyPaymentUrl)='')
					or(dbo.CheckPaymentCreditServiceExist(ContactsTemp.taxicode,ContId)=1))
					or(ContactsTemp.userId = 0)
					or DATEDIFF(day,dbo.Node_2DateTime( contdate, ContTime), getdate()) > 1 then ''
		else concat(@surveyPaymentUrl,ContactsTemp.MabSer/10,'/',ContactsTemp.contId) end) as paymentUrl
	  ,0 as showTripDistance
	  ,@rulesUrl as rulesUrl
	  ,1 as showDriverLocation

	--  ,'https://arak.efspco.ir/rules' as rulesUrl
      --,isnull(travelRoute.taxiCode,0) as taxiCode
     -- ,isnull(travelRoute.distance,0) as distance
    --  ,isnull(travelRoute.price,0) as price
      ,isnull(travelRoute.movingPrice,0) as movingPrice
      ,isnull(travelRoute.stoppingPrice,0) as stoppingPrice
      ,isnull(travelRoute.firstPrice,0) as firstPrice
      ,isnull(travelRoute.firstKM,0) as firstKM
      ,isnull(travelRoute.incomePrice,0) as incomePrice
      ,isnull(travelRoute.minPrice,0) as minPrice
      ,isnull(travelRoute.increasePersent,0) as increasePersent
      ,isnull(travelRoute.pricePerMovingMin,0) as pricePerMovingMin
      ,isnull(travelRoute.freeDistance,0) as freeDistance
      ,isnull(travelRoute.freeStopTime,0) as freeStopTime
      ,isnull(travelRoute.freeMoveTime,0) as freeMoveTime
      ,isnull(travelRoute.firstPricePerKM,0) as firstPricePerKM
      ,isnull(travelRoute.pricePerKM,0) as pricePerKM
      ,isnull(travelRoute.movingTime,0) as movingTime
      ,isnull(travelRoute.distancePrice,0) as distancePrice
      ,isnull(travelRoute.stopPricePerMin,0) as stopPricePerMin
      ,isnull(travelRoute.extraFare,0) as extraFare
	  ,@driverRegisterLink as driverRegisterLink
	  ,'' as corporateLink
	  from ContactsTemp 
	  left outer join khodro on(id=KhodroCode)
	  left outer join CarType on(TCode=CType) 
      left outer join Drivers on(ParNo=hoshCode)
      left outer join Moshtarek on(MoshID=MoshCode)
	  left outer join travelRoute on (serviceId=ContId)
	  where encryptId=@refNum
      order by ContId desc
END

