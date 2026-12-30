Create PROCEDURE [dbo].[Node_Api_Operator_Report_Chart] (@opCode int)
AS 
BEGIN

	SELECT V as [date],dbo.GetOpCountCallAnswer(V,@opCode) as [count] 
	FROM (
	  VALUES 
	  (dbo.DateBeforeNext(-6,dbo.getserverdate())),
	  (dbo.DateBeforeNext(-5,dbo.getserverdate())),
	  (dbo.DateBeforeNext(-4,dbo.getserverdate())),
	  (dbo.DateBeforeNext(-3,dbo.getserverdate())),
	  (dbo.DateBeforeNext(-2,dbo.getserverdate())),
	  (dbo.DateBeforeNext(-1,dbo.getserverdate())),
	  (dbo.getserverdate())
	) [1] (V) 

end
