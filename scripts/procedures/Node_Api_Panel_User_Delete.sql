Create proc [dbo].[Node_Api_Panel_User_Delete]
@uid int
as
begin

	delete from tblUserGroup where userCode = @uid
	delete from ManageTaxi.dbo.UserDoreh where UDor01 = @uid
	delete from ManageTaxi.dbo.UPParts where Uppa01 = @uid
	update ManageTaxi.dbo.UVPrograms set Uvpr03 = 0 where Uvpr01 = @uid
	delete from ManageTaxi.dbo.ActiveDoreh where actD02 = @uid
	delete from ManageTaxi.dbo.Users  where user01 = @uid
	
end
