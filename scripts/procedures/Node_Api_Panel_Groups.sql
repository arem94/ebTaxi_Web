Create proc [dbo].[Node_Api_Panel_Groups]
@companyCode int,@userCode int
as
begin
	select gId,groupName,accessLevel,companyCode from tblGroups
	where dbo.Node_IsMemberOfCompany(@userCode,companyCode)=1
	or not exists (select 1 from ManageTaxi.dbo.users)
end
