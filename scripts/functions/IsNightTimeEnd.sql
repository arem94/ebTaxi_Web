Create function [dbo].[IsNightTimeEnd](@startNight int ,@endNight int)
RETURNS  tinyint
As
begin	
    declare @res tinyint=0

    declare @curTime char(8)    
	declare @timeInt int

	set @curTime=dbo.GetServerTime()
	set @timeInt=cast(SUBSTRING(@curTime,1,2)  as int)
	if ((@timeInt>=@startNight) or (@timeInt<=@endNight)) 
	  set @res= 1
    else
      set @res=0
	
	
	return @res

end

