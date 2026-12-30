Create   proc [dbo].[Node_Api_Driver_TaxiMeter_Tariff]
 @driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
,@natCode char(10)
AS
BEGIN
  select tId as tariffCode,
  tariffName typeName,
  CarClass.className as carTypeName,
  incomePrice,
  pricePerKM,
  pricePerStopingMin 
  from CarClassTaximeter
  left outer join CarClass on classCode = CarClass.classId
  where ISNULL(useInTaximeter,0)=1
end     

