Create  procedure [dbo].[Node_Api_Core_Chat_DriverPassenger_Create]
@userCode int,
@driverCode int,
@companyCode int,
@smartCode int = null,
@lineCode int = null,
@tripCode int
AS
BEGIN
	declare @rCode uniqueidentifier

	declare @rId int = null
	select @rId = rId from tblChatRoom
	where refrenceCode = @tripCode
	
	
	if isnull(@rId,-1) = -1
	begin
		set @rCode = newId()
		select @rCode = uuid from Contacts where contId = @tripCode
		if(@rCode is null)
		begin
			set @rCode = newId()
			update Contacts set uuid = @rCode where contId = @tripCode 
		end


		insert into tblChatRoom (rName,createDate,refrenceCode,rCode,roomType,companyCode) values 
		(@tripCode,getDate(),@tripCode,@rCode,0,@companyCode)
		set @rId = @@IDENTITY

		insert into tblChatMember (mCode,mName,rId,pChanel,companyCode,smartCode,lineCode,driverCode) values 
		(@userCode,'مسافر',@rId,'customer',@companyCode,null,null,null)
		
		insert into tblChatMember (mCode,mName,rId,pChanel,companyCode,smartCode,lineCode,driverCode) values 
		(@driverCode,'راننده ',@rId,'driver',@companyCode,@smartCode,@lineCode,@driverCode)
	end
	else
	begin
		select @rCode = rCode from tblChatRoom where rId = @rId
	end
	return @rId

end

