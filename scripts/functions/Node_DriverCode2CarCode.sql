Create FUNCTION [dbo].[Node_DriverCode2CarCode] (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @carCode int 

    select  @carCode = carCode from tblActiveDriver where driverCode = @driverCode and isActive = 1
	if(isnull(@carCode,0)=0)
	begin
		select top 1  @carCode =  isnull (carid,0) 
		from carkhat 
		where Khat2=@driverCode  
		--and KhatId=dbo.getBisimLine()  
		and exists (select 1 from DrvCar where carCode = carId and Todate is null) 
		order by isnull(ToDate,'1999/01/01') desc
	end
    Return isnull(@carCode,0) 

END
