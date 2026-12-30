
Create proc [dbo].[Node_Api_Panel_Companies_Add]
@companyCode int,
@coCode int = null,
@userCode int,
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
@isLegalPerson bit
as
begin
	declare @maxId int 
	select @maxId = max(Coid) from  Company
	INSERT INTO [dbo].Company
           ([coName]
		   ,[Coid]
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
		   ,[saveTime]
		   )
     VALUES
           (@coName
		   ,isnull(@coCode , @maxId+1)
           ,@managerName
           ,@managerFamily
           ,@managerMobile
           ,@address
           ,@zipCode
           ,@telNo
           ,@faxNo
           ,@email
           ,@registerNo
           ,@economyNo
           ,@nationalCode
           ,@isLegalPerson
		   ,getDate()
		   )
end

