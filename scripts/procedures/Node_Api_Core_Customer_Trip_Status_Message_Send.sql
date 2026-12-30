CREATE proc [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send]
@tripCode int =0
,@tripStatus int =0
AS
BEGIN
  declare @msgText varchar(MAX)
  declare @uuid uniqueidentifier
  declare @EshCode int

  Select @uuid = uuid, @EshCode = EshCode from Contacts where ContId = @tripCode;

  If @EshCode IS NOT NULL 
  BEGIN
	select @msgText = Concat('{"type":2,"result":{"uuid":"',@uuid,'","tripStatus":',@tripStatus,'}}');

	exec dbo.Node_Api_Core_Customer_Message_Send @ttl = 120 ,@msgText = @msgText ,@receiver=@EshCode;
  END
END