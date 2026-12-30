Create FUNCTION [dbo].[Node_isDriverLock_BySmartCode]  (@smartCode int)
RETURNS int  AS  
BEGIN 

	declare @lockStatus int
    declare @lockdescription varchar(100)
	declare @today varchar(10) = dbo.FN_MiladiToShamsi(GETDATE())
	declare @thisTime varchar(8) =convert(char(8),CONVERT(time,GETDATE()))

	--گرفتن وضعیت قفل بودن راننده
    select top 1 @lockStatus=TLId,@lockdescription=isnull(TLSharh,'') from LockTaxi 
	where (smartCode=@smartCode or dbo.Node_Smartcode2DriverCode(@smartCode ) = TLCode )
    and TLArc=0 and LType=1
    and (TLFromDate<@today or (TLFromDate=@today and TLFromTime<@thisTime) )
    and (TLToDate>@today or(TLToDate=@today  and TLToTime>@thisTime ))
	if isnull(@lockStatus,0)<>0 
	  set @lockStatus=1
    else
	  set @lockStatus=0

	return @lockStatus
END


