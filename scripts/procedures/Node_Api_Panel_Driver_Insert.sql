Create  proc [dbo].[Node_Api_Panel_Driver_Insert]
@firstName nvarchar(50),
@lastName nvarchar(50),
@natCode nvarchar(10),
@smartCode int,
@fatherName  nvarchar(50),
@birthDate datetime2(7),
@birthCert nvarchar(10),
@birthPlace nvarchar(50),
@education int,
@mobile nvarchar(15),
@tel nvarchar(30),
@gender SmallInt,
@married tinyint,
@addr nvarchar(150),
@zipCode nvarchar(10),
@bankName nvarchar(20),
@bankAccNum nvarchar(20),
@bankIBAN nvarchar(30),
@bankCardNum nvarchar(30),
@dlNum varchar(20),
@dlPlace varchar(30),
@dlIssueDate  datetime2(7),
@dlDuration tinyint,
@dutyStatus tinyint,
@dutyCardNum varchar(16),
@dutyEndDate datetime2(7),
@dutyIsaar varchar(50),
@dutyIsaarPercent int,
@dlHearing tinyint,
@dlGlasses tinyint,
@RFID varchar(20) 

as
begin
		declare @count int
		select @count = count(*) from Drivers where ParNo = @smartCode
		if(@count=0)
		begin
			if(isnull(@smartCode,0)=0)
				select @smartCode = isnull(max(parno),0)+1 from Drivers
			begin try
				INSERT INTO [dbo].[Drivers]
					([ParNo]
					,[NatCode]
					,[Name]
					,[Family]
					,[Father]
					,[ShNo]
					,[BDate]
					,[BPlace]
					,[Mobile]
					,[Addr]
					,[Tel]
					,[Zipcode]
					
					,[Tahsil]
					,[Jensiat]
					,[Married]
      
					,[GovYear]
					,[GovNo]
					,[GovPlace]
					,[GovDate]				
					,[Bank]
					,[HesabNo]
					,[HesabKart]
 
					,[sheba]
					,KhedStatus 
					,KhedNo
					,KhedDate 
					,Isargari 
					,Janbazi
					,Samak
					,Einak
					
					,RFID)
				VALUES
					(@smartCode
					,@natCode
					,@firstName
					,@lastName
					,@fatherName
					,@birthCert
					,dbo.Node_2ShamsiDate(@birthDate)
					,@birthPlace
					,@mobile
					,@addr
					,@tel
					,@zipCode
			  
					,@education
					,@gender
					,@married
			 
					,@dlDuration
					,@dlNum
					,@dlPlace
					,@dlIssueDate
					
					,@bankName
					,@bankAccNum
					,@bankCardNum
			 
					,@bankIBAN
					,@dutyStatus
					,@dutyCardNum
					,@dutyEndDate
					,@dutyIsaar
					,@dutyIsaarPercent
					,@dlHearing
					,@dlGlasses
					
					,@RFID)
			end try
			begin catch
			end catch
		end
		else 
		begin
			update [dbo].[Drivers] set 
			 [ParNo]=@smartCode
			,[NatCode]=@natCode
			,[Name]=@firstName
			,[Family]=@lastName
			,[Father]=@fatherName
			,[ShNo]=@birthCert
			,[BDate]=dbo.Node_2ShamsiDate(@birthDate)
			,[BPlace]=@birthPlace
			,[Mobile]=@mobile
			,[Addr]=@addr
			,[Tel]=@tel
			,[Zipcode]=@zipCode
			,[Tahsil]=@education
			,[Jensiat]=@gender
			,[Married]=@married
			,[GovYear]=@dlDuration
			,[GovNo]=@dlNum
			,[GovPlace]=@dlPlace
			,[GovDate]=@dlIssueDate
			,[Bank]=@bankName
			,[HesabNo]=@bankAccNum
			,[HesabKart]=@bankCardNum
			,[sheba]=@bankIBAN
			,KhedStatus = @dutyStatus
			,KhedNo = @dutyCardNum
			,KhedDate = @dutyEndDate
			,Isargari = @dutyIsaar
			,Janbazi = @dutyIsaarPercent
			,Samak = @dlHearing
			,Einak = @dlGlasses
			,[RFID]=@RFID
			where parNo = @smartCode
		end

		if(@@ROWCOUNT>0)
		begin
			select 1 as status,'' as msg
		end
		else
		begin
			select 0 as status,'شخص وارد شده تکراری است' as msg
		end
	
end