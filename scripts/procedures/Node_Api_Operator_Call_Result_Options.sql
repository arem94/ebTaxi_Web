Create proc [dbo].[Node_Api_Operator_Call_Result_Options]
@opCode int=-1
As
Begin

	select * from  tblCallResultOptions   
	where isnull(isActive,1) = 1
	order by optionId asc

end
