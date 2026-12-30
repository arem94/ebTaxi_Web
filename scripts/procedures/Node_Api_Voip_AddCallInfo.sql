Create proc [dbo].[Node_Api_Voip_AddCallInfo]
@opCode int,
@opWaitTime int,
@opSipCode int,
@voiceId Varchar(100),
@queue varchar(50),
@caller varchar(20),
@did varchar(20),
@callerPriority int,
@startTime Numeric(18,0),
@answerTime Numeric(18,0),
@endTime Numeric(18,0),
@status varchar(50),
@reason varchar(50),
@holdTime int,
@talkTime int,
@nonAnswered varchar(max),
@canceledOperators varchar(max)

as
begin	

	declare @haveRecorde int = 0
	select @haveRecorde = count(*) from  tblCallResult where opCode = @opCode and voiceId = @voiceId
	if(@haveRecorde=0)
	begin
		insert into tblCallResult
			([opCode],
			 [opWaitTime],
			 [opSipCode],
			 [voiceId],
			 [queue],
			 [caller],
			 [did],
			 [callerPriority] ,
			 [startTime] ,
			 [answerTime] ,
			 [endTime] ,
			 [status] ,
			 [reason] ,
			 [holdTime] ,
			 [talkTime] ,
			 [nonAnswered] ,
			 [canceledOperators] )
		values
			(@opCode,
			@opWaitTime,
			@opSipCode,
			@voiceId,
			@queue,
			@caller,
			@did,
			@callerPriority ,
			@startTime ,
			@answerTime ,
			@endTime ,
			@status ,
			@reason ,
			@holdTime ,
			@talkTime ,
			@nonAnswered ,
			@canceledOperators )
	end
	else
	begin
		update tblCallResult set 
			 [opCode] = @opCode,
			 [opWaitTime] = @opWaitTime,
			 [opSipCode] = @opSipCode,
			 [voiceId] = @voiceId,
			 [queue] = @queue,
			 [caller] = @caller,
			 [did] = @did,
			 [callerPriority] = @callerPriority ,
			 [startTime] = @startTime,
			 [answerTime]  = @answerTime,
			 [endTime] = @endTime,
			 [status] = @status,
			 [reason] = @reason,
			 [holdTime] = @holdTime,
			 [talkTime] = @talkTime,
			 [nonAnswered] = @nonAnswered ,
			 [canceledOperators] = @canceledOperators
		where opCode = @opCode and voiceId = @voiceId
	end

	

	declare @isSupport int = 0 
	select @isSupport = count(*) from  tblQueueList where queueType = 2 and queueNumber=@queue

	if(@isSupport > 0  and @status = 'success' and @talkTime > 10)	
		exec OperatorSetCreditDEbitService @opCode,@opCode,9,null,0,0,'',0

    if (@reason='ABANDON') and (@holdTime>13)
	begin
		declare @id1 int 
		declare @id2 int
		declare @id3 int
		declare @time1  numeric(18,0) 
		declare @time2  numeric(18,0) 
		declare @time3  numeric(18,0) 
		select top 1 @id1=id,@time1=startTime from tblCallResult where 
	    (reason='ABANDON') and (holdTime>13)
		order by id desc
		if isnull(@id1,0)<>0 
		begin
  	     select top 1 @id2=id,@time2=startTime from tblCallResult where 
		   (id<@id1) and (reason='ABANDON') and (holdTime>13)
		  order by id desc
		  if ((isnull(@id2,0)<>0 ) and ((@time1-@time2)<420))
		  begin
		   	  select top 1 @id3=id,@time3=startTime from tblCallResult where 
		     (id<@id2) and (reason='ABANDON') and (holdTime>13)
		      order by id desc
			  
			
			  declare @lasttimesend varchar(8)=''
			  declare @difminsend int=-1
			  select top 1 @lasttimesend=savetime from tblCallResultSms
			  where saveDate=dbo.GetServerDate()
			  order by savetime desc
			  
			  if isnull(@lasttimesend,'')='' 
			    set @difminsend=100
              if @difminsend=-1
			    set @difminsend =dbo.DiffMin(@lasttimesend,dbo.GetServerTime())

		     if ((isnull(@id3,0)<>0 ) and ((@time1-@time3)<420) and(@difminsend)>7 )
			 begin
			   insert into tblSms (receiver,msgText)

			   select distinct  user05,'تعداد کاربران فعال صف'+' '+@queue+' '+'کم می باشد سریعا آنلاین شوید' from Contacts
			   left outer join ManageTaxi.dbo.Users on(user01=userid)
			   where ContDate>dbo.DateBeforeNext(-1,dbo.GetServerDate())
			   and len(isnull(user05,''))>9
			   and unauthorizedQue not like '%'+@queue+'%'
               union all
			   select   '09155026360','تعداد کاربران فعال صف'+' '+@queue+' '+'کم می باشد سریعا آنلاین شوید'
               union all
			   select   '09157559850','تعداد کاربران فعال صف'+' '+@queue+' '+'کم می باشد سریعا آنلاین شوید'
      --         union all
			   --select   '09155013271','تعداد کاربران فعال صف'+' '+@queue+' '+'کم می باشد سریعا آنلاین شوید'
	     --      union all
			   --select   '09156193802',concat('تعداد کاربران فعال صف',' ',@queue,' ','کم می باشد سریعا آنلاین')

		      INSERT INTO [dbo].[tblCallResultSms]
              ([saveDate]
               ,[savetime])
                VALUES
                (dbo.GetServerDate()
                ,dbo.GetServerTime())
			   end
		  end
		end


		declare @currentTime numeric(18,0) =  [dbo].[Node_DateTime2Timestamp](getUTCDate());
		declare @count int = 0;
		declare @count1 int = 0;

		WITH RecentCalls AS (
			select * from tblCallResult
			where 
			holdTime>13 
			and  @currentTime-startTime < 420
			and [queue] = @queue
			and queue in (select queueNumber from  tblQueueList)
		),NumberedCalls  as (
			SELECT
	        *,
	        ROW_NUMBER() OVER (ORDER BY id desc) AS rn
			FROM RecentCalls
		)
	
		select @count = sum(case when rn in (1,2,3) then 1 else 0 end) , @count1 = sum(case when rn in (1,2,3,4) then 1 else 0 end) from NumberedCalls
		where reason='ABANDON' 
		
	
		if(@count=3 and @count1 = 3)
		begin
			insert into tblSms (receiver,msgText)
			--select distinct  user05,concat('تعداد کاربران فعال صف',' ',@queue,' ','کم می باشد سریعا آنلاین شوید') from Contacts
			--left outer join ManageTaxi.dbo.Users on(user01=userid)
			--where ContDate>dbo.DateBeforeNext(-1,dbo.GetServerDate())
			--and len(isnull(user05,''))>9
			--and unauthorizedQue not like '%'+@queue+'%'
	  --      union all
			select   '09156193802',concat('تعداد کاربران فعال صف',' ',@queue,' ','کم می باشد سریعا آنلاین شویید')
	  --      union all
			--select   '09155026360',concat('تعداد کاربران فعال صف',' ',@queue,' ','کم می باشد سریعا آنلاین شویید')
	  --      union all
			--select   '09155013271',concat('تعداد کاربران فعال صف',' ',@queue,' ','کم می باشد سریعا آنلاین شوید')
		           
			INSERT INTO [dbo].[tblCallResultSms]
				([saveDate],[savetime])
				VALUES
				(dbo.GetServerDate(),dbo.GetServerTime())
			 
		end



	end
	select 1 as status
end







