Create proc [dbo].[Node_Api_Operator_Cust_Address_List]
(@telNo varchar(15),@opCode int,@addressType int)
as
begin

	declare @normalizedPhone varchar(15) = dbo.Node_NormalizePhone(@telNo)
	declare @custCode int = 0
	select top 1 @custCode = custId from  tblCustomer  where callTel = @normalizedPhone

	SELECT
		fullAddress as title,areaName as neighbourhood,lat,lng,caId  ,cnt
	FROM tblCustAddresses a
	left outer join (select custAddressCode as caCode,count(*) as cnt from  tblTripAddresses group by custAddressCode) t2 on caId = caCode
	WHERE 
	custCode = @custCode
	and isnull(isArchive,0) = 0

	order by cnt desc
end