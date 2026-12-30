Create function [dbo].[GetTripStatusStr] (@tripCode int)
returns varchar(100) 
as
begin
  declare @statusStr varchar(100) = ''		
  declare @status int = 0		
  set @status = dbo.GetTripStatus(@tripCode)
  
  declare @isOpReview int
  select @isOpReview = count(*) from  tblSupportRequest where tripCode = @tripCode and driverCode is null and finishedTime is null

  set 
  @statusStr = case 
  when @status=-1 --cancel
  then 'لغو شده'  
  when @status=-2 --not find
  then 'بدون سفر' 
  when @status=0 --waiting
  then 'در انتظار قبول راننده'  
  when @status=2  --finished
  then 'اتمام یافته'
  when @status=1  -- driverAccept
  then 'راننده در حال حرکت به سمت مسافر' 
  when @status=3   -- driverAccept
  then 'در حال سفر به سمت مقصد' 
  when @status=4   -- driverAccept
  then 'راننده رسید و منتظر شماست' 
   when @status=40   -- driverAccept
  then 'سفر رزرو شده است' 
  End  

  if(@isOpReview>0)
	set @statusStr = @statusStr + ' (در حال بررسی سفر)'
  
  return @statusStr

end