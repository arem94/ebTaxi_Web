
create proc [dbo].[APIDriverSetOffAlarm](@taxiCode int,@tripCode int) 
as
begin
  declare @status int
  set @status=0
  update Contacts set offAlarm=1 where ContId=@tripCode
  set @status=1

  select @status as status

end
