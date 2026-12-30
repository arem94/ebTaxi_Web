Create proc [dbo].[Node_Api_Driver_Trip_Duration]
@tripCode int ,
@deviceTime numeric(18,0),
@deviceTimeZone float
AS
BEGIN
	declare @deviceTimeDiff1 int = ABS(dbo.Node_DateTime2Timestamp(getDate()) - 16200 - (@deviceTime/1000))
	declare @deviceTimeDiff2 int = ABS(dbo.Node_DateTime2Timestamp(getDate()) - 12600 - (@deviceTime/1000))
	declare @deviceTimeDiff int = ABS(dbo.Node_DateTime2Timestamp(getUtcDate()) - (@deviceTime/1000))

	declare @isDeviceTimeTrue tinyint = 0
	if(@deviceTimeDiff<100 or @deviceTimeDiff1 < 100 or @deviceTimeDiff2 < 100)
	begin
		set @isDeviceTimeTrue = 1
	end
		
	declare @pugTime datetime2(7)
	declare @sendTime datetime2(7)
	
	select 
	@pugTime = dbo.Node_2Datetime(pugDate,pugTime) ,
	@sendTime = dbo.Node_2Datetime(SendDate,SendTime) 
	from  ContactsTemp where contid = @tripCode

	declare @timeDiff int
	set @timeDiff = datediff(minute,@sendTime,isnull(@pugTime,getDate()))

	if(@timeDiff>5)
	begin
		set @pugTime = dateadd(minute,5,@sendTime)
	end

	declare @allowFinishTripAfterMin int = 0 
	declare @tripDurationServerMin int
	select 
	@allowFinishTripAfterMin = isnull(allowFinishTripAfterMin,0)   -- do driver can change price
	from savabet

	select 	@tripDurationServerMin = datediff(MINUTE ,dbo.Node_2Datetime(contDate,isnull(sendTime,conttime)),getDate())
	from Contacts  where contid = @tripCode


	select top 1 @allowFinishTripAfterMin = (duration*0.7/60) - 4 from  tblTripPath where tripCode= @tripCode
	and @allowFinishTripAfterMin > 0 and duration > 0
	and isArchive is null
	order by id desc

	set @timeDiff = datediff(SECOND,@pugTime,getDate())
	if(@isDeviceTimeTrue=1)
	begin
		if(@tripDurationServerMin>@allowFinishTripAfterMin)
		begin
			select @timeDiff as tripDurationSec,@isDeviceTimeTrue as status,'آیا از اتمام این سفر اطمینان دارد؟' as msg
		end
		else
		begin
			select 0 as status,concat('همکار گرامی با توجه به مدت سفر شما امکان پایان سفر پس از ',@allowFinishTripAfterMin-@tripDurationServerMin,' دقیقه میسر میباشد') as msg
		end
	end
	else
		select @timeDiff as tripDurationSec,@isDeviceTimeTrue as status,'ساعت دستگاه شما صحیح نمیباشد' as msg

END
