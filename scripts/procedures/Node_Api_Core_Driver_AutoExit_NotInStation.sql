Create Proc [dbo].[Node_Api_Core_Driver_AutoExit_NotInStation]
as
begin
	declare @autoExit int = 0
	declare @timeForExitStation int = 0

	select
		@autoExit= AutoExit,
		@timeForExitStation = timeForExitStation 
	from Savabet 

	create table #driverNotInArea (
	driverCode int,
	stCode int,
	stRegCode int,
	exitType int)
		
		
	insert into #driverNotInArea (driverCode,stCode,stRegCode,exitType) 
	select StRegisterTemp.taxiCode,StRegisterTemp.StationCode,strId,5 from  StRegisterTemp 
	left outer join Lastlatlon on StRegisterTemp.TaxiCode = Lastlatlon.taxicod
	left outer join LastlatlonBefore on StRegisterTemp.TaxiCode = LastlatlonBefore.taxicod
	left outer join Stations on Stations.stId = StationCode
	where StrOutDate is null and  
	isnull(Stations.enableAutoExit,0) = 1 and
	isnull(@autoExit,1) = 1 and
	DATEDIFF(MINUTE,dbo.Node_2DateTime(LastLatLon.r_date,Lastlatlon.r_time),getDate()) >= @timeForExitStation

	insert into #driverNotInArea (driverCode,stCode,stRegCode,exitType) 
	select StRegisterTemp.taxiCode,StRegisterTemp.StationCode,strId,3 from  StRegisterTemp 
	left outer join Lastlatlon on StRegisterTemp.TaxiCode = Lastlatlon.taxicod
	left outer join LastlatlonBefore on StRegisterTemp.TaxiCode = LastlatlonBefore.taxicod
	left outer join Stations on Stations.stId = StationCode
	where StrOutDate is null and  
	isnull(Stations.enableAutoExit,0) = 1 and
	isnull(@autoExit,1) = 1 and
	(
		dbo.Node_isLocationInSt(StationCode,Lastlatlon.lat,Lastlatlon.lon,10) = 0 and
		dbo.Node_isLocationInSt(StationCode,LastlatlonBefore.lat,LastlatlonBefore.lon,10) = 0
	)
  	--and	dbo.distanceFast(Lastlatlon.lat,Lastlatlon.lon,Stations.lat,stations.long) < 100000

	
	INSERT INTO tblOutputCall (ivrName, phoneNumber,driverCode)
	OUTPUT  'بدلیل قطع اینترنت ازایستگاه خارج شدیدسریعا ثبت نمایید', inserted.phoneNumber INTO tblSms (msgText,receiver)
	select  'DRV_STATION_REMOVE' as ivrName,dbo.Node_GetDriverPhoneNumber(driverCode),driverCode as phoneNumber
	from #driverNotInArea 
	where exitType = 5

	update a2 set strOutDate = dbo.Node_2ShamsiDate(getDate()),StrOutTime=dbo.Node_2Time(getDate()),ExitType = a1.exitType 
	from  StRegister as a2
	left outer join #driverNotInArea as a1  on StrId = stRegCode
	where StrId = stRegCode
	
	update a2 set strOutDate = dbo.Node_2ShamsiDate(getDate()),StrOutTime=dbo.Node_2Time(getDate()),ExitType = a1.exitType 
	from  StRegisterTemp as a2
	left outer join #driverNotInArea as a1  on StrId = stRegCode
	where StrId = stRegCode

	insert into tblPush (receiver,msgText,sendTime,ttl,chanel)
	select 
		driverCode,
		concat('{"type":7,"msg":"  شما  ',driverCode,' به دليل خروج از محدوده از ايستگاه ',stCode,' توسط سيستم خارج شديد "}' ),
		getDate() ,
		400 ,
		'driver'  
	from #driverNotInArea

	DROP TABLE #driverNotInArea;

	
end