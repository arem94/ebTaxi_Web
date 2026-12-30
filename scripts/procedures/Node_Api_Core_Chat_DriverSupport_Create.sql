Create procedure [dbo].[Node_Api_Core_Chat_DriverSupport_Create]
@userCode int,
@driverCode int,
@companyCode int,
@smartCode int = null,
@lineCode int = null
AS
BEGIN
	declare @rCode uniqueidentifier

	declare @rId int = null
	select @rId = rId from tblChatRoom 
	where roomType = 1 
	and	refrenceCode = @driverCode
	
	if isnull(@rId,-1) = -1
	begin
		set @rCode = newId()
		insert into tblChatRoom (rName,createDate,refrenceCode,rCode,roomType,companyCode) values 
		(@driverCode,getDate(),@driverCode,@rCode,1,@companyCode)
		set @rId = @@IDENTITY

		insert into tblChatMember (mCode,mName,rId,pChanel,companyCode,smartCode,lineCode,driverCode) values 
		(@userCode,'پشتیبان',@rId,'panel',@companyCode,null,null,null)
		
		insert into tblChatMember (mCode,mName,rId,pChanel,companyCode,smartCode,lineCode,driverCode) values 
		(@driverCode,concat('راننده ',@driverCode),@rId,'driver',@companyCode,@smartCode,@lineCode,@driverCode)
	end
	else
	begin
		select @rCode = rCode from tblChatRoom where rId = @rId
	end
	return @rId

end

