Create procedure [dbo].[Node_Api_Customer_ComplaintView]
@tripUUID UniqueIdentifier = null,
@phoneNumber varchar(11),
@userCode int
as
BEGIN


declare @tripCode int
select @tripCode = contid from Contacts where uuid = @tripUUID

select 
isnull(Sheksharh,'') as compliantDesc,
isnull(ShektypeSharh,'') as compliantTypeStr,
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
where ( tripCode = @tripCode )
or ( @tripUUID is null and ShMob = dbo.RemoveFirstZero(isnull(@phoneNumber,'')))
END
