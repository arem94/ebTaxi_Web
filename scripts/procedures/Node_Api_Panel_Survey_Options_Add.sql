Create proc [dbo].[Node_Api_Panel_Survey_Options_Add]
@type tinyint ,
@name varchar(50),
@id int = null
as
begin
	if(isnull(@id,-1)<>-1)
	begin
		update RatingItems set rName=@name,isArchive=0 where rId = @id
		select 'با موفقیت ویرایش شد' as msg
	end
	else
	begin
		select @id = max(rId)+1 from RatingItems 
		insert into RatingItems (rName,rType,rId) values
		(@name,@type,@id)
		select 'با موفقیت افزوده شد' as msg
	end
end
