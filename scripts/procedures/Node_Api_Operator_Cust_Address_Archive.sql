Create proc [dbo].[Node_Api_Operator_Cust_Address_Archive]
(@opCode int,@caId int)
as
begin

	update tblCustAddresses set isArchive = 1  where caId = @caId
	select 1 as status,'با موفقیت بایگانی شد' as msg
end