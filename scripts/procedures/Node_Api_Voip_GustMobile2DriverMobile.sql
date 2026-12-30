Create proc [dbo].[Node_Api_Voip_GustMobile2DriverMobile]
@guestMobile varchar(11),
@limited int = 0
AS
BEGIN
  declare @drvMobile varchar(11) = ''
  declare @taxiCode int = ''
  set @guestMobile = dbo.Node_NormalizePhone(@guestMobile)

  select  top 1 @taxiCode = ContactsTemp.taxiCode--(case when dbo.DiffMin(SendTime, convert(char(8),CONVERT(time,GETDATE())) ) <=@limited then  mobile else '0' end)
    from ContactsTemp
  left outer join drivers on(parno=ContactsTemp.hoshCode)
  left outer join Moshtarek on (moshid=MoshCode)
  where dbo.Node_NormalizePhone(moshtel)=@guestMobile and isnull(Finished,0)=0  
  and SendDate=dbo.FN_MiladiToShamsi(GETDATE())
   order by  ContId desc


   select @drvMobile = dbo.Node_GetDriverPhoneNumber(@taxiCode)
   select dbo.Node_NormalizePhone(@drvMobile) as mobile
end     

