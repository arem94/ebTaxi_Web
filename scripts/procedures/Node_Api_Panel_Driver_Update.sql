Create proc [dbo].[Node_Api_Panel_Driver_Update]
@firstName nvarchar(50),
@lastName nvarchar(50),
@natCode nvarchar(10),
@smartCode int,
@fatherName  nvarchar(50),
@birthDate datetime2(7),
@birthCert nvarchar(10),
@birthPlace nvarchar(50),
@education int,
@mobile nvarchar(15),
@tel nvarchar(30),
@gender SmallInt,
@married tinyint,
@addr nvarchar(150),
@zipCode nvarchar(10),
@bankName nvarchar(20),
@bankAccNum nvarchar(20),
@bankIBAN nvarchar(30),
@bankCard nvarchar(30),
@dlNum varchar(20),
@dlPlace varchar(30),
@dlIssue char(10),
@dlDuration tinyint,
@RFID varchar(20) 

as
begin

		update [dbo].[Drivers] set 
            [ParNo]=@smartCode
           ,[NatCode]=@natCode
           ,[Name]=@firstName
           ,[Family]=@lastName
           ,[Father]=@fatherName
           ,[ShNo]=@birthCert
           ,[BDate]=dbo.Node_2ShamsiDate(@birthDate)
           ,[BPlace]=@birthPlace
           ,[Mobile]=@mobile
           ,[Addr]=@addr
           ,[Tel]=@tel
           ,[Zipcode]=@zipCode
           ,[Tahsil]=@education
           ,[Jensiat]=@gender
           ,[Married]=@married
           ,[GovYear]=@dlDuration
           ,[GovNo]=@dlNum
           ,[GovPlace]=@dlPlace
           ,[GovDate]=@dlIssue
           ,[Bank]=@bankName
           ,[HesabNo]=@bankAccNum
           ,[HesabKart]=@bankCard
           ,[sheba]=@bankIBAN
           ,[RFID]=@RFID
     where parNo = @smartCode
           
       
end