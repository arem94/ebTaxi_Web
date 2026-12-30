
Create proc [dbo].[Node_Api_Operator_CarClass]
    @opCode int=0
AS
BEGIN

	select className,classImage,classDesc,isDefault,classId from CarClass
	where isActive = 1
	order by isDefault 
END