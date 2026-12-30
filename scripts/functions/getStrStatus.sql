Create function [dbo].[getStrStatus](@status int)
returns  varchar(100) as
begin 
	declare @strStatus nvarchar(100) = ''

	set @strStatus = (case 
	when @status=0 then 'اعزام نشده'  
	when @status=1 then 'اعزام شده' 
	when @status=6 then 'كنسل شده' 
	when @status=2 then 'رزرو شده'  
	when @status=3 then 'برگشت فرم'  
	when @status=4 then 'برگشت فرم' 
	when @status=7 then 'تقاضاي اتصال' 
	when @status=8 then 'ارسال به بيسيم'   
	when @status=9 then 'انجام اتصال' 
	when @status=10 then 'جهت ويرايش' 
	when @status=11 then 'بايگاني'  
	when @status=12 then 'تقاضاي تماس براي تاكسيران'  
	when @status=13 then 'انجام اتصال' 
	when @status=17 then 'کنسل به دليل عدم قبول توسط سيستم' 
	when @status=18 then 'کنسل توسط ميهمان به دليل تاخير در يافتن راننده' 
	end)
	return @strStatus
end