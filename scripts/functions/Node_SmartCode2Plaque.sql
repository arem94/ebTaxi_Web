Create FUNCTION [dbo].[Node_Smartcode2Plaque] (@smartCode int)
RETURNS varchar(20)  AS  
BEGIN 
  Declare @Result varchar(20)
  
    select top 1  @Result =p3+ph+p2+'  ایران'+piran  from DrvCar left outer join Khodro on(Khodro.id=Carcode)
    where DrvCode=@smartCode    and len(rtrim(isnull(DrvCar.ToDate,'')))<10
	order by FromDate desc
    Return  isnull(@Result,'') 

END

