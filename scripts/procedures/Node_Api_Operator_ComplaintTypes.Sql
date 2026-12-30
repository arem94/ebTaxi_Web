Create procedure [dbo].[Node_Api_Operator_ComplaintTypes]
@tripCode int ,
@opCode int
as
BEGIN
  select sheKtypeId as code ,ShektypeSharh as [desc] from  ShekTypes  
END

