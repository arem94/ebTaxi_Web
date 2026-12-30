Create proc [dbo].[Node_Api_Panel_Group_Member_Insert]
@groupCode int,
@userCode int,
@reqUserCode int

as
begin
	declare @count int = 0
	select @count=count(*) from  tblUserGroup where userCode= @userCode and groupCode = @groupCode
	if(isnull(@userCode,0)<>0 and isnull(@groupCode,0) <> 0 and @count=0)
	begin
		insert into tblUserGroup (userCode,groupCode) values (@userCode, @groupCode) 
	end
end