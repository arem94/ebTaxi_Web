Create PROC [dbo].[Node_Api_Core_Driver_Balance] @driverCode int,@carCode int
AS
BEGIN

	if(@carCode is null)
		set @carCode = dbo.Node_DriverCode2CarCode(@driverCode)
	declare @balance numeric(18,2) = null

	select @balance = balance from tblDriverBalance
	where carCode = @carCode and driverCode = @driverCode
	and datediff(minute, lastUpdateTime,getDate()) < 10

	if(@balance is null)
	begin
		set @balance = dbo.GetDriverCreditPrice(@driverCode,@carCode)
		
		declare @findRecordId int = -1
		select @findRecordId = bId from tblDriverBalance
		where carCode = @carCode and driverCode = @driverCode
		
		if(@findRecordId=-1)
		begin
			insert into tblDriverBalance (driverCode,carCode,balance,lastUpdateTime) values (@driverCode,@carCode,@balance,getDate())
		end
		else
		begin
			update tblDriverBalance set balance = @balance,lastUpdateTime = getDate() where bId = @findRecordId
		end


	end
	
	Return isnull(floor(@balance),0)
END