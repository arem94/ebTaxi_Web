Create proc [dbo].[Node_Api_Driver_Trip_Wrong_St]
(@tripCode int,
@driverCode int,
@smartCode int,
@carCode int,
@suggestStCode int
)
AS
BEGIN
	declare @count int = 0
	select @count = count(*) from tblWrongStReport where tripCode = @tripCode-- and driverCode = @driverCode
	
	declare @tripCallTime char(8)
	declare @last5Min char(8) = dbo.Node_2Time(dateadd(minute,-5,getDate()))

	declare @isStCorrect tinyint = 0
	select top 1 @isStCorrect = isnull(isStCorrect,0),@tripCallTime = contTime from ContactsTemp
	left outer join Moshtarek on moshId = moshCode
	where contId = @tripCode

	if(@tripCallTime > @last5Min)
	begin
		if(@isStCorrect<2 and (@count=0 and @isStCorrect=0))
		begin
			if(@count=0)
			begin
				declare @wrongStId int 
				select @wrongStId = id from  CancelType where wrongSt = 1
				update Contacts set cancelTypeDrv = @wrongStId where contid = @tripCode 
				insert into tblSupportRequest (reqTime,driverCode,carCode,smartCode,tripCode) values (getDate(),@driverCode,@carCode,@smartCode,@tripCode)
				insert into tblWrongStReport (tripCode,driverCode,smartCode,suggestStCode,saveDate) values (@tripCode,@driverCode,@smartCode,@suggestStCode,getDate())
				select 1 as status,'با موفقیت ثبت شد' as msg
			end
			else
			begin
				select 0 as status,' قبلا برای اصلاح این ایستگاه درخواست داده شده است' as msg
			end
		end
		else
		begin
			select 0 as status,'کد این ایستگاه ویرایش و تثبیت شده است' as msg
		end
	end
	else
	begin
		select 0 as status,'زمان درخواست ثبت ویرایش گذشته است' as msg
	end
 end     