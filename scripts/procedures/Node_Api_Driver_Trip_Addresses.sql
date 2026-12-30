Create proc [dbo].[Node_Api_Driver_Trip_Addresses]
@tripCode int
as
begin
	declare @count int = 0
	select @count = count(*) from tblTripAddresses 
	where tripCode = @tripCode

	if(@count>0)
	begin
		select top 100 orderRow as radius,fullAddress as [address],lat,lng from tblTripAddresses 
		left outer join tblCustAddresses on caId = custAddressCode
		where tripCode = @tripCode
		and isnull(tblTripAddresses.isArchive,0) = 0
		order by orderRow 
	end
	else
	begin
		select 1 as radius,MoshAddr as [address],fromLat lat,FromLon lng from Contacts 
		left outer join Moshtarek on moshCode= moshId where contid = @tripCode
		union all 
		select 2 as radius,maghsad as [address] ,toLat lat,toLon lng from Contacts 
		where contid = @tripCode
	end


end
