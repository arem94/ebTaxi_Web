Create proc [dbo].[Node_Api_Customer_Favorite_Update]
@userCode int,
@phoneNumber varchar(11),
@title varchar(20),
@exactAddress varchar(500),
@addressCode int


AS
BEGIN

	
UPDATE [dbo].[tblFavoriteAddress]
   SET 
      [exactAddress] = @exactAddress
      ,[title] = @title
 WHERE id = @addressCode

END


