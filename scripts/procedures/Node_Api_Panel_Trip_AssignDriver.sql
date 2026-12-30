Create proc [dbo].[Node_Api_Panel_Trip_AssignDriver]
@driverCode int,
@tripCode int,
@userCode int = 0
as
begin

		if isnull(@driverCode,0)<>0
		begin

			update Contacts set UserChId = isnull(@userCode,0) where contId = @tripCode

			select 
			1 as [status],
			@driverCode as driverCode,
			[dbo].[Node_DriverCode2SmartCode](@driverCode) as smartCode,
			[dbo].[Node_DriverCode2CarCode](@driverCode) as carCode,
			0 as nationalCode,
			@tripCode as tripCode,
			voipId,
			dbo.Node_DriverCode2CarMobile(@driverCode) as drvMobile
			from Contacts where contid = @tripCode

			declare @mesDirect varchar(max)             
			select @mesDirect=dbo.Node_GetPushMessage(@tripcode,0,0,0,'D') 
			exec Node_Api_Core_Driver_Message_Send @drivercode,@mesDirect,400
		
			if(@userCode>0)
				insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
				values (@tripCode,@userCode, getDate(),4)

			insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,Taxicode)
				values(@driverCode,
					null,
					3,
					'8^يک سرويس براي شما ارسال گرديد لطفا جهت مشاهده به بخش مديريت سفر مراجعه نمائيد',
					dbo.GetServerDate(),
					dbo.getServerTime(),
					null,
					@driverCode)

		end
		else
		begin
			select 0 as [status],'کد در خط وارد نشده است' as msg
		end

end


