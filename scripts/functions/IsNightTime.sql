Create function [dbo].[IsNightTime]()
RETURNS  tinyint
As
begin	


	declare @month int
	declare @hour int
	declare @Typ char(1)


    declare @startNightFirst int 
	declare @endNightFirst int 
	declare @startNightSecond int 
	declare @endNightSecond int


	declare @Hchar char(2)
	
	set @Hchar=substring(dbo.FN_MiladiToShamsi(   ( CONVERT(nvarchar, GETDATE(), 24))  ),6,2)
    
	SELECT @month =cast(@Hchar as int)  -- DATEPART(month, dbo.FN_MiladiToShamsi(GETDATE()));
	SELECT @hour = DATEPART(HOUR, GETDATE())
	



	select @startNightFirst =isnull(startNightFirst,0),
			@endNightFirst=isnull(endNightFirst,0),
			@startNightSecond=isnull(startNightSecond,0),
			@endNightSecond=isnull(endNightSecond,0)
	from Savabet		

	
	if @month>6
	begin
		--شش ماه دوم
		if @hour>=@startNightSecond or @hour<=@endNightSecond
		begin
			return 1;
		end
	end
	else
	begin
		--شش ماه اول
		if @hour>=@startNightFirst or @hour<=@endNightFirst
		begin
			return 1;
		end
	end  
  return 0

end

