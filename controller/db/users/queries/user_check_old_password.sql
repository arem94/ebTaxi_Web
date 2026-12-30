if(
    exists (
            select  1 from 
                (
                select top 1 * from  ManageTaxi.dbo.userPassword
                where userCode = @userCode
                order by id desc
                ) as a 
            where dbo.Node_Decrypt(password) = @oldPassword
            )
)
    select 1 as status
else
    select 0 as status