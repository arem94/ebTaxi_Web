Create proc [dbo].[Node_Api_Panel_Group_Members]
@groupCode int
as
begin
	select user04 as firstName,user01 as userCode,groupCode from  tblUserGroup
	left outer join ManageTaxi.dbo.Users on userCode = user01
	where groupCode = @groupCode
end
