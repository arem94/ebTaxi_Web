Create procedure [dbo].[Node_Api_Voip_Trip_Cancel]
@tripCode int =0,
@typeStatus tinyint=1      -----1-cancle ----0-continue
AS
BEGIN
    declare @taxicode int
    declare @StCode  int
    declare @maghsad varchar(70)
    declare @imeicar varchar(20)=''
    declare @khcode int
    declare @eshcode int
    declare @Status  int
	declare @pushTaxi1 int
	declare @lastRegSt int
	declare @secStStation int
    declare @tripStation int
   set @Status=0
  
	if @typeStatus=1
	begin
			 update  contacts set [Status]=6,finished=1,dest=' کنسل توسط تلفن گویا '
			 where ContId= @TripCode 
			 set @Status=1
	
			 select @taxicode=isnull(taxicode,0),@tripStation=isnull(StCode,0),@StCode=isnull(StCode,0),@maghsad=maghsad,@pushTaxi1=PushTaxi1,@khcode=KhodroCode from Contacts where contid=@TripCode 

			 --select @khcode=khodro.id,@imeicar=khodro.imei  from khodro left outer join DrvCar on(Carcode=Id)
			 --left outer join CarKhat on(CarId=Id)
			 --where KhatId=dbo.getbisimline()
			 --and Khat2=@taxicode
			 --and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))

			 if @taxicode<>0 
			 begin
				INSERT INTO SOSTaxiMessage
				   ([TaxiCode]
				   ,[SosText]
				   ,[NewMessage]
				   ,SendDate
				   ,SendTime)
				VALUES
				   (@taxicode
				   ,'3^سرويس راننده کد   '+cast(@taxicode as varchar(7))+' '+' کنسل توسط ميهمان ' 
				   ,1
				   ,dbo.FN_MiladiToShamsi(GETDATE())
				   ,convert(char(8),CONVERT(time,GETDATE()))
				   )
				   
				   if (@taxicode=isnull(@pushTaxi1,0)) 
				   begin
				     select top 1 @lastRegSt=StationCode from StRegister where TaxiCode=@taxicode
					 order by strid desc
                     if @lastRegSt=@StCode 
					 begin
				       exec sp_StRegister_InsertPr @Taxicode,@StCode
					 end
					 else
					 begin
					   select @secStStation=isnull(secondStation,0) from Stations where StId=@StCode
                       if @lastRegSt=@secStStation 
					   begin
				         exec sp_StRegister_InsertPr @Taxicode,@secStStation
					   end
					 end
                   end
				   else
				   begin
				     	exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @Taxicode,@tripCode,8,null
				   end

				   insert into AndroidMes(CarCode,SendRecType,[Message],SaveDate,SaveTime,IMEI,TaxiCode)
				   values(@Taxicode
				   ,3
				  ,'3^سرويس شما به مقصد '+@maghsad+' توسط ميهمان کنسل شد '
				  ,dbo.FN_MiladiToShamsi(GETDATE())
				  ,convert(char(8),CONVERT(time,GETDATE()))
				  ,@imeicar
				  ,@Taxicode
				  )

				  insert into AllMessage(CarCode,KhCode,SendRecType,[Message],SaveDate,SaveTime,IMEI)
				   values(@Taxicode
				   ,@khcode
				   ,3
				  ,'3^سرويس شما به مقصد '+@maghsad+' توسط ميهمان کنسل شد '
				  ,dbo.FN_MiladiToShamsi(GETDATE())
				  ,convert(char(8),CONVERT(time,GETDATE()))
				  ,@imeicar
				  )
				   exec Node_Api_Core_TripAlarm_Cancel @TripCode
				  set @Status=1
			 end
	 end
	 if @typeStatus=0   set @Status=1
	 select @status status
 end