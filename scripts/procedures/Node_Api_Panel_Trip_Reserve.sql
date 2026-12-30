Create proc [dbo].[Node_Api_Panel_Trip_Reserve](
@name varchar(100),
@mobile varchar(11),
@origin varchar(100),
@dest varchar(100),
@userCode  int,
@orderByDesc bit,
@fromTime varchar(100),
@toTime varchar(100),
@offset int,
@showCanceled int,
@showAccepted int,
@showWaiting int
)
as 
begin
        declare @pageSize int = 20
        if @offset = -1 
        begin
		set @pageSize = 1000000
		set @offset = 0
        end
        else
		set @pageSize = 20
  
        select 
	t2.userCode  as userCode,
	t1.uuid as reserveCode,
	t2.reserveTime as reserveTime,
	t2.reqTime as reqTime,
	t2.escortCount as escortCount,
	t3.EshName  as customerName,
	t2.isBackToOrigin as isBackToOrigin,
	t2.isMoreLoad isMoreLoad, 
	t2.isMorePeople as isMorePeople,
	t2.stopTime as stopTime,
	t2.extraFare as extraFare,
	t2.oAddress as oAddress,
	t2.oLat as oLat,
	t2.oLng as oLng,
	t2.d1Address as d1Address,
	t2.d1Lat as d1Lat,
	t2.d1Lng as d1Lng,
	t2.d2Address as d2Address,
	t2.ostCode as ostCode,
	t2.d1stCode as d1stCode,
	t6.trStr as tripReasonStr,
	dbo.addSeperator(t2.price)+' ریال'  as priceStr,
  	t2.price,
	t2.d2Lat as d2Lat,
	t2.d2Lng as d2Lng,
	t2.mobile as mobile,
        concat(t5.Name, t5.Family) as driverName,
	t4.taxicode as driverCode,
	t5.Mobile as driverPhone,
  
        (case when cancelTime is not null then -1 
	 when acceptTime is not null then 1
	 else 0 end) as [status] ,
        (case when cancelTime is not null then 'لغو شده'
	 when acceptTime is not null then 'تایید شده'
	 else 'در انتظار' end) as [statusStr] ,
	 concat('نوع سفر : ',t6.trStr ,t1.[description]) as [desc],
        COUNT(*) OVER () AS totalCount
        from tblReserve t1
        left outer join tblTripRequestTemp t2 on t1.reqId =  t2.id
        left outer join Eshterakat t3 on t2.userCode = t3.EshId 
        left outer join Contacts t4 on t2.tripCode = t4.ContId
        left outer join Drivers t5 on t4.hoshCode = t5.ParNo
		left outer join tblTripReasons t6 on t6.trId = t1.tripReasonCode
        where 
  
        (t3.eshName like '%'+@name+'%' or isnull(@name ,'') = '') 
        and (t2.mobile like '%'+@mobile+'%' or isnull(@mobile ,'') = '') 
--	and (t2.userCode = @userCode or isnull(@userCode ,0) = 0) 
        and (t2.oAddress like '%'+@origin+'%' or isnull(@origin ,'') = '') 
        and (t2.d1Address like '%'+@dest+'%' or isnull(@dest ,'') = '')
        and (@fromTime < reserveTime or @fromTime is null)
        and (@toTime > reserveTime or @toTime is null)
        and 
        ((@showAccepted = 1 and t1.acceptTime is not null)
        or (@showCanceled = 1 and t1.cancelTime is not null)
        or (@showWaiting = 1 and t1.acceptTime is null and t1.cancelTime is null))
        order by t2.reserveTime asc OFFSET isnull(@offset,0) ROWS FETCH NEXT @pageSize ROWS ONLY
end

