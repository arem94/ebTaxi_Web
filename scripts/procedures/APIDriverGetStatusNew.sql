Create  proc [dbo].[APIDriverGetStatusNew](@taxiCode int,@imei varchar(20)) 
as
declare @freeServicePosition  varchar(max)
declare @stationCode int
declare @turn int
declare @status tinyint
declare @isRegister int
declare @driverInStation varchar(max)
set @status=0


    declare @lockStatus int
    declare @lockdescription varchar(100)


    select top 1 @lockStatus=TLId,@lockdescription=isnull(TLSharh,'') from LockTaxi where TLCode=@Taxicode
    and TLArc=0 and LType=1
    and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
    and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
	
	if isnull(@lockStatus,0)<>0 
	  set @lockStatus=1
    else
	  set @lockStatus=0




set @freeServicePosition = (select    -- ليست تمام موقيعتي مسافرين ازاد
isnull(cast(Lat as numeric(18,5)),0) as lat,
isnull(cast(Long as numeric(18,5)),0) as lng,
isnull(servicetype,0) as serviceType 
from passengersTemp for json path)

select 
@stationCode = StationCode 
from stregisterTemp  
where  StrOutDate is null 
	and TaxiCode=@taxiCode


select 
 @stationCode = StationCode ,@turn = (select top 1 row from (
select row_number() over (order by  StrIndate,StrInTime) as row,TaxiCode --تمام رااننده هاي ايستگاه  
	from stregisterTemp b 
	where StrOutDate is null 
		and StationCode=@stationCode
		) c where taxiCode = a.TaxiCode)
from stregisterTemp a  
where  StrOutDate is null 
	and TaxiCode=@taxiCode


set @stationCode = isnull(@stationCode,0)

if @stationCode<>0
begin
	set @status=2

	set @driverInStation = (select row_number() over (order by  StrIndate,StrInTime) as [priority],TaxiCode as taxiCode --تمام رااننده هاي ايستگاه  
	from stregisterTemp 
	where StrOutDate is null 
		and StationCode=@stationCode for json path)
end
else 
begin
    declare @id int
	set @id=0
	select top 1 @id=contid
	from ContactsTemp
	where status=1 
	and taxicode=@taxiCode 
	and isnull(Finished,0)=0 
	and KhodroCode=dbo.GetLastKhodId(@taxiCode)
	if @id>0 
	  set @status=1
    else
	  set @status=0
end

declare @isEnter varchar(10)
 set @isEnter = '1'
select top 1 @isEnter = isnull(EndTime,'0')  from EXDriver where DrCode = @taxiCode and ExDate=dbo.FN_MiladiToShamsi(GETDATE()) order by id desc
if  @isEnter<>'0'
begin
	set @status=3
end
-- status = 3 => station register
-- status = 2 => station register
-- status = 1 => in service
-- status = 0 => station not register


 select @isRegister = count(*) 
	 from khodro 
     left outer join CarKhat on(CarId=Id)
     left outer join DrvCar on(Carcode=Id)
     left outer join Drivers on(ParNo=DrvCode)

 where Khat2 = @taxiCode and imei=@imei
  and ((DrvCar.ToDate is null) or (DrvCar.ToDate='1   /  /  ')) 
 and DrvCar.IsActive=1

 if @isRegister>0
  set @isRegister=1

 declare @resetGps int 
   set  @resetGps=0
 declare @lastJpsDifTime int
 declare @lastgpsTime varchar(8)
 
 select @lastgpsTime=isnull(r_time,'0') from Lastlatlon where taxicod=@taxiCode and r_date=dbo.FN_MiladiToShamsi(GETDATE()) 
 
 if (isnull(@lastgpsTime,'0')='0')
 begin  
   set  @resetGps=1
 end
 else
 begin
    if ( dbo.DiffMin(@lastgpsTime,convert(char(8),CONVERT(time,GETDATE())))>2 ) 
	 set  @resetGps=1
 end     

 declare @enterStatus int
 set @enterStatus=0
 declare @t int 
 select @t=DrCode from EXDriver where DrCode=@taxiCode and exdate=dbo.FN_MiladiToShamsi(GETDATE())  and EndTime is null
     
         
	if (isnull(@t,0)<>0)
	begin
		set @enterStatus = 1;
	end
	else
	begin
		set @enterStatus = 0;
  end

 declare @activeservice int
 declare @periodNewTripAlarm tinyint
 declare @manualStRegister tinyint=0
 select @periodNewTripAlarm=isnull(periodNewTripAlarm,0),@manualStRegister=isnull(manualStRegister,0) from savabet

 if (@periodNewTripAlarm<>0)
 begin
   select top 1 @activeservice=contid from ContactsTemp where taxicode=@taxiCode and Status=1 and Finished<>1 and PUGDate is null and isnull(offAlarm,0)=0
   if isnull(@activeservice,0)=0 
     set @periodNewTripAlarm=0
 end
 
 select (select 
 JSON_QUERY(isnull(@freeServicePosition,'[]')) as freePassengerPosition, 
 @stationCode as stationCode, 
 isnull(@turn,0) as turn,
 @status as [status], 
 @isRegister as isRegister,
 isnull(@driverInStation,'[]') as driverInStation , 
 isnull( sum(dbo.DiffMin(StartTime,isnull(endtime,convert(char(8),CONVERT(time,GETDATE()))))),0)  as activeTime ,
 isnull(@enterStatus,0) as enterStatus,
 isnull(@resetGps,0) as resetGps,
  @periodNewTripAlarm as periodNewTripAlarm,  -- 1 alarm on       0 alarm off
  @manualStRegister as manualStRegister,
  @lockStatus as lockStatus,
  @lockdescription as lockdescription

  from EXDriver 
  where DrCode=@taxiCode and exdate=dbo.FN_MiladiToShamsi(GETDATE()) for json path,without_array_wrapper)


go



