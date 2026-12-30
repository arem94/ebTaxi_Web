Create  proc [dbo].[Node_Api_Panel_Complaint_Types_View]
@userCode int
as
begin
	select sheKtypeId as typeId
	,ShektypeSharh as typeName
	from ShekTypes
end