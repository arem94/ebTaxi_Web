
Create proc [dbo].[Node_Api_Voip_DriverMobile2GuestMobile]
@driverMobile varchar(11)
AS
BEGIN

set @driverMobile = dbo.Node_NormalizePhone(@driverMobile)
	declare @gustMobile varchar(11) = ''
  select  top 1 @gustMobile = (case when len(MoshZone)>5 then MoshZone else MoshTel end )
  from ContactsTemp
  left outer join Moshtarek on (moshid=MoshCode)
   where taxicode=dbo.Node_DriverMobile2DriverCode(@driverMobile)
   and  isnull(Finished,0)=0  
   and isnull(ContactsTemp.Presence,0) = 0
   and taxiCode > 0
   and status <> 6
   order by  ContId desc
   select dbo.Node_NormalizePhone(@gustMobile) as mobile
end  