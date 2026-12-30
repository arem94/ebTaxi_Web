Create proc [dbo].[Node_Api_Operator_Service_Speeds]
@opCode int
AS
BEGIN

	select 0 as [value] , 'عادی'  as [name]
	union all
	select 1 as [value] , 'سریع'  as [name]
	union all
	select -1 as [value] , 'به صرفه' as [name]

END
