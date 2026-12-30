Create  proc [dbo].[Node_Api_Panel_Trip_Direct_Call]
 @userCode int
,@tripCode int
AS
BEGIN

	declare @callTo varchar(11) 
	declare @oldUserCode int 
	select @callTo = MoshZone from Contacts
	left outer join Moshtarek on Contacts.MoshCode = Moshtarek.MoshId
	where contId = @tripCode

	select @callTo as callTo,@userCode as userCode

end

