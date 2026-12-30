Create proc [dbo].[Node_Api_Customer_Recent_View]
@userCode int,
@phoneNumber varchar(11)
AS
BEGIN
	select distinct oAddress as address,oLat as lat,oLng as lng  from tblTripRequestTemp where @userCode = userCode
END




