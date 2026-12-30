Create FUNCTION [dbo].[Node_TripDuplicateDescription](
@tripCode int
)
RETURNS Varchar(500)
AS
BEGIN

	declare @mobile varchar(15)
	declare @tripSaveTime datetime2(7)
	declare @drvCode int = null
	declare @drvMobile varchar(15)
	declare @desc varchar(500) = ''

	select @mobile = mobile,@tripSaveTime = dbo.Node_2DateTime(ContDate,contTime) from contactsTemp where contid = @tripCode and status = 1 and sharh not like '%همزمان%'

	if(len(@mobile)>= 10)
	begin
		select  @drvCode = taxiCode from (
		select
		contid,taxiCode,datediff(minute, dbo.Node_2DateTime(ContDate,contTime),@tripSaveTime) as diff
		from ContactsTemp
		where mobile = @mobile 
			and contId <> @tripCode
			and status = 1) as a
		where diff <17
		and diff >= 0

		set @drvMobile = dbo.Node_DriverCode2CarMobile(@drvCode)

		if(@drvCode is not null)
		begin
			set	@desc = concat('تاکسیران گرامی، این سفر طی 15 دقیقه اخیر مجدداً ثبت شده و در حال حاضر توسط تاکسیران با کد ',@drvCode,' ( شماره همراه: ',@drvMobile,') در حال انجام است و ممکن است مهمان سفر دیگری درخواست داشته باشد. لطفاً پیش از اعزام، جهت جلوگیری از انجام سفر تکراری، از طریق تماس با مهمان وضعیت سفر را با مهمان هماهنگ نمایید.')

		end
	end
	return @desc

END