
create FUNCTION [dbo].[GetPriorityServiceInfo](@driverCode int)
RETURNS varchar(500)
AS
BEGIN
    declare @resulte varchar(500)=''
    declare @priorityAlarmPeriodic int
	
    select @priorityAlarmPeriodic=isnull(priorityAlarmPeriodic,0) from Savabet

	if @priorityAlarmPeriodic<>0
	begin
		declare @stcode int 
		select top 1 @stcode=StationCode from  stregister  where TaxiCode=@driverCode and StrOutDate is null

 		set @stcode=isnull(@stcode,0)
 	
		declare @serviceCode int
		declare @originAddress varchar(200)
		declare @isCall int
		declare @carType int=0
		declare @serviceType int=0
		declare @destAddress varchar(100)=''
		declare @price numeric(18,0)
		declare @stopTime int
  
   		 select  top 1 
		 @serviceCode=isnull(contid,0) ,
		 @isCall=1-isnull(dbo.IsMobileService(ContId),0) ,
		 @originAddress=isnull((case when isnull(moshzang,'')='' then isnull(moshaddr,'') else isnull(moshaddr,'')+dbo.GetZang(moshzang) end),''),
		 @carType=isnull(ContactsTemp.CarType,0),
		 @serviceType=SerType,
		 @destAddress =isnull(maghsad,''),
		 @price=(isnull(case  when sertype<>1 then  (case when isnull(PerDiscount,0)<>0 then floor(MabDef-(MabDef*PerDiscount / 100)) else MabDef end ) else 0 end ,0)*dbo.getCurrencyExchangeRate()) ,
		 @stopTime=stopTime
		 from  ContactsTemp 
		 left outer join Moshtarek on(MoshId=MoshCode)
		 where [Status] = 0 and
		 PushTaxi1 is not null and 
		 (PushTaxi1=@driverCode or PushTaxi2=@driverCode or( isnull(PushTaxi1,0)<>0 and isnull(PushTaxi2,0)<>0 and (WaitingAccept=0)and StCode=@stcode))  

		if isnull(@serviceCode,0)<>0
		begin
		  set   @resulte='{"serviceCode":'+cast(@serviceCode as varchar(15))+',"originAddress":"'+@originAddress+'","isCall":'+cast(@isCall as varchar(1))+',"carType":0,"serviceType":'
		  +cast(@serviceType as varchar(2))+',"destAddress":"'+@destAddress+'","price":'+cast(@price as varchar(15))+',"description":"","stopTime":'+cast(isnull(@stopTime,0) as varchar(10))+',"waitTime":30}'
		end
   End
  
   RETURN  isnull(@resulte,'')

END

