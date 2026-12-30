
create FUNCTION [dbo].[SecondToTime] (@timeInt int)  
RETURNS varchar(8)
AS  
BEGIN 
  DECLARE @time  varchar(8)
  
  declare @hour int
  declare @min int
  declare @sec int

  declare @hourChar varchar(2)
  declare @minChar varchar(2)
  declare @secChar varchar(2)

  declare @mandeTime int
  set @mandeTime=@timeInt

  if @timeInt>=86400
  begin
    set @time='23:59:59'
  end
  else
  begin
    set @hour =@timeInt/3600
	set @mandeTime=@mandeTime-(@hour*3600)
    set @min=@mandeTime/60
	set @mandeTime=@mandeTime-(@min*60)
    set @sec=@mandeTime
	
	if @hour>9
	  set @hourChar=cast(@hour as varchar(2))
     else
	  set @hourChar='0'+cast(@hour as varchar(1))

	if @min>9
	  set @minChar=cast(@min as varchar(2))
     else
	  set @minChar='0'+cast(@min as varchar(1))

	if @sec>9
	  set @secChar=cast(@sec as varchar(2))
     else
	  set @secChar='0'+cast(@sec as varchar(1))

    set @time=@hourChar+':'+@minChar+':'+@secChar
  end
 Return @time
END




