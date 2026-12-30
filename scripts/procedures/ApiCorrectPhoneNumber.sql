Create  proc [dbo].[ApiCorrectPhoneNumber]
@Phone varchar(20)=''
as
BEGIN
   select dbo.RemoveFirstZero(@Phone) as phone
END

