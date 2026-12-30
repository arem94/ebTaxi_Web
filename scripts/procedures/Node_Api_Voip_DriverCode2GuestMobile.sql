Create proc [dbo].[Node_Api_Voip_DriverCode2GuestMobile]
@driverCode int
AS
BEGIN
  select  top 1 (case when len(MoshZone)>5 then MoshZone else MoshTel end )  as guestMobile
  from ContactsTemp
--  left outer join CarKhat on(Khat2=ContactsTemp.taxicode)
--  left outer join Khodro on(Id=CarId)
  left outer join Moshtarek on (moshid=MoshCode)
  where (taxicode=@driverCode or taxicode=@driverCode-40000) 
  and  isnull(Finished,0)=0  
  and isnull(ContactsTemp.Presence,0) = 0
  order by  ContId desc
end     


