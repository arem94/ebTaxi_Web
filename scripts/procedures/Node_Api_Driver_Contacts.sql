
Create procedure [dbo].[Node_Api_Driver_Contacts]
 @driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
,@natCode char(10)
,@companyCode int = 0
AS
BEGIN
  select 
  isnull(contactName,'') as contactName
  ,isnull([desc],'') as [desc]
  ,isnull(number,'') as number
  ,isnull(referenceLink,'') as referenceLink
  ,isnull(isDynamicLink,0) as isDynamicLink
  from ContactList

 end     

	