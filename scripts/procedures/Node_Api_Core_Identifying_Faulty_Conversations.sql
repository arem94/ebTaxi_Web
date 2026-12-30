Create proc [dbo].[Node_Api_Core_Identifying_Faulty_Conversations]
as
begin
	
	declare @opVoiceUrl varchar(500) =null
	declare @last5Min numeric(18,0) = 0

	set @last5Min=  dbo.Node_DateTime2Timestamp(dateAdd(MINUTE,-4,GETUTCDATE()))

	declare @last24hour numeric(18,0) = 0
	set @last24hour=  dbo.Node_DateTime2Timestamp(dateAdd(Hour,-1,GETUTCDATE()))
	

	CREATE TABLE #TempOpExccededLimitTime
	(
		[opCode] INT,
		opName varchar(100),
		callResultId INT,
		caller varchar(11),
		mobile varchar(11),
		endTime bigint,
		talkTime int
	);
	
	insert into #TempOpExccededLimitTime (opCode,opName,callResultId,mobile,caller,endTime,talkTime)
	select opCode,user04,tblCallResult.id,user05,caller,endTime,talkTime
	from tblCallResult
	left outer  join tblCallResultOptions on  opResult = optionId
	left outer join ManageTaxi.dbo.users on opCode = user01
	left outer join tblQueueList on ISNUMERIC(queue) = 1 and queueNumber = queue 
	where  
	endTime > @last24hour
	and (opResult is null and endTime < @last5Min)
	and opCode is not null
	and len(caller) > 6
	and talkTime > 5
	and queueType = 1
	and not exists (select 1 from  [CreditDebitOperator] where [TaskType] = 21 and [CreditDebitOperator].ServiceCode = tblCallResult.id)

	declare @punishPrice int = 100000
	-- INSERT INTO [dbo].[CreditDebitOperator]
    --        ([SaveDate]
    --        ,[SaveTime]
    --        ,[opCode]
    --        ,[TaskType]
    --        ,[ServiceCode]
    --        ,[DebitPrice]
    --        ,[CreditPrice]
    --        ,[Description]
    --        ,[Expired]
    --        ,userInsert
	-- 	   ,inserdDate
    --         )
	--  select  dbo.GetServerDate()
    --        ,dbo.GetServerTime()
    --        ,opCode
    --        ,21--taskTypeCode
    --        ,callResultId
    --        ,@punishPrice
    --        ,0
    --        ,'سند جریمه بابت تاخیر در ثبت وضعیت تماس'
    --        ,0
    --        ,1
    --        ,dbo.GetServerDate()
	-- from #TempOpExccededLimitTime


	-- insert into tblSms (msgText,receiver)
	-- select concat('خانم ',
	-- opName,' با کد ',
	-- opCode ,' از زمان پایان مکالمه (',
	-- dbo.Node_2Time(dbo.Node_TimestampUTC2DateTime(endTime)),') شما با شماره ',
	-- caller,' با طول مکالمه ',
	-- talkTime,' ثانیه هنوز تا (',
	-- dbo.Node_2Time(getDate()),') تعیین وضعیت نشده است لذا مبلغ ',
	-- @punishPrice/10,' تومان جریمه برای شما ثبت گردید'),isnull(opN,mobile) from  #TempOpExccededLimitTime
	-- cross join (select null as opN union all select value as opN from STRING_SPLIT('09156193802,09157959850,09123855259,09155122839,09021319098,09155836314',',')) b
	
	
	insert into tblSupportRequest (reqTime,callResultId)
	select 
	getDate(),id
	from  (	
			select  tblCallResult.id ,caller,opCode,startTime
			 from tblCallResult
			 left outer  join tblCallResultOptions on  opResult = optionId
			 left outer join ManageTaxi.dbo.users on opCode = user01
			 left outer join tblQueueList on ISNUMERIC(queue) = 1 and queueNumber = queue 

			 where  
		     endTime > @last24hour
			 and ( opResult in (2,3) or ( opResult is null and endTime < @last5Min) or (opCode is null) )
			 and len(caller) > 6
			 and queueType = 1
			 and isnull(datediff(minute,dbo.Node_TimestampUTC2DateTime(startTime),getDate()),8) < 7

	 ) as lostCall
	 left outer join ContactsTemp on mobile = dbo.Node_NormalizePhone(caller) and isnull(datediff(minute,dbo.Node_2Datetime(contDate,conttime),getDate()),31) < 30 

	where (contid is null or opCode is null)
	and id not in (select callResultId from tblSupportRequest where callResultId is not null)
	group by id

end
