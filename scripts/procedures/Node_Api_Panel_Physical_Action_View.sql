Create proc [dbo].[Node_Api_Panel_Physical_Action_View]
@stCode int,
@companyCode int,
@userCode int
as
begin
	select 
		[id] as actionCode,
		[title],
		[desc],
		[actionUrl],
		[stCode] 
	from tblPhysicalActions 
	left outer join Stations on stCode = stId
end