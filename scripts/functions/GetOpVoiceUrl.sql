Create function [dbo].[GetOpVoiceUrl] (@taxocode int)
RETURNS varchar(300)  AS  
BEGIN 
  declare @Result varchar(300)
    declare @isVoiceEnable int

  select @Result=opVoiceUrl ,
  @isVoiceEnable=   isOpVoiceEnable 
	from Savabet
  Return case when @isVoiceEnable = 0 then '' else  isnull(@Result,'') end

END