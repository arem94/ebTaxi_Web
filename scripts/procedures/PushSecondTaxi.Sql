Create procedure [dbo].[PushSecondTaxi]
@Sercode int,
@FirstTaxi int,
@StCode int
AS
BEGIN
   declare @pushed int
   declare @iscall tinyint
   declare @msgMablagh varchar(20)
   declare @ServiceType tinyint
   declare @price numeric(18,0)
   declare @destDesc varchar(150)
   declare @SerType int
   declare @Cartype int
   declare @isoutSide int
   declare @enableMultyQue tinyInt =0
   declare @que int =0
   select @enableMultyQue=isnull(EnableMultyQueInService,0) from Savabet

	declare @destst1 int
	declare @destst2 int


  select @isoutSide=isnull(outsideCity,0) from Stations where stid=@StCode

   select  @Cartype=Cartype,@StCode=stcode,@destDesc=Maghsad,@ServiceType=isnull(sertype,0),@iscall=case when isnull(userid,0)=0 then 0 else 1 end
   ,@pushed=PushSecond,@que=isnull(qCode,0), @destst1=isnull(St3,0),@destst2=isnull(stcode2,0)  from contactsTemp where ContId=@Sercode 

  if isnull(@ServiceType,0)<2 
   begin
     set @SerType=0

   end
   else
   if isnull(@ServiceType,0)=3
     set @SerType=1
     
   if isnull(@pushed,0)=0
   begin
  		
     declare @mes varchar(1000)
	 set @mes= dbo.getInfoPushService(@Sercode)

	  declare @curTaxi int 
	  if isnull(@isoutSide,0)=0 
	  begin
	      select top 1 @curTaxi=TaxiCode
	      from StRegisterTemp where StrOutDate is null  and StationCode=@StCode and TaxiCode<>@FirstTaxi
    	  and StrIndate+StrInTime<=dbo.FN_MiladiToShamsi(GETDATE())+convert(char(8),CONVERT(time,GETDATE()))  and Dbo.IsOnLineDriver(TaxiCode)=1 and  Dbo.IsLockDriver(TaxiCode)=0
	      and((@SerType=0)or(dbo.GetDriverSex(TaxiCode)=@SerType)) 
          and ( (@Cartype=0)or(Dbo.GetCarClass(TaxiCode)=@Cartype) ) 	
          and ( (@enableMultyQue=0)or(Dbo.GetCarQue(TaxiCode)=@Que) ) 	
	      and (dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),StationCode)=1)
	      and ((isnull(@destst1,0)=0)or(dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),@destst1)=1))
	      and ((isnull(@destst2,0)=0)or(dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),@destst2)=1))
	      order by StrIndate,StrInTime
      end
	  else
	  if isnull(@isoutSide,0)=1 
	  begin
	      select top 1 @curTaxi=TaxiCode
	      from StRegisterOutCity where StrOutDate is null  and StationCode=@StCode and TaxiCode<>@FirstTaxi
    	  and StrIndate+StrInTime<=dbo.FN_MiladiToShamsi(GETDATE())+convert(char(8),CONVERT(time,GETDATE()))  and Dbo.IsOnLineDriver(TaxiCode)=1 and  Dbo.IsLockDriver(TaxiCode)=0
	      and((@SerType=0)or(dbo.GetDriverSex(TaxiCode)=@SerType)) 
          and ( (@Cartype=0)or(Dbo.GetCarClass(TaxiCode)=@Cartype) ) 	
          and ( (@enableMultyQue=0)or(Dbo.GetCarQue(TaxiCode)=@Que) ) 	
	      and (dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),StationCode)=1)
	      and ((isnull(@destst1,0)=0)or(dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),@destst1)=1))
	      and ((isnull(@destst2,0)=0)or(dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),@destst2)=1))
	      order by StrIndate,StrInTime
      end
      update contacts set PushSecond=1,PushTaxi2=@curTaxi where ContId=@Sercode and PushSecond=0

	  if isnull(@curTaxi,0)<>0 
	  begin

        insert into AndroidMes(CarCode,Mobile,SendRecType,[Message],SaveDate,SaveTime,IMEI,TaxiCode)

	    values(
        @curTaxi,'0915',3,@mes 
        ,dbo.FN_MiladiToShamsi(GETDATE())   
        ,convert(char(8),CONVERT(time,GETDATE()))
	     ,dbo.GetIMEITaxi(@curTaxi),@curTaxi
	    )
     end
	 -- and dbo.Distance( @lat1  , @long1  , cast(lat as float)  , cast(lon as float) )<2500
   
   end
   
end



