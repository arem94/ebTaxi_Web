Create FUNCTION [dbo].[Node_DriverCode2SmartCode](@driverCode int)
RETURNS int  AS  
BEGIN 

 	declare @smartCode int 
	declare @carCode int 

	select @smartCode=smartCode  from tblActiveDriver where driverCode = @driverCode
	set @carCode = dbo.Node_DriverCode2CarCode(@driverCode) 

	if(isnull(@smartCode,0)=0)
	begin	
		select top 1 @smartCode=DrvCode from khodro 
		left outer join DrvCar on(Carcode=Id)
		where khodro.id=@CarCode
		and isnull(DrvCar.IsActive,1)=1
		and DrvCar.Type=1  
		order by  drvCarAutoId desc
	end

    Return  isnull(@smartCode,0) 
END
