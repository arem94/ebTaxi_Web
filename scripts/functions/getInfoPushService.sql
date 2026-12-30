
create  function [dbo].[getInfoPushService](@serviceCode int)
returns varchar(1000)
as
begin
   declare @iscall tinyint
   declare @msgMablagh varchar(20)
   declare @ServiceType tinyint
   declare @price numeric(18,0)
   declare @destDesc varchar(150)
   declare @SerType int
   declare @Cartype int
   declare @description varchar(500)
   declare @stopTime int
   declare @StCode int
   declare @mes varchar(1000)
   
   declare @addressCust varchar(150)
   declare @showAddrInPeriorityService tinyint

   select  @stopTime=stopTime,@description=sharh,@Cartype=contactsTemp.Cartype,@StCode=stcode,@destDesc=Maghsad, @price=isnull(Mabdef,0)/10 ,
   @ServiceType=isnull(sertype,0),@iscall=case when isnull(contactsTemp.userid,0)=0 then 0 else 1 end
   ,@addressCust=MoshAddr 
   from contactsTemp left outer join Moshtarek on(MoshId=moshcode)
    where ContId=@serviceCode 

   declare @StName varchar(150)
   select @StName=StName from Stations where StId=@StCode
   set  @StName=isnull(@StName,' - ')

   select @showAddrInPeriorityService=isnull(showAddrInPeriorityService,0) from savabet

   if (@showAddrInPeriorityService=1) 
     set  @StName=@addressCust

   	 set @mes= '2^'+
	        (select isnull(@serviceCode,0) serviceCode,
	       -- isnull(@StName,'')  originAddress,
			(case when  isnull(@iscall,0)=0 then dbo.getInfoStationService(@serviceCode,1,3) else dbo.getInfoStationService(@serviceCode,1,1) end) as originAddress,
			
			isnull(@iscall,1) isCall ,
			isnull(@Cartype,0)carType, --0 not know , 1 eghtesadi , 2 momtaz , 3 tashrifat , 4 taxi
			isnull(@ServiceType,0) serviceType, --0 service , 1 dar ekhtiar ,2 women , 3 men
			(case when  isnull(@iscall,0)=0 then dbo.getInfoStationService(@serviceCode,2,3) else dbo.getInfoStationService(@serviceCode,2,1) end) as destAddress,
			--isnull(@destDesc,'')destAddress,
			isnull(@price,0)price,
			 isnull(@description ,'')description,
			isnull(@stopTime,0)stopTime,
			30 as waitTime
			for json path ,without_array_wrapper)
     return @mes
end


