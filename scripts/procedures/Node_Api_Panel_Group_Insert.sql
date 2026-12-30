
Create proc [dbo].[Node_Api_Panel_Group_Insert]
@groupName varchar(200),
@gId int =null,
@accessLevel varchar(2000),
@companyCode int
as
begin
	if(isnull(@gId,0) = 0)
	begin
		insert into tblGroups (groupName,accessLevel,companyCode) values (@groupName,@accessLevel,@companyCode)
	end
	else
	begin
		update tblGroups set 
			groupName = @groupName,
			accessLevel= @accessLevel,
			companyCode  = @companyCode
		where gId = @gId 
	end
	
end





