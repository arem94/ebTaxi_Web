Create FUNCTION [dbo].[Node_FindStFirstPriority_StRegId] (@stCode int,@eshCode int,@carClass int=null,@ignore varchar(2000)='')  
RETURNS int
AS  
BEGIN 
	declare @stRID int

	declare @t1 varchar(10)
	declare @t2 varchar(10)
	declare @t3 datetime2(7)


	--لیست رانندگان در ایستگاه
	SELECT DISTINCT top 1 
	@stRID = MAX(StRegisterTemp.StRId),
	@t1 = MAX(StrIndate),
	@t2 = MAX(StrInTime) ,
	@t3 = MAX(regTime)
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
	and TaxiCode not in (select 
							taxicode
							from ContactsTemp 
							where [status]=1 
							and ContDate= dbo.FN_MiladiToShamsi(GETDATE()) 
							and dbo.DiffMin(SendTime,convert(char(8),CONVERT(time,GETDATE())) )<dbo.GetTimeStopSendService())	
	and ( isnull(@carClass ,0)=0 or isnull(Khodro.CarClass,0) = isnull(@carClass ,0))
	and StRegisterTemp.companyCode is not null

	GROUP BY taxiCode 
	ORDER BY MAX(regTime)

	Return @stRID
END
 
