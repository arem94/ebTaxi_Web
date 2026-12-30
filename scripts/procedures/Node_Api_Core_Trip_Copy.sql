Create proc [dbo].[Node_Api_Core_Trip_Copy]
@tripCode int
,@userId int
,@newStCode int = -1
,@newMoshCode int = -1
as
begin
     declare @MoshCode int
     declare @StCode int
     declare @SerType int
	 declare @CarType int
	 declare @sharh varchar(150)
	 declare @Eshcode int
	 declare @TrafficPlan int
	 declare @IMEIC varchar(25)
	 declare @FromLat float
	 declare @FromLon float
	 declare @Tolat float
	 declare @ToLon float
	 declare @toLat2 float
	 declare @toLng2 float
	 declare @per int
	 declare @MaxDiscount numeric(18,0)
     declare @maghsad varchar(150)
     declare @maghsad2 varchar(150)
	 declare @St3 int
	 declare @Mabdef numeric(18,0)
	 declare @stcode2 int
	 declare @PayType int
	 declare @stoptime int
	 declare @Masafat int
	 declare @qCode int
	 declare @mapDistance1 int
	 declare @mapDistance2 int
	 declare @oldDriverCode int
	 declare @companyCode int
	 declare @gender int
	 declare @calcDistance int
	 declare @totalDistance int
	 declare @totalDuration int
	 declare @calcPrice int
	 declare @tempTripCode int
	 declare @accessibilityStr varchar(500)
	 declare @mobile varchar(15)

	 declare @custCode int
	 select 
       @MoshCode=case when isnull(@newMoshCode,-1)=-1 then MoshCode else @newMoshCode end
      ,@StCode=case when isnull(@newStCode,-1)=-1 then StCode else @newStCode end
	  ,@userId=case when isnull(@userId,-1)=-1 then userId else @userId end
      ,@SerType=SerType 
	  ,@CarType=CarType 
	  ,@sharh=sharh 
	  ,@Eshcode=Eshcode 
	  ,@TrafficPlan=TrafficPlan 
	  ,@oldDriverCode = taxicode
	  ,@IMEIC=IMEIC
	  ,@FromLat =FromLat
	  ,@FromLon=FromLon 
	  ,@Tolat =Tolat
	  ,@ToLon =ToLon
	  ,@toLat2 =toLat2
	  ,@toLng2 =toLng2
	  ,@per=per
	  ,@MaxDiscount =MaxDiscount
      ,@maghsad =maghsad
      ,@maghsad2 =maghsad2
	  ,@St3 =St3
	  ,@Mabdef =Mabdef
	  ,@stcode2=stcode2 
	  ,@PayType =PayType
	  ,@stoptime = stoptime 
	  ,@Masafat = Masafat
	  ,@qCode = qCode
	  ,@mapDistance1=mapDistance1 
	  ,@mapDistance2 =mapDistance2
	  ,@companyCode = ServiceCompany
	  ,@gender = gender
	  ,@accessibilityStr = accessibilityStr
	  ,@calcDistance = calcDistance
	  ,@totalDistance = totalDistance
	  ,@totalDuration = totalDuration
	  ,@calcPrice = calcPrice
	  ,@tempTripCode = tempTripCode
	  ,@custCode = custCode
	  ,@mobile = mobile
	  from Contacts where ContId=@tripCode

      
	  insert into Contacts(ContDate,ContTime,MoshCode,StCode,Status,UserId,SerType,CarType,Dest,priority,Canceled,sharh,PcName,Eshcode
       ,TrafficPlan,PerDiscount,IMEIC,FromLat,FromLon,Tolat,ToLon,Per,MaxDiscount,maghsad,St3,Mabdef,maghsad2,stcode2,PayType,stoptime
	   ,toLat2,toLng2,masafat,qCode,mapDistance1,mapDistance2,ServiceCompany,copyTripCode,
	   gender,accessibilityStr,calcDistance,totalDistance,totalDuration,calcPrice,tempTripCode,custCode,mobile,uuid)
        values(dbo.GetServerDate()
		       ,dbo.GetServerTime()
			   ,@MoshCode
			   ,@StCode
			   ,0
			   ,@userId
			   ,@SerType
			   ,@CarType
			   ,concat('كپي از فرم ',@oldDriverCode)
			   ,1
			   ,0
			   ,''--@sharh
			   ,'Copy'
               ,@Eshcode
               ,@TrafficPlan
			   ,0
			   ,@IMEIC
			   ,isnull(@FromLat,0)
			   ,isnull(@FromLon,0)
			   ,isnull(@Tolat,0)
			   ,isnull(@ToLon,0)
			   ,isnull(@per,0)
			   ,isnull(@MaxDiscount,0)
			   ,isnull(@maghsad,'')
			   ,@St3
			   ,@Mabdef
			   ,isnull(@maghsad2,'')
			   ,@stcode2
			   ,isnull(@PayType,0)
			   ,isnull(@stoptime,0)
			   ,@toLat2
			   ,@toLng2
			   ,@Masafat
			   ,@qCode
			   ,@mapDistance1
			   ,@mapDistance2
			   ,@companyCode
			   ,@tripCode
			   ,@gender
			   ,@accessibilityStr
			   ,@calcDistance
			   ,@totalDistance
			   ,@totalDuration
			   ,@calcPrice
			   ,@tempTripCode
			   ,@custCode 
			   ,@mobile
			   ,newID()
			   )
	



	declare @lastTripId int
	set  @lastTripId = SCOPE_IDENTITY() 



	insert into tblAccessibilityTrip (accessibilityCode,tripCode) select accessibilityCode,@lastTripId from tblAccessibilityTrip where tripCode = @tripCode
	--select 	 @lastTripId,
	--		 @StCode,
	--		 @carType,
	--		 @Eshcode,
	--		 @SerType

	insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,orderRow) 
	select @lastTripId,custAddressCode,distance,duration,orderRow from tblTripAddresses
	where tripCode = @tripCode
	and isnull(isArchive,0) = 0

	insert into tblTripPath (tripCode,distance,duration,traffic,routePath,routeSummary)
	select @lastTripId,distance,duration,traffic,routePath,routeSummary from tblTripPath 
	where tripCode = @tripCode
	and isnull(isArchive,0) = 0

	
	declare @tripPriceCode int 
	select top 1 @tripPriceCode = id from tblTripPrice 
	where tripCode = @tripCode
	order by saveTime desc

	
	insert into tblTripPrice (tripCode,distancePrice,movingPrice,trafficPrice,stopTimePrice,increasePrice,staticPrice,minPrice,finalPrice,saveTime,tariffCode)
	select top 1 @lastTripId,distancePrice,movingPrice,trafficPrice,stopTimePrice,increasePrice,staticPrice,minPrice,finalPrice,saveTime,tariffCode from tblTripPrice 
	where id = @tripPriceCode

	declare @lastTripPriceId int
	set  @lastTripPriceId = SCOPE_IDENTITY() 

	insert into tblTripPriceDetailsV2 (rangePrice,pricePerUnit,conditionCode,priceType,ruleId,startValue,endValue,[desc],tripPriceCode)
	select rangePrice,pricePerUnit,conditionCode,priceType,ruleId,startValue,endValue,[desc],@lastTripPriceId from tblTripPriceDetailsV2
	where tripPriceCode = @tripPriceCode


	exec dbo.Node_Api_Core_TripAlarm_Insert 
			@tripCode = @lastTripId,
			@stCode = @StCode,
			@tripType = @carType ,
			@eshCode = @Eshcode	
	return @lastTripId
end
