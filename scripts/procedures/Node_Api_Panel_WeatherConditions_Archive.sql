Create proc [dbo].[Node_Api_Panel_WeatherConditions_Archive]
@wId int,
@userCode int
AS
BEGIN
	update tblWeatherConditions set [archiveTime] = GetDate(),[archivedBy]=@userCode where wId = @wId
	select 1 as status ,'با موفقیت ارشیو شد' as msg
end


