

Create proc [dbo].[OperatorSetCreditDEbitService]
@userCode int,
@opCode int,			
@taskTypeCode int,		
@serviceCode int,
@debitPrice numeric(18,0),
@creditPrice numeric(18,0),
@description varchar(70)='',
@PreventDuplicate tinyint =1
AS
BEGIN

  declare @debit numeric(18,0)
  declare @credit numeric(18,0)
  set @debit=isnull(@debitPrice,0)
  set @credit=isnull(@creditPrice,0)

  declare @BackStatus int
  declare @id int
  set @id=0
  set @BackStatus=0
  if (isnull(@opCode,0)<>0) and(isnull(@serviceCode,0)<>0) 
  and(isnull(@taskTypeCode,0)<>0) and(isnull(@PreventDuplicate,0)<>0)
  begin
    select @id=CrId from CreditDebitOperator 
	where  ServiceCode=@serviceCode and opCode=@opCode and TaskType=@taskTypeCode
	set @BackStatus=1
  end
  if (@debit=0)and(@credit=0)
  begin
   -- if isnull(@taskTypeCode,0)=1
	begin
		declare @curtime int
		declare @timePrice numeric(18,0)
		set @curtime=cast(SUBSTRING(dbo.getservertime(),1,2) as int)
		if @curtime=0
		begin
		  select @timePrice=priceTime0 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=1
		begin
		  select @timePrice=priceTime1 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=2
		begin
		  select @timePrice=priceTime2 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=3
		begin
		  select @timePrice=priceTime3 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=4
		begin
		  select @timePrice=priceTime4 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=5
		begin
		  select @timePrice=priceTime5 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=6
		begin
		  select @timePrice=priceTime6 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=7
		begin
		  select @timePrice=priceTime7 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=8
		begin
		  select @timePrice=priceTime8 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=9
		begin
		  select @timePrice=priceTime9 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=10
		begin
		  select @timePrice=priceTime10 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=11
		begin
		  select @timePrice=priceTime11 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=12
		begin
		  select @timePrice=priceTime12 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=13
		begin
		  select @timePrice=priceTime13 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=14
		begin
		  select @timePrice=priceTime14 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=15
		begin
		  select @timePrice=priceTime15 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=16
		begin
		  select @timePrice=priceTime16 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=17
		begin
		  select @timePrice=priceTime17 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=18
		begin
		  select @timePrice=priceTime18 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=19
		begin
		  select @timePrice=priceTime19 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=20
		begin
		  select @timePrice=priceTime20 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=21
		begin
		  select @timePrice=priceTime21 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=22
		begin
		  select @timePrice=priceTime22 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		else
		if @curtime=23
		begin
		  select @timePrice=priceTime23 from OperatorTaskPrice where oprTaskId=@taskTypeCode
		end
		declare @taskType int
		select @taskType=oprTaskId from OperatorTaskPrice where oprTaskId=@taskTypeCode

		if(@taskType < 20)
		begin
			set @credit=isnull(@timePrice,0)
		end
		else 
		begin
			set @debit=isnull(@timePrice,0)
		end

	end
  end

  if (isnull(@id,0)=0) and((@debit<>0)or(@credit<>0))
  begin
      INSERT INTO [dbo].[CreditDebitOperator]
           ([SaveDate]
           ,[SaveTime]
           ,[opCode]
           ,[TaskType]
           ,[ServiceCode]
           ,[DebitPrice]
           ,[CreditPrice]
           ,[Description]
           ,[Expired]
           ,userInsert
		   ,inserdDate
            )
        VALUES
           (dbo.GetServerDate()
           ,dbo.GetServerTime()
           ,@opCode
           ,@taskTypeCode
           ,@serviceCode
           ,@debit
           ,@credit
           ,@description
           ,0
           ,@userCode
           ,dbo.GetServerDate()
           )
		   set @BackStatus=1
  end

END


