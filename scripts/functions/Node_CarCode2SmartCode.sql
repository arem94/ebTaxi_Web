Create FUNCTION [dbo].[Node_CarCode2SmartCode](@CarCode int)
RETURNS int  AS  
BEGIN 
Declare @Result int
   select top 1 @Result=DrvCode from khodro 
   left outer join DrvCar on(Carcode=Id)
   where khodro.id=@CarCode and isnull(DrvCar.IsActive,1)=1 and DrvCar.Type=1  
   order by  drvCarAutoId desc
   Return  isnull(@Result,0) 
END

