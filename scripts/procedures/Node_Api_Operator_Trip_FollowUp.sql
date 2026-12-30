Create proc [dbo].[Node_Api_Operator_Trip_FollowUp]
@opCode int = -1,
@tripCode int ,
@voipId varchar(100) = null
		
As
Begin

    declare @IMEICar varchar(20)
    declare @GSMMob  varchar(11)
	declare @mobcar  varchar(11)
	declare @custMobile  varchar(11)
	declare @Taxicode int
	declare @Khodrocode int
	declare @maghsad  varchar(100)
	declare @MoshCode int
	declare @MoshName  varchar(100)
	declare @SendTime datetime2(7)
	declare @fromMin int
    declare @ToMin  int
    declare @dateNow datetime2(7)
    declare @BackStr varchar(250)
    declare @BackStatus int
	declare @isFinished tinyint
    set @BackStatus=0

	select @mobcar=mobcar,
	@GSMMob=MobGPS,
	@IMEICar=imei,
	@Taxicode=taxicode,
	@Khodrocode=KhodroCode,
	@maghsad=maghsad,
	@custMobile = mobile,
	@SendTime = dbo.Node_2DateTime(contDate,contTime),
	@MoshCode=EshCode,
	@isFinished = case when isnull(FinishTime,0) = '0' then 0 else 1 end,
	@MoshName=(select isnull(MoshName,0) MoshName from Moshtarek where MoshID=MoshCode )
	from contacts left outer join khodro on(id=KhodroCode)
	where contid=@tripCode
	

	declare @spendTime int = datediff(minute,@sendTime,getDate()) 
    if (@spendTime<7 or  @spendTime > 20 or @isFinished = 1)
    begin   
    
      set @BackStatus=-1
	  set @BackStr='این سفر در بازه پیگیری فرم قرار ندارد'
     
    end
	else
	begin

		declare @msg  varchar(max)  = concat('(',@opCode,') اخطار - فوریتاکسیران محترم؛
مسافر شما با واحد پشتیبانی تماس گرفته و اعلام نموده‌اند که هنوز در مبدأ حضور نیافته‌اید.هشدار:	لطفاً فوراً و بدون فوت وقت با مسافر تماس بگیرید و سریعا در مبدا مسافر حضور پیدا کنید. در صورت ثبت گزارش مجدد توسط مسافر و گذشتن زمان قانونی و عدم حضور به‌موقع شما در مبدأ، سیستم به‌صورت خودکار خودروی دیگری را اعزام خواهد کرد.خاطرنشان می‌سازد هرگونه تأخیر، مشمول ثبت قطعی نمره منفی در پرونده و کد نرم‌افزاری شما خواهد بود.لطفاً فوراً وضعیت سرویس خود را پیگیری فرمایید. ') 

		declare @roomCode uniqueidentifier 
		select @roomCode = rCode from tblChatRoom where roomType= 1 and refrenceCode = @Taxicode
		exec [dbo].[Node_Api_Core_Chat_Send] 1,@roomCode,@msg,'driver'

		--declare @msg2 varchar(max) = concat('{"type":0,"msg":',@msg,'}')
		--exec [dbo].[Node_Api_Core_Driver_Message_Send]
		--	@receiver=@Taxicode,-- taxicod
		--	@msgText=@msg2,
		--	@ttl = 120

		set @BackStatus=1
		set @BackStr='با موفقیت پیگیری شد'
     
	end
	

	declare @opResult int
	declare @caller varchar(50)
	declare @callResultId int = 0

	select
		@callResultId = id
		,@opResult = opResult
		,@caller =caller
	from  tblCallResult where 
	opCode = @opCode 
	and voiceId = @voipId 
	and dbo.Node_NormalizePhone(caller) = dbo.Node_NormalizePhone(@custMobile)
	order by id desc
	
	if(@opResult=10)
	begin
		select @callResultId = id from tblCallResult where
		opCode = @opCode 
		and caller = @caller
		and opResult is null 
		and startTime =answerTime 
		order by id desc
	end

	update tblCallResult set opResult = 4,tripCode = @tripCode,addResultTime = getDate() where id = @callResultId
	    
	insert into tblTripOpActions (opCode,actionTime,actionType,tripCode)
	values (@opCode,getDate(),5,@tripCode)
	
end


