Create proc [dbo].[Node_Api_Panel_Comppany_Lines_View]
@userCode int,
@companycode int=1
as
begin
	select KhCode as lineId
	,KhName as lineName
	from Khat
	where companyCode=@companycode 
	and isnull(activeLogin,0)=1
end


