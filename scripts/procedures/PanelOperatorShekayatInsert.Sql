Create  procedure [dbo].[PanelOperatorShekayatInsert]
@taxiCode int,
@driverName varchar(50),
@taxiPlak varchar(15),
@ShekCode smallint,
@Sheksharh varchar(200),
@ShekDate char(10),
@ShekTime char(8),
@LMoshCode int,
@LMoshName varchar(50),
@LMoshTel varchar(15),
@Addr varchar(150),
@Peygirikonande varchar(50),
@ShMob varchar(15),
@Maghsad varchar(150),
@CarType varchar(20),
@UserInsert smallint,
@result tinyint,
@ResidegiDate char(10),
@ResTozih varchar(200)
	As
		DECLARE @resDate char(10)
		SET @resDate= ''
		IF @ResidegiDate = '0'
			BEGIN 
				SET @resDate = null 
			END

	BEGIN
		INSERT INTO Shekayat (
			TaxiCode,
			DrvName,
			TaxiPlak,
			ShekCode,
			Sheksharh,
			ShekDate,
			ShekTime,
			LMoshCode,
			LMoshName,
			LMoshTel,
			Addr,
			Peygirikonande,
			ShMob,
			Maghsad,
			CarType,
			UserInsert,
			Result,
			ResidegiDate,
			ResTozih,
			ShekDateMain
		)
		VALUES (
			@taxiCode,
			@driverName,
			@taxiPlak,
			@ShekCode,
			@Sheksharh,
			@ShekDate,
			@ShekTime,
			@LMoshCode,
			@LMoshName,
			@LMoshTel,
			@Addr,
			@Peygirikonande,
			@ShMob,
			@Maghsad,
			@CarType,
			@UserInsert,
			@result,
			@resDate,
			@ResTozih,
			dbo.FN_MiladiToShamsi(GETDATE())
		)


	declare @operatorAutoCalcCahrge int
    select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
	if( isnull(@operatorAutoCalcCahrge,0)=1) 
	begin
       exec OperatorSetCreditDEbitService @UserInsert,@UserInsert,5,null,0,0,'',0
    end

END

