
Create PROCEDURE [dbo].[Node_Api_Panel_IO_Point_Authentication]
@phoneNumber nvarchar(15)
AS
BEGIN

	declare @code int
	set @code = cast(RAND()*(10000-1000)+1000 as int)
	
	declare @saveDate datetime2(7)
	declare @tempCode  nvarchar(10)
	
	select top 1 @tempCode=vCode,
	@saveDate = saveDate
	from [tblValidation]
	where phoneNumber = @phoneNumber 
	and isnull(isExpire,0)=0
	order by vId desc

	if(datediff(MINUTE,@saveDate,getutcdate())<15  )
	begin 
		set @code = @tempCode
	end


	declare @allowReqAfterSecound int = 60
	if(	datediff(SECOND,@saveDate,getutcdate())<@allowReqAfterSecound  )
	begin 
		set @code = ''
	end
	else
	begin
		INSERT INTO [dbo].[tblValidation]
           ([phoneNumber]
           ,[saveDate]
           ,[vCode])
		VALUES
		       (@phoneNumber
		       ,GETUTCDATE()
		       ,@code)

		INSERT INTO [dbo].[SmsIrancel]
           ([SmsTaxi]
           ,[SmsmMob]
           ,[SaveDate]
           ,[SaveTime]
           ,[SmsText])
		VALUES
           (0
           ,@phoneNumber
           ,dbo.FN_MiladiToShamsi(GETDATE())
           ,convert(char(8),CONVERT(time,GETDATE())) 
           ,@Code
             )
	
	end

	select 
	@phoneNumber as phoneNumber,
	STUFF(@phoneNumber,7,3, '***') as phoneNumberHashed,
	@allowReqAfterSecound as allowReqAfterSec,
	@code as verifyCode


END
