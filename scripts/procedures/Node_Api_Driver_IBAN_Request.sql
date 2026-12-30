Create procedure [dbo].[Node_Api_Driver_IBAN_Request]
@nationalCode varchar(10),
@iban varchar(26),
@accountName varchar(50)
as
BEGIN
   	declare @driverDeviceId varchar(17) 
   	declare @driverId int
	declare @companyCode int
	declare @driverPhone nvarchar(15)
	declare @_iban varchar(26)
    set @nationalCode = [dbo].[NormalizedNationalCode](@nationalCode)
    select @driverId=ParNo,@driverPhone = Mobile,@_iban = sheba from Drivers where NatCode=@nationalCode



   	if isnull(@driverId,0)=0 
    	set @nationalCode='0'

	if @nationalCode<>'0'
	begin
    	declare @codeNotEmpty int
		declare @carCode int
		declare @driverCode int

    	set @codeNotEmpty=0

		select @codeNotEmpty=drvCarAutoId,@carCode = carCode,@driverDeviceId = deviceId from DrvCar 
		where DrvCode=@driverId 
		   and len(isnull(ToDate,''))<>10
		   and carCode is not null
    	order by FromDate desc

    	if isnull(@codeNotEmpty,0)=0
		  set @nationalCode='0' 


		select @driverCode=khat2,@companyCode = companyCode from CarKhat
		left outer join Khat on khCode = khatId
		where CarId = @carCode and len(isnull(todate,''))<>10 order by FromDate desc
    end

	declare @allowChangeDeviceDriver int = 1
	select @allowChangeDeviceDriver = isnull(allowChangeDeviceDriver,1) from Savabet
	
	if (@nationalCode <> '0')
	begin

		if(isnull(@driverCode,0)<>0)
		begin
			if(@_iban = @iban)
			begin
				select  'با موفقیت ثبت گردید' as msg,
						1 as status
			end
		
			else
			begin
				declare @code int
				set @code = cast(RAND()*(10000-1000)+1000 as int)

				declare @saveDate datetime2(7)
				declare @tempCode  nvarchar(10)

				select top 1 @tempCode=vCode,
				@saveDate = saveDate
				from [tblValidation]
				where phoneNumber = @nationalCode 
				and isnull(isExpire,0)=0
				order by vId desc

				if(datediff(MINUTE,@saveDate,getutcdate())<15  )
				begin 
					set @code = @tempCode
				end

				declare @allowReqAfterSecound int = 60
				if(	datediff(SECOND,@saveDate,getutcdate())<@allowReqAfterSecound  )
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
					       (@nationalCode
					       ,GETUTCDATE()
					       ,@code
						   ,(select @nationalCode as nationalCode,
							@iban as iban,
							@driverCode as driverCode ,
							@carCode as carCode,
							@driverPhone as mobile,
							@companyCode as companyCode
							for json path ,without_array_wrapper)
						   )
				
					select @driverPhone as phoneNumber,
					STUFF(@driverPhone,7,3, '***') as phoneNumberHashed,
					@allowReqAfterSecound as allowReqAfterSec,
					@code as verifyCode,
					2 as status
				end
			end
		end
		else
		begin
				select 
				-1 as status	
				,'اطلاعات کاربری ناقص میباشد' as msg
		end
	end
	else
	begin
	   select 0 as status,'کاربری با این مشخصات یافت نشد' as msg
	end
END

