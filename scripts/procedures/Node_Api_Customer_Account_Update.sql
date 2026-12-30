Create  proc [dbo].[Node_Api_Customer_Account_Update]
 @userCode int
,@phoneNumber varchar(11)
,@name varchar(100)
,@mail varchar(150)


AS
BEGIN
	update Eshterakat set 
	 EshName=@name
	,email=@mail
	 where EshId=@userCode
END

