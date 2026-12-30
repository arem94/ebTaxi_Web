GO
Create procedure [dbo].[Node_Api_Driver_Support_Request]
 @driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
AS
BEGIN

	declare @count1 int
	--select * from tblSupportRequest
--	select count(*) from  tblSupportRequest where driverCode = @driverCode and tripCode is null and CAST(re AS DATE) = CAST(GETDATE() AS DATE); 
	
	select @count1=count(*) from  tblSupportRequest where driverCode = @driverCode and  CONVERT(date,GETDATE())= CONVERT(date,reqTime) 
	if isnull(@count1,0)<4 
	begin
	  insert into dbo.tblSupportRequest (reqTime,driverCode,carCode,smartCode) values (getDate(),@driverCode,@carCode,@smartCode)
	  select 1 as status,'درخواست شما با موفقيت ثبت شد با شما تماس گرفته خواهد شد' as msg
    end
	else
	begin
	  select 0 as status,' همکار گرامی حداکثر درخواست پشتیبانی روزانه 3 بار می باشد درصورت نیاز به پشتیبانی بیشتر از گزینه پشتیبانی تلفنی استفاده نمائید' as msg
	end
end     
