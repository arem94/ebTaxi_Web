
Create FUNCTION [dbo].[Node_Smartcode2DriverCode] (@smartCode int)
RETURNS varchar(20)  AS  
BEGIN 
  Declare @Result int
  
    select top 1  @Result =khat2
	from DrvCar left outer join 
	CarKhat on(CarKhat.CarId=DrvCar.Carcode)
    where DrvCode=@smartCode   
	and len(rtrim(isnull(DrvCar.ToDate,'')))<10
    and len(rtrim(isnull(CarKhat.ToDate,'')))<10
    and khat2 is not null
	order by DrvCar.FromDate desc
    Return  isnull(@Result,'') 
END
