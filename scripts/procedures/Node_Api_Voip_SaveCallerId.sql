Create proc [dbo].[Node_Api_Voip_SaveCallerId]
@phone varchar(20)=''
,@userId int
,@uuid varchar(32)
,@queueNum varchar(30) = ''
,@type varchar(30) = Null
AS
BEGIN
    declare @num2 varchar(20)
    set @num2=@Phone;
	declare @cityCode varchar(3)

	select @cityCode=ltrim(rtrim(PerCodeCity)) from savabet

    if len(@cityCode)=3 
	  set @cityCode=SUBSTRING(@cityCode,2,2)

	if (substring(@num2,1,6)='0098'+@cityCode)
	begin
	   set @num2=substring(@num2,7,len(@num2)-6)
	end
	if (substring(@num2,1,5)='+98'+@cityCode)
	begin
	   set @num2=substring(@num2,6,len(@num2)-5)
	end
	if (substring(@num2,1,4)='0098')
	begin
	   set @num2=substring(@num2,5,len(@num2)-4)
	end
	if (substring(@num2,1,3)='0'+@cityCode)
	begin
	   set @num2=substring(@num2,4,len(@num2)-3)
	end
	if (substring(@num2,1,2)=@cityCode)
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,3)='+98')
	begin
	   set @num2=substring(@num2,4,len(@num2)-3)
	end
	if (substring(@num2,1,2)='00')
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,2)='98')
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,1)='0')
	begin
	   set @num2=substring(@num2,2,len(@num2)-1)
	end

   declare @user int

    select @user=userId from UsersCallerId  where userId=@userId

	declare @before numeric(18,0)

	set @before = dbo.Node_DateTime2Timestamp(dateAdd(minute,-15,getUTCDate()))
	update tblCallResult set opResult = 10,addResultTime = getDate() where opCode =@userId and caller = @num2 and opResult is null  and startTime > @before

	if (isnull(@user,0)<>0)
	begin
       update UsersCallerId set telNo=@num2
       ,saveDate=dbo.FN_MiladiToShamsi(GETDATE())
       ,saveTime=convert(char(8),CONVERT(time,GETDATE()))
	   ,voipId=@uuid
	   ,queueNum = @queueNum
	   ,[type] = @type
        where userId=@userId
	end
	else
	begin
        INSERT INTO UsersCallerId (userId ,telNo,saveDate,saveTime,voipId,queueNum,[type]) values(@userId
        ,@num2
       ,dbo.FN_MiladiToShamsi(GETDATE())
       ,convert(char(8),CONVERT(time,GETDATE()))
	   ,@uuid
	   ,@queueNum
	   ,@type

       )
	end

    INSERT INTO UsersCallerIdLogs (userId ,telNo,saveDate,saveTime,voipId,queueNum) values(@userId
    ,@num2
    ,dbo.FN_MiladiToShamsi(GETDATE())
    ,convert(char(8),CONVERT(time,GETDATE()))
	,@uuid
	,@queueNum
    )


	select 1 as [status],'' as msg 

END

