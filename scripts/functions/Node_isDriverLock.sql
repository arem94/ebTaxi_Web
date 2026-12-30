Create FUNCTION [dbo].[Node_isDriverLock]  (@driverCode int)
RETURNS Varchar(100)  AS  
BEGIN 

	declare @lockStatus int
    declare @lockdescription varchar(100)

	--گرفتن وضعیت قفل بودن راننده
    select top 1 @lockStatus=TLId,@lockdescription=isnull(TLSharh,'') from LockTaxi where TLCode=@driverCode
    and TLArc=0 and LType=1
    and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
    and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
    or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
    and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
	
	if isnull(@lockStatus,0)<>0 
	  set @lockStatus=1
    else
	  set @lockdescription=NULL

	return @lockdescription
END