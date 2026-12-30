Create proc [dbo].[Node_Api_Operator_ClassCity]
@opCode int,
@cityCode int
as
begin
	select classImage ,className,classDesc,classCode from  tblClassCity
	left outer join CarClass on classCode = classId
	where cityCode = @cityCode
end