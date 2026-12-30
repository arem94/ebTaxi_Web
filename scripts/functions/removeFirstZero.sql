Create FUNCTION [dbo].[RemoveFirstZero](@var varchar(20))
RETURNS  varchar(20)  AS  
BEGIN 
	declare  @temp varchar(20) = '' 

	if(rtrim(ltrim(@var))<>'')
	begin
		set @temp = cast(cast(@var as numeric(18,0)) as varchar(20))
		if substring(@temp,0,3)='98'
			set @temp = substring(@temp,3,len(@temp))
		
		
		declare @pish varchar(5) 
		select  @pish=PerCodeCity from savabet
		
		set @pish = ltrim(rtrim(@pish))
		set @pish = cast(cast(@pish as numeric(18,0)) as varchar(20))
		if substring(@temp,0,3)=@pish
			set @temp = substring(@temp,len(@pish)+1,len(@temp))
	end
	return @temp
END

