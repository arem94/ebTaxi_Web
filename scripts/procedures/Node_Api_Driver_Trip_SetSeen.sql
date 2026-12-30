Create proc [dbo].[Node_Api_Driver_Trip_SetSeen](@driverCode int,@tripCode int) 
as
begin
  declare @status int
  set @status=0
  update Contacts set offAlarm=1,seenTime = dbo.Node_2time(getDate()) where ContId=@tripCode
  set @status=1

  select dbo.Node_NormalizePhone( moshTel)  as passengerPhone, 1 as callPassengerNotify from  ContactsTemp left outer join Moshtarek on moshCode = moshId  where contId = @tripCode
  return @status

end