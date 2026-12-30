Create procedure [dbo].[Node_Api_Operator_ComplaintView]
@tripCode int ,
@opCode int
as
BEGIN

select 
isnull(ShekDate,'') as callDate,
isnull(ShekTime,'') as callTime,
isnull(Sheksharh,'') as compliantDesc,
isnull(ShektypeSharh,'') as compliantTypeStr,
isnull(LmoshName,'') custName,
isnull(LmoshTel,'') as custTel,
isnull(ShMob,'') as custMobile,
isnull(ResTozih,'') as resultDesc,
(case when result = 1 then 'در حال بررسی'  
	  when result = 3 then 'بررسی شده' 
	  else 'سایر'  end) as resultStatusStr,
isnull(result,'') as resultStatus,
isnull(UserInsert,'') as Peygirikonande,
isnull(UserPeygiri,'') as followUpBy,
isnull(ShekDateMain,'') complaintDate
from Shekayat 
left outer join ShekTypes on sheKtypeId = ShekCode
where tripCode = @tripCode
END
