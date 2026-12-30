begin transaction
		
	--بررسی قفل بودن مشترک
	
	declare @custLockStatus int
	declare @status int = 1
	declare @msg varchar(500) = ''
	declare @tel varchar(15)
	declare @mobile varchar(15)
	select @tel = callTel,@mobile = mobile from  tblCustomer where custId = @custCode
	select @custLockStatus= case when count(MLId)>0 then 1 else 0 end
	from MoshLock where (MoshTel=@tel or MoshTel=@mobile) and isnull(IsArc,0)=0
	if(@custLockStatus=1)
	begin
		set @status = 0
		set @msg = 'مشترک قفل میباشد'
	end
	select @status as status,@msg as msg
commit transaction;