Create FUNCTION [dbo].[Node_CalcPrice_DurationBase]  (@tripCode int)
RETURNS int  AS  
BEGIN 

	declare @arrivedTime DateTime2(7)
	declare @PUGTime DateTime2(7)
	declare @startTime DateTime2(7)
	declare @endTime char(8)
	declare @finishedTime DateTime2(7)
	

	declare @startStCode int
	declare @driverCode int
	select 
		@driverCode =taxiCode,
		@PUGTime = dbo.Node_2DateTime(PugDate,PUGTime),
		@arrivedTime = arrivedTime,
		@finishedTime =dbo.Node_2DateTime(Finishdate,FinishTime),
		@startStCode = stCode
	from Contacts where contid = @tripCode

	declare @carClass int = dbo.Node_GetDriverCarClass(@driverCode)
	declare @carType int = dbo.Node_GetDriverCarType(@driverCode)
	declare @carDegree int 
	select @carDegree = degree from  carType where Tcode = @carType
	declare @lineCode int =dbo.Node_DriverCode2LineCode(@driverCode)
	declare @companyCode int = 1

	declare @incomePrice int
	declare @pricePerMin int
	declare @tariffCode int 

	select @pricePerMin = (pricePerKm+pricePerStoppingMin+pricePerMovingMin)/3,@incomePrice = incomePrice,
	@tariffCode = tid 
	from tblTariff
	where (classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0) or (isnull(@carClass,0)) = 0)
	and (degree=(isnull(@carDegree,0)) or (isnull(degree,0)=0))
	and (lineCode=isnull(@lineCode,0) or isnull(@lineCode,0)=0)
	and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
	and ((@startStCode>=fromSt)and(@startStCode<=toSt) or @startStCode = 0)
 	and (endTime > GETDATE() or endTime is null)
	and (startTime < GETDATE())
	and (archiveTime is null or archiveTime > getDate());
		

	if( DATEDIFF(minute,@arrivedTime,@PUGTime)>5 or @PUGTime is null )
	begin
		set @startTime = DATEADD(minute,5,@arrivedTime)
	end
	else
	begin
		set @startTime = @PUGTime
	end
	
	declare @duration int = 0
	set @duration = DATEDIFF(MINUTE,@startTime,isnull(@finishedTime,getDate()))

	if(@duration = 0)
		set @duration = 1
	declare @price int = (@duration * @pricePerMin) + @incomePrice
	
	set @price = [dbo].[Node_AddNightPercent2Price](@price,@startTime ,getDate())

	select @price = price from tblTariffRules 
	where tId = @tariffCode
	and priceType = 5
	and price > @price
	and dbo.Node_CalcPrice_V5_PersentInRange(fromValue,toValue,@startTime,@duration*60) > 0 

	
	return @price
END
	
