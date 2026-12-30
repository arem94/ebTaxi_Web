Create  proc [dbo].[insertDriverFinance]
@CarCode int
,@DebitPrice numeric(18,0)=0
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
  
  declare @khodrocode int
  declare @plak varchar(20)


   select top 1 @khodrocode=khodro.id,@plak=P3+Ph+P2+'_'+cast(PIran as varchar(5)) from khodro
   left outer join carkhat on(CarId=khodro.id)
   where Khat2=@CarCode and ((carkhat.ToDate is null)or(carkhat.ToDate='1   /  /  '))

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

  declare @count int=0
  select @count=count(*) from CreditDebit where fishNo = @Description
--  and VarizDate = dbo.FN_MiladiToShamsi(GETDATE())
  and mab = @mab  and CarCode=@CarCode

  if isnull(@count,0)=0
  begin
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
           ,[Plak])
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
           ,isnull(@Description,'')+' پرداخت آنلاین '
           ,@khodrocode
           ,@plak)
  end
  set @resulte=1

  return  
END

