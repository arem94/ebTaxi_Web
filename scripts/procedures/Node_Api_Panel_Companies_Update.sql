Create proc [dbo].[Node_Api_Panel_Companies_update]
@userCode int,
@companyCode int,
@coCode int,
@coName varchar(100),
@managerName varchar(50),
@managerFamily varchar(50),
@managerMobile varchar(11),
@address varchar(500),
@zipCode varchar(20),
@telNo varchar(11),
@faxNo nchar(10),
@email varchar(500),
@registerNo varchar(50),
@economyNo varchar(50),
@nationalCode varchar(20),
@isLegalPerson bit,
@archiveTime datetime2(7) = null
as
begin

	UPDATE [dbo].[Company]
	   SET [Coname] = @coName
	      ,[managerName] = @managerName
	      ,[managerFamily] = @managerFamily
	      ,[managerMobile] = @managerMobile
	      ,[address] = @address
	      ,[zipCode] = @zipCode
	      ,[telNo] = @telNo
	      ,[faxNo] = @faxNo
	      ,[email] = @email
	      ,[registerNo] = @registerNo
	      ,[economyNo] = @economyNo
	      ,[nationalCode] = @nationalCode
	      ,[isLegalPerson] = @isLegalPerson
	 WHERE CoId = @coCode
	


end
