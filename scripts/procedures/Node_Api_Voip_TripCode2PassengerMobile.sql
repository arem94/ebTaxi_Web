Create proc [dbo].[Node_Api_Voip_TripCode2PassengerMobile]
@tripCode int
as
begin
	select 
	rtrim(ltrim('0'+isnull(Moshtarek.MoshZone,MoshTel))) as mobile
	from  Contacts 
	left outer join Moshtarek on moshCode= MoshId 
	where contId  = @tripCode
end
