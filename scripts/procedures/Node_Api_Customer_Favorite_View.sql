Create proc [dbo].[Node_Api_Customer_Favorite_View]
@userCode int,
@phoneNumber varchar(11)
AS
BEGIN
	select id,lat,lng,address,exactAddress,title from tblFavoriteAddress where @userCode = userCode

END


