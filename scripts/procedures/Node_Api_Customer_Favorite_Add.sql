Create proc [dbo].[Node_Api_Customer_Favorite_Add]
@userCode int,
@phoneNumber varchar(11),
@lat numeric(18,6),
@lng numeric(18,6),
@title varchar(20),
@address varchar(500),
@exactAddress varchar(500)

AS
BEGIN

	INSERT INTO [dbo].[tblFavoriteAddress]
           ([userCode]
           ,[lat]
           ,[lng]
           ,[address]
           ,[exactAddress]
           ,[title]
		   )
     VALUES
           (@userCode
           ,@lat
           ,@lng
           ,@address
           ,@exactAddress
           ,@title
			)

END






