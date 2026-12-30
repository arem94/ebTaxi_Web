Create proc [dbo].[Node_Api_Operator_Trip_Cancel]
@opCode int=-1	,
@tripCode int ,
@voipId varchar(100) = null
As
Begin

	declare @IMEICar varchar(20)
	declare @GSMMob  varchar(11)
	declare @mobcar  varchar(11)
	declare @Taxicode int
	declare @Khodrocode int
	declare @maghsad  varchar(100)
	declare @opName  varchar(100)

	declare @firsttaxi int
	declare @secondtaxi int

	declare @IdPriority varchar(10)=''
	declare @saveDatePriority varchar(10)=''
	declare @saveTimePriority varchar(10)=''
	declare @firstDate varchar(10)=''
	declare @firstTime varchar(8)=''
	declare @firstTimeInt int=0
    declare @tripStation int
    declare @stRegid int=0
    declare @stRegTripCode int=0
    declare @stRegStation int=0


	select @opName = user04 from ManageTaxi.dbo.users where user01 = @opCode



	select @mobcar=dbo.Node_DriverCode2CarMobile(taxiCode),@GSMMob=MobGPS,@IMEICar=imei,@Taxicode=taxicode,@Khodrocode=KhodroCode,@maghsad=maghsad
	,@firsttaxi=isnull(PushTaxi1,0),@secondtaxi=isnull(PushTaxi2,0),@tripStation=StCode
	 from contacts left outer join khodro on(id=KhodroCode) where contid=@tripCode

   update Contacts set status=6 ,dest=' كنسل توسط '+@opName
    ,Finished=1
    ,Finishdate=dbo.FN_MiladiToShamsi(GETDATE()) 
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
     where contid=@tripCode
    
    exec [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send] @tripCode = @tripCode ,@tripStatus = -1;

   
     exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @taxiCode,@tripCode,10,@opCode
	 
     exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode

    update tblActiveDriver set allowStRegAfter = null where driverCode = @Taxicode

    insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,Taxicode)
     values(@Taxicode
     ,@GSMMob
     ,1
     ,'3^ سرويس شما به مقصد '+isnull(@maghsad,'')+' توسط ميهمان لغو گرديد '
     ,dbo.FN_MiladiToShamsi(GETDATE()) 
	  ,convert(char(8),CONVERT(time,GETDATE())) 
     ,@IMEICar
     ,@Taxicode)



	insert into AllMessage(CarCode,KhCode,SendRecType,[Message],SaveDate,SaveTime,IMEI)
                values(@Taxicode
                ,@Khodrocode
                ,1
                ,' سرويس شما به مقصد '+@maghsad+' توسط ميهمان لغو گرديد'
               ,dbo.FN_MiladiToShamsi(GETDATE()) 
				,convert(char(8),CONVERT(time,GETDATE())) 
                ,@IMEICar
               )

	insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
	values (@tripCode,@opCode, getDate(),3)
	
	declare @haveRecorde int = 0
	select @haveRecorde = count(*) from  tblCallResult where opCode = @opCode and voiceId = @voipId
	if(@haveRecorde=0)
	begin
		insert into tblCallResult (opResult,tripCode,opCode,voiceId) values (8,@tripCode,@opCode,@voipId)
	end
	else
	begin
		update tblCallResult set opResult = 8,tripCode = @tripCode,addResultTime = getDate() where opCode = @opCode and voiceId = @voipId
	end
	declare @cancelCallActive bit = 1
	if(@cancelCallActive = 1)
		select dbo.Node_NormalizePhone(@mobcar) as drvMobile
   
end