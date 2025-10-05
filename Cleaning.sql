-- Data Cleaning

Select *
From vgsales;

-- create new table

Create Table vgsales2
Like vgsales;

-- insert contents into

Insert into vgsales2
Select *
From vgsales;

Select *
From vgsales2;

-- search for duplicates

Select *,
	row_number() over(partition by `rank`, `name`, platform, `year`, genre, publisher,
    na_sales, eu_sales, jp_sales, other_sales, global_sales) as row_num
From vgsales2;

-- create a sub query *cte*

With duplicate_cte as(
	Select *,
		row_number() over(partition by `rank`, `name`, platform, `year`, genre, publisher,
		na_sales, eu_sales, jp_sales, other_sales, global_sales) as row_num
	From vgsales2
)
Select *
From duplicate_cte
Where row_num > 1;

-- create new table add row_num as a column

CREATE TABLE `vgsales3` (
  `Rank` int DEFAULT NULL,
  `Name` text,
  `Platform` text,
  `Year` text,
  `Genre` text,
  `Publisher` text,
  `NA_Sales` double DEFAULT NULL,
  `EU_Sales` double DEFAULT NULL,
  `JP_Sales` double DEFAULT NULL,
  `Other_Sales` double DEFAULT NULL,
  `Global_Sales` double DEFAULT NULL,
  `Row_Num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- insert values in new table

Select *
From vgsales3;

Insert into vgsales3
Select *,
	row_number() over(partition by `rank`, `name`, platform, `year`, genre, publisher,
    na_sales, eu_sales, jp_sales, other_sales, global_sales) as row_num
From vgsales2;

-- delete the duplicates

Delete
From vgsales3
Where row_num > 1;

-- Standardize data
-- start with platform

Select distinct platform
From vgsales3;

Update vgsales3
Set Platform = Case 
		When platform like trim('SAT') Then 'Sega Saturn'
        When platform like trim('NES') Then 'Nintendo Entertainment System'
        When platform like trim('GB') Then 'Game Boy'
        When platform like trim('DS') Then 'Nintendo DS'
        When platform like trim('X360') Then 'Xbox 360'
        When platform like trim('PS3') Then 'Playstation 3'
        When platform like trim('PS2') Then 'Playstation 2'
        When platform like trim('SNES') Then 'Super Nintendo Entertainment System'
        When platform like trim('GBA') Then 'Game Boy Advance'
        When platform like trim('3DS') Then 'Nintendo 3DS'
        When platform like trim('PS4') Then 'Playstation 4'
        When platform like trim('N64') Then 'Nintendo 64'
        When platform like trim('PS') Then 'Playstation'
        When platform like trim('XB') Then 'Xbox'
        When platform like trim('PC') Then 'Personal Computer'
        When platform like trim('2600') Then 'Atari 2600'
        When platform like trim('PSP') Then 'Playstation Portable'
        When platform like trim('GC') Then 'Nintendo Game Cube'
        When platform like trim('WiiU') Then 'Nintendo Wii U'
        When platform like trim('Wii') Then 'Nintendo Wii'
        When platform like trim('GEN') Then 'Sega Genesis'
        When platform like trim('XOne') Then 'Xbox One'
        When platform like trim('DC') Then 'Sega Dreamcast'
        When platform like trim('PSV') Then 'Playstation Vita'
        When platform like trim('WS') Then 'Bandai WonderSwan'
        When platform like trim('NG') Then 'Neo Geo'
        When platform like trim('SCD') Then 'Sega CD'
        When platform like trim('TG16') Then 'TurboGrafx-16'
        When platform like trim('GG') Then 'Sega Game Gear'
        When platform like trim('PCFX') Then 'PC-FX'
        Else platform
End;


-- Dive into the year

Select distinct `year`
From vgsales3;

Update vgsales3
Set `year` = Case
		When `year` = Trim('TwoThousand') Then '2000'
        Else `year`
End;

-- truncate drops everything after decimal point
Update vgsales3
Set `year` = truncate(`year`, 0);

Update vgsales3
Set `year` = Case 
		When `year` = 0 Then Null
        Else `year`
End;

-- check genre

Select distinct genre
From vgsales3;

Update vgsales3
Set Genre = Case
		When Genre = 'action   ' Then 'Action'
        When Genre like 'shooter   ' Then 'Shooter'
        When Genre like 'role-playing   ' Then 'Role-Playing'
        When Genre like 'racing   ' Then 'Racing'
        When Genre like 'misc   ' Then 'Misc'
        When Genre like 'platform   ' Then 'Platform'
        When Genre like 'sports   ' Then 'Sports'
        When Genre like 'simulation   ' Then 'Simulation'
        When Genre like 'adventure   ' Then 'Adventure'
        When Genre like 'puzzle   ' Then 'Puzzle'
        When Genre like 'strategy   ' Then 'Strategy'
        When Genre like 'fighting   ' Then 'Fighting'
        When Genre like 'nan' Then Null
        When Genre like 'nan   ' Then Null
        Else Genre
End;

-- check publisher

Select distinct publisher
From vgsales3;

Update vgsales3
Set Publisher = CONCAT(
    UPPER(Left(SUBSTRING_INDEX(Publisher, ' ', 1), 1)), 
    LOWER(SUBSTRING(SUBSTRING_INDEX(Publisher, ' ', 1), 2)),
    ' ',
    UPPER(Left(SUBSTRING_INDEX(Publisher, ' ', -1), 1)),
    LOWER(SUBSTRING(SUBSTRING_INDEX(Publisher, ' ', -1), 2))
)
Where Publisher Like '% %';

-- move to all the sales columns
Select distinct global_sales
From vgsales3;

Update vgsales3
Set global_sales = truncate(global_sales, 2);

-- convert all nan and NAN values to NULL

Select distinct `name`
From vgsales3;

Update vgsales3
Set `name` = Case
	When `name` = '' Then Null
    When `name` = 'Nan' Then Null
    When `name` = 'nan' Then Null
    Else `name`
End;

Select distinct platform
From vgsales3;

Update vgsales3
Set platform = Case
	When platform = '' Then Null
    When platform = 'Nan' Then Null
    When platform = 'nan' Then Null
    Else platform
End;

Select distinct `year`
From vgsales3;

Update vgsales3
Set `year` = Case
	When `year` = '' Then Null
    Else `year`
End;

Select distinct genre
From vgsales3;

Select distinct publisher
From vgsales3;

Update vgsales3
Set publisher = Case
	When publisher = '' Then Null
    When publisher = 'Nan' Then Null
    When publisher = 'nan' Then Null
    Else publisher
End;

-- delete columns
Alter table vgsales3
Drop Column Row_Num;

Select *
From vgsales3;


-- Done!