Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Add]
@userCode int,
@tariffName Varchar(100),
@minPriceDay int,
@minPriceNight int,
@incomePrice int,
@pricePerKM int,
@pricePerStopingMin int,
@pricePerMovingMin int,
@freeDistance int,
@freeStopTime int,
@freeMoveTime int,
@roundNumber int,
@maxStopSpeed int,
@startStation int,
@endStation int,
@nightFrom int,
@nightTo int,
@nightPercent int,
@dayPercent int,
@specialPercent int,

@coolerPrice int,
@insurancePrice int,
@extraPassenger int,
@extraLoad int,
@back2originPercent int,
@percentSecondPathFromStartPrice int,
@classCode int,
@archiveDate datetime2(7),
@saveDate dateTime2(7),
@staticPrice int,
@parkingPrice int,
@companyCode int,
@lineCode int,
@carDegree int,
@useInTaximeter int,
@useInAppSevice int,
@useInCallSevice int,
@toArea int

as
begin
	insert into CarClassTaximeter (
		 tariffName
		,minPriceDay
		,minPriceNight
		,incomePrice
		,pricePerKM
		,pricePerStopingMin
		,pricePerMovingMin
		,freeDistance
		,freeStopTime
		,freeMoveTime
		,roundNumber
		,maxStopSpeed
		,startStation
		,endStation
		,nightFrom
		,nightTo
		,increasePersentNight
		,increasePersentDay
		,weatherAddedPercent
		,coolerPrice
		,insurancePrice
		,extraPassenger
		,extraLoad
		,returnServicePerc
		,percentSecondPathFromStartPrice
		,classCode
		,saveDate
		,archiveDate
		,parkingPrice
		,staticPrice
		,companyCode
		,lineCode
		,carDegree
		,toArea
		,useInTaximeter
		,useInAppSevice
		,useInCallSevice)
		values(
		@tariffName
		,@minPriceDay
		,@minPriceNight
		,@incomePrice
		,@pricePerKM
		,@pricePerStopingMin
		,@pricePerMovingMin
		,@freeDistance
		,@freeStopTime
		,@freeMoveTime
		,@roundNumber
		,@maxStopSpeed
		,@startStation
		,@endStation
		,@nightFrom
		,@nightTo
		,@nightPercent
		,@dayPercent
		,@specialPercent
		,@coolerPrice
		,@insurancePrice
		,@extraPassenger
		,@extraLoad
		,@back2originPercent
		,@percentSecondPathFromStartPrice
		,@classCode
		,isnull(@saveDate,GETDATE())
		,@archiveDate
		,@parkingPrice
		,@staticPrice
		,@companyCode
		,@lineCode
		,@carDegree
		,@toArea
		,@useInTaximeter
		,@useInAppSevice
		,@useInCallSevice)
		
	
end