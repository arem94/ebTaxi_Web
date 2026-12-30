Create FUNCTION [dbo].[Node_GetVoiceUrl](@voipId varchar(100),@type int = 0)
returns varchar(500) as
begin 
	declare @Result varchar(500)
	select @Result=concat(opVoiceUrl,@voipId)
	from Savabet
	return @Result
end

