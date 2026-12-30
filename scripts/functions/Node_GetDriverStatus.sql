Create function [dbo].[Node_GetDriverStatus](@driverCode int)
returns int
as begin 
	declare @driverStation int = dbo.Node_GetDriverStation(@driverCode)
	declare @isOnline int =	dbo.Node_isDriverOnline(@driverCode)
	declare @isInTrip int = dbo.Node_isDriverInTrip(@driverCode)
	declare @status int = 0
	if(@isOnline=0)
	begin
		set @status = 0
		--set @statusStr = 'غیر فعال'
	end
	else
	begin
		if(@driverStation=0)
		begin
			set @status = 1
			--set @statusStr = 'فعال'
		end
		else
		begin
			set @status = 2
			--set @statusStr = concat('ثبت در ایستگاه ' ,@driverStation)
		end

		if(@isInTrip<>0)
		begin
			set @status = 3
			--set @statusStr = 'در حال سفر'
		end
	end
	return @status
end
