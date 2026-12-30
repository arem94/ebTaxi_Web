
Create procedure [dbo].[Node_Api_Customer_ComplaintTypes]
@tripUUID UniqueIdentifier ,
@phoneNumber varchar(11),
@userCode int
as
BEGIN

  select sheKtypeId as code ,ShektypeSharh as [desc] from  ShekTypes  
END

