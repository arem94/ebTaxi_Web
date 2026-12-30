Create procedure [dbo].[Node_Api_Customer_Trip_Cancel_V2]
@uuid uniqueIdentifier
--@phoneNumber char(10)
AS
BEGIN
   declare @taxicode int
   declare @StCode  int
   declare @maghsad varchar(70)
   declare @imeicar varchar(20)
   declare @khcode int
   declare @eshcode int
   declare @firstTaxi int
   declare @secondTaxi int
 --  set @phoneNumber = dbo.RemoveFirstZero(@phoneNumber)

  -- select  top 1 @eshcode=  EshId from Eshterakat where MainMob=@phoneNumber

 --  declare @cartype varchar(20)
--   declare @mobile varchar(20)
  -- declare @mobCust varchar(20)
    
     update  contacts set [Status]=6,finished=1,dest='کنسل توسط مشترک'
     where uuid= @uuid --and Eshcode=@Eshcode
     declare @tripCode int 
	 select @tripCode = contId ,@taxicode=isnull(taxicode,0), @StCode=isnull(StCode,0),@maghsad=maghsad,@firstTaxi=isnull(PushTaxi1,0),@secondTaxi=isnull(PushTaxi2,0) from Contacts where uuid=@uuid -- and Eshcode=@Eshcode

     select @khcode=khodro.id,@imeicar=khodro.imei  from khodro left outer join DrvCar on(Carcode=Id)
     left outer join CarKhat on(CarId=Id)
     where KhatId=dbo.getbisimline()
     and Khat2=@taxicode
     and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))


	 exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode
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
		   

		   declare @strId int = 0
		  
		   exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @taxicode ,@tripCode ,11 ,null 
		
		   if (@taxicode=@firstTaxi) or(@taxicode=@secondTaxi) 
		   begin
		     exec sp_StRegister_InsertPr @Taxicode,@StCode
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

		update tblReserve set cancelTime = getDate() where tripCode = @tripCode
	  
        insert into AllMessage(CarCode,KhCode,SendRecType,[Message],SaveDate,SaveTime,IMEI)
           values(@Taxicode
		   ,@khcode
           ,3
          ,'3^سرويس شما به مقصد '+@maghsad+' توسط ميهمان کنسل شد '
          ,dbo.FN_MiladiToShamsi(GETDATE())
          ,convert(char(8),CONVERT(time,GETDATE()))
          ,@imeicar
		  )

	 end

 end
