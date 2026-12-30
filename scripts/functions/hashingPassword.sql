
Create FUNCTION [dbo].[hashingUsername] (@userCode numeric(18,0))
RETURNS Varchar(100)  AS  
BEGIN 
   Return ((@userCode*2)+13)*63 +1384
 	
END
GO
Create   FUNCTION [dbo].[dehashingUsername] (@username numeric(18,0))
RETURNS int  AS  
BEGIN 
   Return (((@username-1384)/63)-13)/2
 	
END

GO

Create FUNCTION [dbo].[hashingPassword] (@userCode numeric(18,0))
RETURNS Varchar(100)  AS  
BEGIN 
   Return ((@userCode+@userCode)*17+352)*14
 	
END

GO
Create   FUNCTION [dbo].[dehashingPassword] (@username numeric(18,0))
RETURNS int  AS  
BEGIN 
   Return (((@username/14)-352)/17)/2  
 	
END

