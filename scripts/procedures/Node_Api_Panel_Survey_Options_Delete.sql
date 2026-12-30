Create proc  [dbo].[Node_Api_Panel_Survey_Options_Delete]
@id int 
as
begin
	update RatingItems set isArchive = 1 where rId = @id
	select 'با موفقیت غیر فعال شد' as msg
end

