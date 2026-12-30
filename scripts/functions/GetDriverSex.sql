Create   FUNCTION [dbo].[GetDriverSex] (@taxiCode int)
RETURNS int  AS  
BEGIN 
Declare @Result int

    select @Result=isnull(jensiat,1) from khodro left outer join DrvCar on(Carcode=Id)
    left outer join CarKhat on(CarId=Id)
    left outer join Drivers on(ParNo=DrvCode)
    where Khat2=@taxiCode  
     and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))
	 and isnull(DrvCar.IsActive,1)=1

   Return @Result  -- 1 man      2 woman

end


