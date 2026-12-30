Create FUNCTION [dbo].[Node_FindStFirstPriority] (@stCode int,@eshCode int,@carClass int=null,@ignore varchar(2000)='',@gender int = -1,@tripCode int=0)  
RETURNS Varchar(100)
AS  
BEGIN 
	declare @taxiCode int
	declare @t1 varchar(10)
	declare @t2 varchar(10)
	declare @maxId int
	declare @t3 datetime2(7)


	--لیست رانندگان در ایستگاه
	SELECT DISTINCT top 1 @taxiCode = taxiCode,
	@t1 = MAX(StrIndate),
	@t2 = MAX(StrInTime),
	@t3 = MAX(regTime),

	@maxId = Max(StRId)
	FROM StRegisterTemp 
	left outer join CarKhat on StRegisterTemp.TaxiCode = CarKhat.Khat2
	left outer join Khodro on Khodro.Id = CarKhat.CarId
	where  StationCode = @stCode
	and StrOutDate is null
	--فیلتر کردن تاکسی برای مشترک
	and TaxiCode not in (select carCode from EshLockCar 
						  where EshCode = @eshCode)
	-- حذف رانندگان بر اساس ورودی
	and TaxiCode not in (select [value] from string_split(@ignore,','))
	--محاسبه اخرین زمان اخرین سفر اعزام شده 
	and TaxiCode not in (select 
							taxicode
							from ContactsTemp 
							where [status]=1 
							and ContDate= dbo.FN_MiladiToShamsi(GETDATE()) 
							and dbo.DiffMin(SendTime,convert(char(8),CONVERT(time,GETDATE())) )<dbo.GetTimeStopSendService())	
	--بررسی کلاس خودرو
	and ( isnull(@carClass ,0)=0 or isnull(Khodro.CarClass,0) = isnull(@carClass ,0))
	--تعیین جنسیت 
	and (isnull(@gender,-1)=-1 or dbo.[Node_FindGenderBySmartCode](smartCode)=@gender)
	-- راننده حتما باید در زیر مجموعه یک شرکت باشد
	and StRegisterTemp.companyCode is not null
	and dbo.checkIsValidTraffical(dbo.Node_DriverCode2CarCode(taxiCode),@tripCode)=1

	and dbo.Node_DriverHaveTripAccessibility(@tripCode,taxiCode) = 1
	GROUP BY taxiCode 
	ORDER BY MAX(regTime),Max(StRId)

	Return cast (@taxiCode as varchar(100))

END
 

