Create proc [dbo].[Node_Api_Driver_Leave]
@carCode int,
@driverCode int,
@smartCode int
AS
BEGIN
	declare @timeNow datetime2(7) = getDate()
	declare @30MinLater datetime2(7) = Dateadd(minute,30 ,@timeNow)

	declare @requestCount int = 0
	select @requestCount = count(*) from tblDriverLeave
	where driverCode = @driverCode 
	and smartCode = @smartCode
	and cast(startTime as date ) = cast(@timeNow as date)

	if(@requestCount<1)
	begin
		insert into tblDriverLeave (startTime,endTime,driverCode,smartCode,carCode) values (@timeNow,@30MinLater,@driverCode,@smartCode,@carCode)
		select 1 as status,'ثبت با موفقیت انجام پذیرفت' as msg
	end
	else
	begin 
		select 0 as status,'شما قادر به ثبت  مرخصی در این بازه نمیباشید' as msg
	end
END