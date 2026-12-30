Create proc [dbo].[Node_Api_Customer_Trip_Active_List]
  @phoneNumber varchar(11),
  @userCode int,
  @tripType int =0,
  @category int =0
AS
BEGIN
  select
    isnull(dbo.AddSeperator(cast(isnull(Mabdef/10,0)as numeric(18,0))),'') + ' تومان' as priceDesc,
    cast(isnull(Mabdef/10,0) as numeric(18,0)) as price,
    isnull(dbo.AddSeperator(cast(isnull(Mabdef/10,0) as numeric(18,0))),'') + ' تومان' as priceStr,

    isnull(maghsad2,'') as destAddress2,
    isnull(contacts.maghsad,'') as destAddress1,
    isnull(moshAddr,'') as originAddress,
    isnull(contTime,'') contTime,
    isnull(contDate,'') contDate,
    contId as tripCode,
    uuid as uuid,
    dbo.GetTripStatus(contacts.ContId) as tripStatus,
    dbo.GetTripStatusStr(contacts.ContId) as tripStatusStr,
    isnull(contTime,'') as reqTime,
    isnull(contDate,'') as reqDate,
    isnull(contacts.payType,0) as payType,
    (case when isnull(contacts.payType,0)=1 then 'اعتباری' else 'نقدی' end ) as       payTypeName

  from contacts
    left outer join Moshtarek on (moshid=MoshCode)
    left outer join Drivers on (ParNo=HoshCode)
    left outer join Khodro on (Khodro.Id=KhodroCode)
    left outer join CarType on (TCode=CType)
  where  
   EshCode=@userCode and
    isnull(Finished,0)=0
    and isnull(Status,0)<>6
  order by  ContId desc

end     
 

