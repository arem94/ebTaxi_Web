Create proc [dbo].[Node_Api_Panel_Companies_View]
@userCode int ,
@companyCode int
as
begin
	select
	   coId as coCode
      ,coName
      ,[managerName]
      ,[managerFamily]
      ,[managerMobile]
      ,[address]
      ,[zipCode]
      ,[telNo]
      ,[faxNo]
      ,[email]
      ,[registerNo]
      ,[economyNo]
      ,[nationalCode]
      ,[isLegalPerson]
	  from Company
	  where (archiveTime>=GETDATE() or  archiveTime is null)
	  and dbo.Node_IsMemberOfCompany(@userCode,coId)=1

end