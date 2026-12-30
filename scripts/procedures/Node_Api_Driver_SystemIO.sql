Create proc [dbo].[Node_Api_Driver_SystemIO]
 @driverCode int =0
,@smartCode int = 0
,@carCode int = 0
,@companyCode int=1
,@status int = 0
AS
BEGIN
	declare @backStatus int = -1
	if  @Status=1 
	begin
		declare @contid int = 0  
		
		select @contid=count(*) from  tblActiveDriver where DriverCode = @driverCode and isActive = 1
		
		update [dbo].[tblActiveDriver] set isActive = 1,enterTime=getDate() where driverCode = @driverCode and smartCode =@smartCode

		if isnull(@contid,0)=0 
		begin
			insert into EXDriver(ExDate,DrCode,StartTime,UserEnter)
			values(dbo.FN_MiladiToShamsi(GETDATE())
			 ,@driverCode
			 ,convert(char(8),CONVERT(time,GETDATE())) 
			 ,0)
		end
		set @backStatus = 1
	end
	else
	if  @Status=0 
	begin
		update [dbo].[tblActiveDriver] set isActive = 0 where driverCode = @driverCode and smartCode =@smartCode

		exec Node_Api_Driver_StationIO @driverCode,@smartCode,@carCode,null,0,@companyCode
		update EXDriver set EndTime=convert(char(8),CONVERT(time,GETDATE())) 
		where EndTime is null and ExDate=dbo.FN_MiladiToShamsi(GETDATE())
		and DrCode=@driverCode
		set @backStatus = 0
	end
  return  @backStatus
END