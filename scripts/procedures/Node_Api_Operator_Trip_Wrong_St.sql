Create proc [dbo].[Node_Api_Operator_Trip_Wrong_St]
(@tripCode int,
@suggestStCode int,
@opCode int
)
AS
BEGIN
	declare @count int = 0
	select @count = count(*) from tblWrongStReport where tripCode = @tripCode-- and driverCode = @driverCode

	declare @isStCorrect tinyint = 0
	select top 1 @isStCorrect = isnull(isStCorrect,0) from ContactsTemp
	left outer join Moshtarek on moshId = moshCode
	where contId = @tripCode

	if(@isStCorrect<2 and (@count=0 and @isStCorrect=0))
	begin
		if(@count=0)
		begin
			insert into tblWrongStReport (tripCode,driverCode,smartCode,suggestStCode,saveDate) values (@tripCode,null,null,@suggestStCode,getDate())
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