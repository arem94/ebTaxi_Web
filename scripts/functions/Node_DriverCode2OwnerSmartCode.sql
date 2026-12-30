Create FUNCTION [dbo].[Node_DriverCode2OwnerSmartCode](@driverCode int)
RETURNS int  AS  
BEGIN 

 	declare @smartCode int 
	declare @carCode int 

	set @carCode = dbo.Node_DriverCode2CarCode(@driverCode) 

	select top 1 @smartCode=DrvCode from khodro 
	left outer join DrvCar on(Carcode=Id)
	where khodro.id=@CarCode
	and isnull(DrvCar.IsActive,1)=1
	and DrvCar.Type=1  
	order by  drvCarAutoId desc

    Return  isnull(@smartCode,0) 
END
