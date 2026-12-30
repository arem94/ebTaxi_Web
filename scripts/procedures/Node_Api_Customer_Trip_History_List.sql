Create  proc [dbo].[Node_Api_Customer_Trip_History_List]
@phoneNumber varchar(11),
@userCode int,
@offset int = 0,
@tripType int =0,
@category int =0
AS
BEGIN

   select 
   isnull(dbo.AddSeperator(cast(isnull(Mabser/10,0)as numeric(18,0))),'') + ' تومان' as priceDesc,
   cast(isnull(MabSer/10,0) as numeric(18,0)) as price,
   isnull(dbo.AddSeperator(cast(isnull(Mabser/10,0) as numeric(18,0))),'') + ' تومان' as priceStr,
   isnull(maghsad2,'') as destAddress2,
   isnull(contacts.maghsad,'') as destAddress1,
   isnull(moshAddr,'') as originAddress,
   isnull(contTime,'') contTime,
   isnull(contDate,'') contDate,
   uuid as uuid,
   dbo.GetTripStatus(contacts.ContId) as tripStatus,
   dbo.GetTripStatusStr(contacts.ContId) as tripStatusStr,
   contId as tripCode,
   ContTime as reqTime,
   ContDate as reqDate,
   isnull(contacts.payType,0) as payType,  
   (case when isnull(contacts.payType,0)=1 then 'اعتباری' else 'نقدی' end ) as       payTypeName  ,
   COUNT(*) OVER () AS totalCount
   from contacts 
   left outer join Moshtarek on (moshid=MoshCode)
   left outer join Drivers on (ParNo=HoshCode)
   left outer join Khodro on (Khodro.Id=KhodroCode)
   left outer join CarType on (TCode=CType)

   where  Contacts.UserId=0 and EshCode=@userCode and
   taxicode is not null and
   Finished=1 and
   (Contacts.[status]=1 or Contacts.[status]=6)
   order by ContId desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end

