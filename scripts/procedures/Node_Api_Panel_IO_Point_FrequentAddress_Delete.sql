
Create proc [dbo].[Node_Api_Panel_IO_Point_FrequentAddress_Delete]
 @companyCode int
,@userCode int 
,@frequentCode int

AS
BEGIN
	delete from  tblFrequentAddress
	where id = @frequentCode
end


