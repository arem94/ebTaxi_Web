Create FUNCTION [dbo].[Node_TimeIsInBound](@startHour int,@endHour int)
RETURNS int
BEGIN
	declare @currentHour int
	declare @result int = 0 

	set @currentHour = DATEPART(HOUR, GETDATE());
	if(@startHour < @endHour)
	begin
		if(@startHour<@currentHour and @endHour>@currentHour)
		begin
			set @result = 1
		end
	end
	if(@startHour > @endHour)
	begin
		if(@currentHour>@startHour or @currentHour<@endHour)
		begin
			set @result = 1
		end
	end

	RETURN @result;
END;
