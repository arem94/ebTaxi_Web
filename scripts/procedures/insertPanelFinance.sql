Create  proc [dbo].[insertPanelFinance]
@tripCode int
,@DebitPrice numeric(18,0)
,@CreditPrice numeric(18,0)
,@GType tinyint
,@ServiceCode int
,@Description varchar(70)
,@resulte int OUTPUT
AS
BEGIN
  set @resulte=0
  declare @Mtype int
  declare @mab numeric(18,0)  
  declare @CarCode int
  declare @CarCodestr varchar(10) 
  declare @khodrocode int
  declare @plak varchar(20)

  select @CarCode=taxicode from Contacts where ContId=@tripCode


 -- set @khodrocode=dbo.GetLastkhatCode(@CarCode)
   select top 1 @khodrocode=khodro.id,@plak=P3+Ph+P2+'_'+cast(PIran as varchar(5)) from khodro
   left outer join carkhat on(CarId=khodro.id)
   where  carkhat.KhatId=dbo.getBisimLine()
   and Khat2=@CarCode and ((carkhat.ToDate is null)or(carkhat.ToDate='1   /  /  '))

  if (isnull(@DebitPrice,0)<>0)
  begin
    set @Mtype=1
	set @mab=isnull(@DebitPrice,0)
  end
  else
  begin
    set @Mtype=2
	set @mab=isnull(@CreditPrice,0)
  end


  INSERT INTO [dbo].[CreditDebit]
           ([FishNo]
           ,Mtype
           ,[CoCode]
           ,[CarCode]
           ,[SabtDate]
           ,[sabttime]
           ,[GType]
           ,[Mab]
           ,[UserId]
           ,[UserDate]
           ,[VarizDate]
           ,[Sharh]
           ,[Khodcode]
           ,[Plak]
		   ,serviceCode)
     VALUES
           (@Description
           ,@Mtype
           ,1
           ,@CarCode
           ,dbo.FN_MiladiToShamsi(GETDATE())
           ,convert(char(8),CONVERT(time,GETDATE()))
		   ,@GType
           ,@mab
           ,0
           ,dbo.FN_MiladiToShamsi(GETDATE())
           ,dbo.FN_MiladiToShamsi(GETDATE())
           ,isnull(@Description,'')+' پرداخت پنل نظرسنجی '
           ,@khodrocode
           ,@plak
		   ,@tripCode)

    if @Mtype=2
	begin
	      declare @mes varchar(150)
		  set @CarCodestr=cast(@CarCode as varchar(10))
		  set @mes=' همکار گرامی مبلغ '+cast(@mab as varchar(15))+' ریال '+' با توجه به پرداخت مشتری حساب شما شارژ شد ' 

	      insert into AndroidMes(CarCode,Mobile,SendRecType,[Message],SaveDate,SaveTime,IMEI,taxicode)
           values(@CarCode
           ,''
           ,3
          ,'1^'+@mes
          , dbo.GetServerDate()
          ,dbo.GetServerTime()
          ,''
          ,cast(@CarCode as varchar(10))
          )

		   set @mes='{"type":0,"msg":"'+@CarCodestr+'"}'

		   exec Node_Api_Core_Driver_Message_Send @CarCodestr,@mes,120

	end


  set @resulte=1

  return  
END


