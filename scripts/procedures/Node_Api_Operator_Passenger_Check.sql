Create proc [dbo].[Node_Api_Operator_Passenger_Check]
@tel varchar(11),
@mobile varchar(11),
@custName varchar(50),
@force tinyint,
@formData varchar(max) = null,
@opCode int = 0
AS
BEGIN



	declare @status int = 1
	declare @msg varchar(100) = 'با موفقیت ثبت گردید'
	declare @telWithOutZero varchar(11)
	declare @mobileWithOutZero varchar(11)
	declare @custLockStatus int
	set @telWithOutZero = dbo.RemoveFirstZero(@tel)
	set @mobileWithOutZero = dbo.RemoveFirstZero(@mobile)

	set @tel = dbo.Node_NormalizePhone(@tel)
	set @mobile = dbo.Node_NormalizePhone(@mobile)


	if(len(@mobile)<10)
	begin
		set @status = 0
		set @msg = 'شماره همراه اشتباه است'
	end

	--بررسی قفل بودن مشترک
	select @custLockStatus= case when count(MLId)>0 then 1 else 0 end
	from MoshLock where (MoshTel=@tel or MoshTel=@mobile) and isnull(IsArc,0)=0

	if(@custLockStatus=1  and @force = 0)
	begin
		set @status = 0
		set @msg = 'مشترک قفل میباشد'
	end



	declare @tripCount Datetime2(0)
 
	select top 1 @tripCount = dbo.Node_2DateTime(ContDate ,ContTime) from  contacts left outer join moshtarek on(MoshId=MoshCode)
	where MoshTel=@telWithOutZero and ContDate = dbo.GetServerDate() 
	and isnull(status,0)<>6 
	order by contid desc
	
	if datediff(minute,@tripCount,getDate())<15 and @force = 0
	begin
		set @status=0
		set @msg='این فرم لحظاتی پیش ثبت شده است آیا از ثبت مجدد این فرم اطمینان دارید؟ در صورت ثبت سرویس تکراری مشمول 100 هزار تومان جریمه میشوید'
	end

	declare @voipId varchar(100)
	set  @voipId = JSON_VALUE(@formData, '$.voipId')
		
	declare @isDuplicate int = 0
	select top 1 @isDuplicate = 1 from ContactsTemp where voipId = @voipId order by contid desc

	if(@isDuplicate=1)
	begin
		set @status = 0 
		set @msg = 'رکورد تکراری است'
	end

	declare @checkId int
	if(@status = 1)
	begin
		insert into tblTripsLost (opCode,formData,checkTime) values (@opCode,@formData,getDate())
		set @checkId = @@IDENTITY
	end
	declare @waitingInsertResponse int = 1
	if(@opCode = 1)
	begin
		set @waitingInsertResponse = 1
	end
	select @status as status,@msg as msg,0 as custCode	,1 as forceInsert,@checkId checkId, @waitingInsertResponse as WIR
end