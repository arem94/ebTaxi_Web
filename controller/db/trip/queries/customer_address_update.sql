BEGIN TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
	BEGIN TRAN;
		
		DECLARE @adressesTable TABLE (
			fullAddress varchar(200),
			neighbourhood varchar(500),
			lat numeric(18,6),
			lng numeric(18,6),
			phoneNumber varchar(20),
			addressCode int,
			custCode int, 
			hashFullAddress binary(32),
			rowId int,
			rn int
		);



		;WITH src1 AS (
			SELECT
				JSON_VALUE(value, '$.fullAddress') as fullAddress,
				JSON_VALUE(value, '$.neighbourhood') as neighbourhood,
				JSON_VALUE(value, '$.lat') as lat,
				JSON_VALUE(value, '$.lng') as lng,
				JSON_VALUE(value, '$.addressPhone') as phoneNumber,
				JSON_VALUE(value, '$.neighbourhoodCode') as addressCode,
				@custCode AS custCode,
				dbo.Node_AddressHash(JSON_VALUE(value, '$.fullAddress')) AS hashFullAddress,
				[key]+1 AS rn
			FROM OPENJSON(@addresses)
		), src as (
				select 
					*,
					ROW_NUMBER() OVER (
						PARTITION BY hashFullAddress
						ORDER BY rowId
					) AS rn
				from src1 
			)
		insert into  @adressesTable
		select * from src;
				

		MERGE tblCustAddresses WITH (HOLDLOCK) AS tgt
		USING (
			 SELECT *
				FROM @adressesTable
				WHERE rn = 1
		) AS src
		ON tgt.custCode = src.custCode
		AND tgt.hashFullAddress = src.hashFullAddress
		AND isnull(tgt.isArchive,0) = 0
		
		WHEN NOT MATCHED THEN
			INSERT (
				fullAddress,
				areaName,
				lat,
				lng,
				addressTel,
				stCode,
				custCode,
				hashFullAddress,
				opCode,
				insertTime
			)
			VALUES (
				src.fullAddress,
				src.neighbourhood,
				src.lat,
				src.lng,
				src.phoneNumber,
				src.addressCode,
				src.custCode,
				src.hashFullAddress,
				@opCode,
				getDate()
			);

		
	COMMIT;
commit transaction