Create proc [dbo].[Node_Api_Panel_Group_Delete]
@groupCode int 
as
begin
	delete from tblUserGroup where groupCode = @groupCode
	delete from tblGroups where gId = @groupCode
end
