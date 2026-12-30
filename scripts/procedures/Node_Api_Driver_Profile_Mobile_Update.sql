Create procedure [dbo].[Node_Api_Driver_Profile_Mobile_Update]
@mobile varchar(11),
@driverCode int,
@smartCode int,
@carCode int
as
BEGIN
  
	declare @code int
	set @code = cast(RAND()*(10000-1000)+1000 as int)

	declare @saveDate datetime2(7)
	declare @tempCode  nvarchar(10)

	select top 1 @tempCode=vCode,
	@saveDate = saveDate
	from [tblValidation]
	where phoneNumber = @mobile 
	and isnull(isExpire,0)=0
	order by vId desc

	if(datediff(MINUTE,@saveDate,getutcdate())<15  )
	begin 
		set @code = @tempCode
	end

	declare @allowReqAfterSecound int = 60
	if(datediff(SECOND,@saveDate,getutcdate())<@allowReqAfterSecound)
	begin 
		select -1 as status,'ارسال پیامک تایید پس از 60 ثانیه' as msg
	end
	else
	begin
		INSERT INTO [dbo].[tblValidation]
		   ([phoneNumber]
		   ,[saveDate]
		   ,[vCode]
		   ,[moreInfo])
		VALUES
		       (@mobile
		       ,GETUTCDATE()
		       ,@code
			   ,(select 
				@smartCode as smartCode,
				@driverCode as driverCode ,
				@carCode as carCode
				for json path ,without_array_wrapper)
			   )

		select @mobile as phoneNumber,
		STUFF(@mobile,7,3, '***') as phoneNumberHashed,
		@allowReqAfterSecound as allowReqAfterSec,
		@code as verifyCode,
		1 as status
	end
END