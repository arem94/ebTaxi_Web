Create  proc [dbo].[Node_Api_Driver_TaxiMeter_History]
 @driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
,@natCode char(10)
AS
BEGIN

  select top 50 
  sex as gender ,
  startDate as startDate, 
  endDate as endDate,
  price,
  distance,
  movingTime,
  stopTime ,
  pauseTime,
  moreLoading,
  uuid,
  chairPosition,
  [path]
  from ebLogs.dbo.tblTaxiMeter as tl
  left outer join ebLogs.dbo.tblTaxiMeterPath as tp on tl.tmId= tp.tmId 
  where smartCode = @smartCode   
  and isnull(tmStatus,1) = 1
  order by id desc
end     

