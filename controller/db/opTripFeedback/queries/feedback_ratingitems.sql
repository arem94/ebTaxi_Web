select rName,rType,rId  from ratingItems
where isnull(isArchive,0) = 0
and rType= case when @score < 1 then 1 else 2 end
or @score = -1