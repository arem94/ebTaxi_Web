Create proc [dbo].[Node_Api_Panel_IO_Point_FrequentAddress_Add]
 @companyCode int 
,@userCode int  
,@stCode varchar(max)
,@lineCode int = null
,@title varchar(50)
,@fullAddress Varchar(500) = null
,@lat numeric(18,6)
,@lng numeric(18,6)
,@frequentCode int = null
AS
BEGIN

	if(isnull(@frequentCode ,-1)=-1)
	begin
		insert into tblFrequentAddress (title,fullAddress,lat,lng,addedBy,lineCode,stCode) 
		values (@title,@fullAddress,@lat,@lng,@userCode,@lineCode,@stCode)
	end
	else
	begin
		update tblFrequentAddress set title=@title
		,fullAddress=@fullAddress
		,lat = @lat
		,lng = @lng 
		,stCode = @stCode
		where id =@frequentCode
	end
end




