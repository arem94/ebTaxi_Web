select stId as stCode ,lat,long as lng from stations where stId = dbo.Node_FindSt(@lat,@lng,@type,@companyCode) 
