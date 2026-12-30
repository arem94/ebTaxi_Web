Create procedure [dbo].[Node_Api_Customer_MyCity_RegUser] (
@mobile VarChar(100),
@firstName varchar(100),
@lastName varchar(100),
@gender varchar(100),
@nationalCode varchar(100),
@birth varchar(100)
)
as
begin
	declare @GUID nvarchar(50) = newId()
	declare @pwaAddress nvarchar(500)
	select @pwaAddress=pwaAddress from Savabet
	INSERT INTO [dbo].[regFromMyCity]
           ([GUID]
           ,[phoneNumber]
           ,[fullName]
	    ,firstName
	    ,lastName
           ,[gender]
           ,[birthDate]
           ,[nationalCode])
    VALUES
           (@GUID
           ,@mobile
           ,@firstName + @lastName
	    ,@firstName
 	    ,@lastName
           ,@gender
           ,@birth
           ,@nationalCode)
	select @pwaAddress+'/verify?guid='+@GUID as link
end



