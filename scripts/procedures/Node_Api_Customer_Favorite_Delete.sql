Create proc [dbo].[Node_Api_Customer_Favorite_Delete]
@userCode int,
@phoneNumber varchar(11),
@addressCode int

AS
BEGIN
	delete from tblFavoriteAddress where id = @addressCode
END




