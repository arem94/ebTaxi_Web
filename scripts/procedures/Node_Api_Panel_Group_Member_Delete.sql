Create  proc [dbo].[Node_Api_Panel_Group_Member_Delete]
@groupCode int,
@userCode int,
@reqUserCode int
as
begin
	delete from tblUserGroup 
	where userCode= @userCode and groupCode = @groupCode
end

