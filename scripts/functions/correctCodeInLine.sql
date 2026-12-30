create  FUNCTION [dbo].[correctCodeInLine] (@line varchar(5),@codeInline varchar(5))
RETURNS varchar(10)  AS  
BEGIN 
   Declare @Result varchar(15)
    set @Result=@codeInline

	declare @multyLine int
	declare @codeGenfirstNumber int
	declare @codeGenLineLen int
	declare @codeGenCodeLen int
	select @multyLine=isnull(MultyLineService,0),@codeGenfirstNumber=isnull(codeGenfirstNumber,0) 
	,@codeGenLineLen=isnull(codeGenLineLen,0),@codeGenCodeLen=isnull(codeGenCodeLen,0) from savabet
	if @multyLine=1 
	   begin
	     
		declare @codestr varchar(5)
		declare @LineIdstr varchar(5)
		set @codestr=ltrim(rtrim(@codeInline))
		set @LineIdstr=ltrim(rtrim(@line))
		WHILE len(@codestr)<@codeGenCodeLen
        BEGIN
           set @codestr='0'+@codestr
        END
		WHILE len(@LineIdstr)<@codeGenLineLen
        BEGIN
           set @LineIdstr='0'+@LineIdstr
        END
		set @Result=cast(@codeGenfirstNumber as varchar(1))+@LineIdstr+@codestr
	end
	
  Return  isnull(@Result,'') 

END
