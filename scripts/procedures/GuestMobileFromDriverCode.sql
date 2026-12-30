Create proc [dbo].[GuestMobileFromDriverCode]
@taxiCode int
AS
BEGIN
  select  top 1 (case when len(MoshZone)>5 then MoshZone else MoshTel end )  as moshtel
  from ContactsTemp
--  left outer join CarKhat on(Khat2=ContactsTemp.taxicode)
--  left outer join Khodro on(Id=CarId)
  left outer join Moshtarek on (moshid=MoshCode)
  where (taxicode=@taxiCode or taxicode=@taxiCode-40000) 
  and  isnull(Finished,0)=0  
  and isnull(ContactsTemp.Presence,0) = 0
  order by  ContId desc
end     


