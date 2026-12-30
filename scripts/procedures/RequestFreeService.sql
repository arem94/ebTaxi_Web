Create procedure [dbo].[RequestFreeService]
@usercode int
,@carcode int
,@smartcode int
,@contid   int
,@imei  varchar(20)
,@backst int  output
,@backst2 int  output
AS
BEGIN
  declare @taxicode int
  declare @HasSer int
  declare @Eshcode2 int
  declare @IsLock int
  declare @DeleteStatus int
  declare @timeStopSendService int
  declare @sertype int
  declare @userid int
  declare @isDontCharge int
  declare @CurSt int
  declare @isoutSide int
  declare @IsInternetService int
  declare @maxPriceNotFilled int
  declare @CountPriceNotFiiled int
--  declare @serviceIsValid int


  select  @maxPriceNotFilled=dbo.GetMaxPriceNotFilled(@usercode)

  select @CountPriceNotFiiled=count(contid) from Contacts where taxicode=@usercode and finished=0 and status=1
  if isnull(@CountPriceNotFiiled,0)>@maxPriceNotFilled 
  begin
    set @CountPriceNotFiiled=1
  end 
  else
   set @CountPriceNotFiiled=0

  select @CurSt=isnull(stcode,0) from Contacts where ContId=@contid
  select @isoutSide=isnull(outsideCity,0) from Stations where stid=@CurSt
 
  set @isDontCharge=0
  set @taxicode=0
  set  @HasSer=0
  set  @IsLock=0

  set @DeleteStatus=0
  select @timeStopSendService=dbo.GetTimeStopSendService()
  set @backst2 = @timeStopSendService

  select @taxicode=taxicode,@Eshcode2=Eshcode,@DeleteStatus=[status] ,@sertype=sertype,@userid=isnull(userid,0),@IsInternetService=UserId
  from Contacts where ContId=@contid
  set @DeleteStatus=ISNULL(@DeleteStatus,0)

	if (ISNULL(@IsInternetService,0)=0)
	begin
	set @IsInternetService=1
	end
	else
	begin
	set @IsInternetService=0
	end 
  
  if dbo.GetLimitServiceCharge()=1
  if  dbo.GetDriverCreditPrice(@usercode,@carcode)>=-dbo.GetLimitServiceChargePrice() 
      set @isDontCharge=1

  if (isnull(@taxicode,0)=0) and (@DeleteStatus=0)
	    select @HasSer=contid from Contacts where ContDate= dbo.FN_MiladiToShamsi(GETDATE())  and [status]=1 and
		 taxicode=@usercode and dbo.DiffMin(SendTime,convert(char(8),CONVERT(time,GETDATE())) )<@timeStopSendService

  if (isnull(@taxicode,0)=0) and(isnull(@HasSer,0)=0) and (@DeleteStatus=0)
  begin
    select @IsLock=dbo.CheckLockForEshterak(@usercode,isnull(@Eshcode2,0))
  end

  if (isnull(@taxicode,0)=0) and(isnull(@HasSer,0)=0) and(isnull(@IsLock,0)=0) and (@DeleteStatus=0)
  begin
    select @HasSer=TLId, @IsLock=TLId from LockTaxi where TLCode=@usercode
    and TLArc=0 and LType=1
    and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
    and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
  end;

  
  if isnull(@SerType,0)<2 
   begin
     set @SerType=0
   end
   else
   if isnull(@SerType,0)=3
     set @SerType=1
   else
   if isnull(@SerType,0)=2
     set @SerType=2


 if @SerType<>0 
 begin
   if (dbo.GetDriverSex(@taxicode)<>@SerType) 
     set @HasSer=1
 end 


 select @taxicode=taxicode
  from Contacts where ContId=@contid

  set @taxicode=isnull(@taxicode,0)
  set @HasSer=isnull(@HasSer,0)
  if (@HasSer<>0)
   set @taxicode=999

  --set @serviceIsValid=0
  --select @serviceIsValid=@contid from Contacts where ContId=@contid and Status=0

  --set @serviceIsValid=isnull(@serviceIsValid,0)
  
  if( (@taxicode=0) and (@HasSer=0) and (@IsLock=0))  and (@isDontCharge<>1)and (@CountPriceNotFiiled<>1)and (@DeleteStatus=0)
  begin
    update Contacts set status=1,taxicode=@usercode
     ,SendDate=dbo.FN_MiladiToShamsi(GETDATE()) 
     ,SendTime=convert(char(8),CONVERT(time,GETDATE())) 
     ,UserChId=0
 --    ,per=18
     ,khodroCode=@carcode
     ,HoshCode=@smartcode
     where ContId=@contid
	
    if  dbo.ismoreCommissionAll(@usercode)=1
	begin
	    UPDATE contacts 
        SET    per = dbo.GetPercentTaxi(@usercode,@IsInternetService)
        WHERE  contid = @contid 

	    --if @userid=0 
	    --   update Contacts set per=dbo.GetPerCommissionNet() where   ContId=@contid
	    --else
		   --update Contacts set per=dbo.GetPerCommissionTel() where   ContId=@contid   
	end

	
	 declare @Tname varchar(20)
	 declare @color varchar(20)
	 declare @P3 varchar(20)
	 declare @ph varchar(20)
	 declare @p2 varchar(20)
	 declare @Piran varchar(20)
	 declare @Khat2 varchar(10)
	 declare @FullName varchar(70)
	 declare @MobCar varchar(20)
	 declare @MobCUst varchar(20)
	 declare @pic1 varchar(20)
	 declare @takh varchar(5)
	 DEclare @MsgMoshtarak  varchar(500)
	 DEclare @IMEICust  varchar(20)
	 declare @Eshcode int
     set @takh=0
     
	 select @IMEICust =IMEIC,@takh=cast(PerDiscount as varchar(5)),@Eshcode=isnull(Eshcode,0),@MobCUst=ISNULL(MoshZone,'') from Contacts left outer join Moshtarek on(moshid=moshcode) where ContId=@contid 


	 select top 1 @Tname=Tname,@Color=Color,@P3=P3,@ph=ph,@p2=p2,@Piran=Piran,@Khat2=cast(Khat2 as varchar(10)),@FullName=Name+' '+family,@MobCar=MobCar,@pic1='driverPic/'+Natcode+'.jpg'  from khodro 
     left outer join CarType on(TCode=CType)
     left outer join CarKhat on(CarId=Id)
     left outer join DrvCar on(Carcode=Id)
     left outer join Drivers on(ParNo=DrvCode)
     where  isnull(DrvCar.IsActive,1)=1 and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))  and Khat2=@usercode



     set @MsgMoshtarak= '2'+'^'+@Tname+'^'+isnull(@color,'-')+'^'+@P3+'^'+@ph+'^'+@p2+'^'+isnull(@Piran,'-')+'^'+@FullName+'^'+'- '+'^'+cast(@contid as varchar)--+'^'+@pic1+'^'+isnull(@takh,0)
        
     insert into AndroidMes(CarCode,Mobile,SendRecType,[Message],SaveDate,SaveTime,IMEI,TaxiCode)
     values(@Eshcode
         ,'0'
         ,2
         ,@MsgMoshtarak
          ,dbo.FN_MiladiToShamsi(GETDATE()) 
          ,convert(char(8),CONVERT(time,GETDATE())) 
         , @IMEICust
		 ,@Eshcode
        )

          if isnull(@isoutSide,0)=0 
			begin
                UPDATE stregister 
                SET    stroutdate = dbo.Fn_miladitoshamsi(Getdate()), 
                     strouttime = CONVERT(CHAR(8), CONVERT(TIME, Getdate())) 
                WHERE  stroutdate IS NULL 
                   AND taxicode = @usercode 
			end	
			else
			begin
                UPDATE StRegisterOutCity 
                SET    stroutdate = dbo.Fn_miladitoshamsi(Getdate()), 
                     strouttime = CONVERT(CHAR(8), CONVERT(TIME, Getdate())) 
                WHERE  stroutdate IS NULL 
                   AND taxicode = @usercode 
			end	
--	 update stregister set StrOutDate=dbo.FN_MiladiToShamsi(GETDATE()) ,StrOutTime=convert(char(8),CONVERT(time,GETDATE())) 
	-- where StrOutDate is null and TaxiCode=@usercode


	 if LEN(@MobCUst)>9
	 begin
	     set @MsgMoshtarak='مشترک گرامي'+' '+@Tname+'('+@P3+@ph+@p2+')'+'به شماره'+' '+@MobCar+'براي شما اعزام گرديد';

	      insert into SmsSenderQue(Sender,Reciver,TaxiId,SmsText,UserId,MoshCode,ContCode)
          values('300071880'
          ,@MobCUst
          ,@usercode
          ,@MsgMoshtarak
          ,0
          ,@Eshcode
          ,@contid
          )
	 end;
     set @backst='0'

	 exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @contid

  end
  else
  begin
   set @backst=@taxicode

   if @HasSer<>0
     set @backst=-1   --   کمتر از 8 دقيقه قبل سرويس گرفته
   else
   if @IsLock<>0
   begin
     if (@IsLock=1)
	 begin
	    set @backst=-7  --قفل از سمت مشترک
     end
     else
       set @backst=-3   --   کد قفل مي باشد
   end
   else
   if @DeleteStatus=17
     set @backst=-4   --   سيستم کنسل کرده
   else
   if (@DeleteStatus=1 and isnull(@taxicode,0)<>0)
     set @backst=@taxicode
   else
   if (@DeleteStatus<>0 )
     set @backst=-2   --   مهمان کنسل کرده
   else
   if @isDontCharge=1  -- 
	 set @backst=-5      
   else
   if (@CountPriceNotFiiled=1) 
	 set @backst=-6     
  --  set @backst='0^'+' کد  '+'قبل از شما درخواست داده است'
  end;
  return
 end     

