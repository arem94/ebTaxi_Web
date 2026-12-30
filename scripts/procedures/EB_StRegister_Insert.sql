Create proc [dbo].[EB_StRegister_Insert]
@Taxicode int = 0
,@StCode int = 0
,@BackStatus int OUTPUT
AS
BEGIN
  declare @contid int
  declare @curCont1 int
  declare @newst int
 -- set @BackStatus=1  -- khadamat mamno
  set @newst=@StCode
  declare @timeBackToPriority int    
  set @timeBackToPriority=(select top 1 isnull(timeBackToPriority,3) from Savabet )
  set @BackStatus=0
  exec EB_StRegister_Cancel @Taxicode,1
    declare @dfd tinyint = 0
  select @newst=stid from stations where stid=@StCode
  select @dfd=isnull(displayForDriver,1) from stations where stid=@StCode

  if(@dfd=0)
	set @BackStatus=-1 


  if (isnull(@newst,0)=0)
  set @BackStatus=-1    

 -- if(@lastLatlngStCode<>@StCode)
	--set @BackStatus = -1

  if @BackStatus=0 
  begin
    select @contid=TLId from LockTaxi where TLCode=@Taxicode 
    and TLArc=0 and LType=1
    and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
    and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
    if ISNULL(@contid,0)<>0 
     set @BackStatus=6  -- khadamat mamno
  end;
 
  if @BackStatus=0 
  begin
    select @contid=StRId from StRegisterTemp 
    where StrOutDate is null and  TaxiCode=@Taxicode and StationCode=@newst  
    if (ISNULL(@contid,0)<>0 )
      set @BackStatus=2  -- sabt dra istgah
  end;

  if @BackStatus=0 
  begin
    select @contid=StRId from StRegisterTemp 
    where StrOutDate is null  and TaxiCode=@Taxicode and StationCode<>@newst
    if ISNULL(@contid,0)<>0 
      set @BackStatus=3  -- sabt dra istgah
  end


  if @BackStatus=0 
  begin
    declare @MaxRegisterValid int

    select @MaxRegisterValid=MaxRegister from Stations where StId=@StCode  
    if (ISNULL(@MaxRegisterValid,0)<>0)
	begin 
	  declare @StRegCount int
	  select @StRegCount=count(StRId) from StRegisterTemp where StrOutDate is null and  StationCode=@newst 
	  if (ISNULL(@MaxRegisterValid,0)<= ISNULL(@StRegCount,0)) 
        set @BackStatus=4  --zarfiat takmil
    end 
  end

  if @BackStatus=0 
  begin
    select @contid=contid from contacts where status=1 and taxicode=@Taxicode and isnull(Finished,0)=0 and contdate>'1395/08/25'
    if (ISNULL(@contid,0)<>0) 
      set @BackStatus=5  -- bedon mablagh darad
  end

  if @BackStatus=0 
  begin
  	   declare @lastserviceTime char(8)
       declare @LastServiceMin int
	   declare @difminst int
	   declare @laststtaxi int
	   declare @lastexittimeDif int
	   declare @laststregtime char(10)
	   declare @laststregDate char(10)
	   set @laststtaxi=0
	   set @lastexittimeDif=100
	   
	   select top 1 @lastserviceTime=sendtime from contactstemp where contdate=dbo.FN_MiladiToShamsi(GETDATE()) and status=1
	     and taxicode=@taxicode   order by contid desc 
  	   set @lastserviceTime=isnull(@lastserviceTime,'00:00:00')  
       set @difminst=dbo.DiffMin(@lastserviceTime,convert(char(8),CONVERT(time,GETDATE())))
	   if @difminst>10
	   begin
	     select top 1  @laststtaxi=StationCode,@lastexittimeDif=dbo.DiffMin(StrOutTime,convert(char(8),CONVERT(time,GETDATE())))
		 ,@laststregtime=strintime ,@laststregDate=strindate from stregistertemp where StrOutDate=dbo.FN_MiladiToShamsi(GETDATE()) and TaxiCode =@taxicode
		 order by StRId desc
	   end
        if (isnull(@laststtaxi,0)=@StCode)and(isnull(@lastexittimeDif,100)<@timeBackToPriority)and(isnull(@laststregtime,'00:00:00')<>'00:00:00')
		begin
		insert into StRegister(TaxiCode,StationCode,StrIndate,StrInTime)
        values(@Taxicode,@newst,@laststregDate,@laststregtime)
 		end
		else
		begin
		insert into StRegister(TaxiCode,StationCode,StrIndate,StrInTime)
		values(@Taxicode,@newst,dbo.FN_MiladiToShamsi(GETDATE()),convert(char(8),CONVERT(time,GETDATE())))
        end
   
     select top 1 @curCont1=isnull(ContId,0) from ContactsTemp 
     where Status=0 and StReg is null and StCode=@newst
     order by priority,ContDate,Conttime
  
  end
  return  
END

