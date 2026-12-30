Create  FUNCTION [dbo].[Node_UniqDriverCodeToDriverCode] (@uniqDriverCode int)
RETURNS varchar(20)  AS  
BEGIN 
  Declare @Result int
    declare @preCodeDriver int 
	declare @preCodeDriverStr varchar(10)
	declare @uniqDriverCodeStr varchar(10)
	set @Result=@uniqDriverCode
	declare @preCodeDriverLen int

    select top 1  @preCodeDriver =preCodeDriver
	from CarKhat
	left outer join Khat on(Khat.KhCode=CarKhat.KhatId)
    where Khat2=@uniqDriverCode   
	and len(rtrim(isnull(CarKhat.ToDate,'')))<10
	order by FromDate desc
	if isnull(@preCodeDriver,0)<>0 
	begin
	  set @preCodeDriverStr=cast(@preCodeDriver as varchar(10))
	  set @uniqDriverCodeStr=cast(@uniqDriverCode as varchar(10))
	  if @uniqDriverCode>@preCodeDriver 
	  begin
	     set @preCodeDriverLen=len(@preCodeDriverStr)
		 set @Result=SUBSTRING(@uniqDriverCodeStr,(@preCodeDriverLen+1),(len(@uniqDriverCodeStr)-@preCodeDriverLen))
	  end
	end

    Return  isnull(@Result,0) 
END

