Create function [dbo].[Node_TurnReasonStr] (@reasonTurn int,@opChangeTurn int = null)
returns varchar(100) 
as
begin


  declare @status varchar(100) = ''		
  select 
  @status = case 
  when @reasonTurn=1 --cancel
  then 'نوبت صف'  
  when @reasonTurn=2 
  then 'برگشت نوبت(قطعی GPS)'
  when @reasonTurn=3 or @reasonTurn=8 or @reasonTurn=9 or @reasonTurn=10 or @reasonTurn=11
  then 'لغو سفر'
  --10 = کنسل اپراتور
  --9 = کنسل راننده (نمیتوانم انجام دهم
  --8 = کنسل از ویپ
  --3 = کنسل از پنل
  when @reasonTurn=5 
  then 'جابجای ایستگاه اشتباه'
  when @reasonTurn=6 or  @reasonTurn=7 
  then concat('جابجای توسط اپراتور',@opChangeTurn)
  else 'نامشخص' end

  return @status

end