Create proc [dbo].[Node_Api_Customer_Trip_Reserve_List]
@phoneNumber varchar(11),
@userCode int,
@tripType int =0, 
@category int=0
 AS
 BEGIN

   select  
   isnull(dbo.AddSeperator(cast(isnull(price/10,0)as numeric(18,0))),'') + ' تومان' as priceDesc,
   cast(isnull(price/10,0) as numeric(18,0)) as price,
   isnull(dbo.AddSeperator(cast(isnull(price/10,0) as numeric(18,0))),'') + ' تومان' as priceStr,

   isnull(d2Address,'') as destAddress2,
   isnull(d1Address,'') as destAddress1,
   isnull(oAddress,'') as originAddress,
   isnull(dbo.Node_2Time(reqTime),'') contTime,
   isnull(dbo.Node_2ShamsiDate(reqTime),'') contDate,
   uuid as uuid,
   case when cancelTime is null and acceptTime is null then 40 else 41 end as tripStatus,
   case when cancelTime is null and acceptTime is null then 'در حال بررسی' else 'کنسل شده' end as tripStatusStr,

   isnull(dbo.Node_2Time(reqTime),'') reqTime,
   isnull(dbo.Node_2ShamsiDate(reqTime),'') reqDate
   from tblReserve
   left outer join tblTripRequestTemp on  tblReserve.reqId = tblTripRequestTemp.id
   where  
   isnull(tblReserve.tripCode,0) = 0 and
	tblTripRequestTemp.userCode = @userCode and
	reserveTime>getDate() and
	isnull(deleted,0) = 0

   order by  reserveId desc
  
 end     
 
