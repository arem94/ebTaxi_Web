Create proc [dbo].[Node_Api_Panel_Survey_Options_View]
@type tinyint 
as
begin
	select rName as [name],rType as [type],rId as [id],isNull(isArchive,0) as isArchive from RatingItems
	where rType = @type
end
