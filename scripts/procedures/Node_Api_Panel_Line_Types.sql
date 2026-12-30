Create proc [dbo].[Node_Api_Panel_Line_Types]
@userCode int
AS
BEGIN
	select typeId,typeName from  tblLineType
end
