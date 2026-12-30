Create  function [dbo].[getCustomerShowCarStatus]()
Returns varchar(10)
as
begin
    
	-- 2 sabt istgah
	-- 1  dar hale safar
	-- 3  faal 

    declare @list varchar(10)='0'

    declare @showType int

	select @showType=isnull(customerMapCarsShowing,0) from Savabet
	if @showType=3
	begin
	  set @list='1,2,3'
	end
	else
	if @showType=2
	begin
	  set @list='2,3'
	end
	else
	if @showType=1
    begin
	  set @list='2'
	end
	else
    begin
	  set @list='5'
	end

  return @list
end
