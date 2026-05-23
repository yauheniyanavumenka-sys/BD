USE master; 
GO

DROP DATABASE IF EXISTS Zoo;
GO

CREATE DATABASE Zoo; 
GO

USE Zoo; 
GO

-- узлы
CREATE TABLE NodeSpecies (
    SpeciesId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
) AS NODE;
GO

CREATE TABLE NodeFeed (
    FeedId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
) AS NODE;
GO

CREATE TABLE NodeAviary (
    AviaryId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL,
    Square DECIMAL(10,2) NULL,
    Temperature DECIMAL(5,2) NULL,
    Humidity INT NULL,
    Capacity INT NULL
) AS NODE;
GO

CREATE TABLE NodeAnimal (
    AnimalId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(50) NULL,
    Gender CHAR(1) NULL CHECK (Gender IN ('M', 'F')),
    BirthDate DATE NULL CHECK (BirthDate <= GETDATE())
) AS NODE;
GO

-- ребра
CREATE TABLE EdgeBelongsTo (
    CONSTRAINT EC_BelongsTo CONNECTION (NodeAnimal TO NodeSpecies)
) AS EDGE;
GO

CREATE TABLE EdgeLocatedIn (
    StartDate DATE NOT NULL,
    EndDate DATE NULL,
    CONSTRAINT EC_LocatedIn CONNECTION (NodeAnimal TO NodeAviary)
) AS EDGE;
GO

CREATE TABLE EdgeParentOf (
    RelationType NVARCHAR(10) NOT NULL CHECK (RelationType IN ('father', 'mother')),
    CONSTRAINT EC_ParentOf CONNECTION (NodeAnimal TO NodeAnimal)
) AS EDGE;
GO

CREATE TABLE EdgeConsumes (
    DailyQuantity DECIMAL(10,2) NOT NULL CHECK (DailyQuantity > 0),
    StartDate DATE NOT NULL,
    EndDate DATE NULL,
    CONSTRAINT EC_Consumes CONNECTION (NodeAnimal TO NodeFeed)
) AS EDGE;
GO

CREATE TABLE EdgeFriendsWith (
    MeetCount INT DEFAULT 1,
    LastMeetDate DATE NULL,
    CONSTRAINT EC_FriendsWith CONNECTION (NodeAnimal TO NodeAnimal)
) AS EDGE;
GO

-- заполнение
INSERT INTO NodeSpecies (Name) VALUES
    (N'Лев африканский'),
    (N'Слон африканский'),
    (N'Жираф сетчатый'),
    (N'Зебра равнинная'),
    (N'Тигр амурский'),
    (N'Пингвин Гумбольдта');
GO

INSERT INTO NodeFeed (Name) VALUES
    (N'Мясо говяжье'),
    (N'Сено луговое'),
    (N'Яблоки'),
    (N'Морковь'),
    (N'Рыба свежемороженая'),
    (N'Комбикорм'),
    (N'Капуста'),
    (N'Свекла'),
    (N'Овес'),
    (N'Курица');
GO

INSERT INTO NodeAviary (Name, Square, Temperature, Humidity, Capacity) VALUES
    (N'Саванна', 500.0, 28.5, 60, 10),
    (N'Тропический лес', 300.0, 32.0, 85, 8),
    (N'Хищники', 200.0, 24.0, 50, 5),
    (N'Бассейн', 150.0, 22.0, 70, 3),
    (N'Альпийская горка', 120.0, 18.0, 55, 4),
    (N'Пустыня', 180.0, 35.0, 30, 6),
    (N'Полярный мир', 250.0, -5.0, 40, 2),
    (N'Птичий дворик', 80.0, 20.0, 60, 15),
    (N'Обезьянник', 100.0, 26.0, 70, 7),
    (N'Террариум', 50.0, 30.0, 80, 10);
GO

INSERT INTO NodeAnimal (Name, Gender, BirthDate) VALUES
    (N'Симба', 'M', '2018-05-10'),
    (N'Нала', 'F', '2019-08-22'),
    (N'Дамбо', 'M', '2015-03-01'),
    (N'Мелман', 'M', '2017-11-12'),
    (N'Марти', 'M', '2019-07-20'),
    (N'Шерхан', 'M', '2019-12-01'),
    (N'Киара', 'F', '2020-06-15'),
    (N'Копа', 'M', '2021-03-10'),
    (N'Мардж', 'F', '2016-11-20'),
    (N'Мартин', 'M', '2018-04-05'),
    (N'Зигги', 'M', '2020-09-12'),
    (N'Лили', 'F', '2021-07-25'),
    (N'Умба', 'M', '2019-05-15'),
    (N'Снежок', 'M', '2020-01-20'),
    (N'Рыжик', 'M', '2021-12-05');
GO

INSERT INTO EdgeFriendsWith ($from_id, $to_id, MeetCount, LastMeetDate)
SELECT a1.$node_id, a2.$node_id, 15, '2025-05-10'
FROM NodeAnimal a1, NodeAnimal a2
WHERE (a1.Name = N'Симба' AND a2.Name = N'Нала')
   OR (a1.Name = N'Симба' AND a2.Name = N'Киара')
   OR (a1.Name = N'Дамбо' AND a2.Name = N'Мардж')
   OR (a1.Name = N'Мелман' AND a2.Name = N'Марти')
   OR (a1.Name = N'Киара' AND a2.Name = N'Копа')
   OR (a1.Name = N'Зигги' AND a2.Name = N'Лили');
GO

INSERT INTO EdgeBelongsTo ($from_id, $to_id)
SELECT a.$node_id, s.$node_id
FROM NodeAnimal a, NodeSpecies s
WHERE (a.Name = N'Симба' AND s.Name = N'Лев африканский')
   OR (a.Name = N'Нала' AND s.Name = N'Лев африканский')
   OR (a.Name = N'Киара' AND s.Name = N'Лев африканский')
   OR (a.Name = N'Копа' AND s.Name = N'Лев африканский')
   OR (a.Name = N'Дамбо' AND s.Name = N'Слон африканский')
   OR (a.Name = N'Мардж' AND s.Name = N'Слон африканский')
   OR (a.Name = N'Мартин' AND s.Name = N'Слон африканский')
   OR (a.Name = N'Мелман' AND s.Name = N'Жираф сетчатый')
   OR (a.Name = N'Марти' AND s.Name = N'Зебра равнинная')
   OR (a.Name = N'Зигги' AND s.Name = N'Зебра равнинная')
   OR (a.Name = N'Лили' AND s.Name = N'Зебра равнинная')
   OR (a.Name = N'Шерхан' AND s.Name = N'Тигр амурский')
   OR (a.Name = N'Умба' AND s.Name = N'Пингвин Гумбольдта');
GO

INSERT INTO EdgeLocatedIn ($from_id, $to_id, StartDate, EndDate)
SELECT a.$node_id, av.$node_id, '2023-01-01', NULL
FROM NodeAnimal a, NodeAviary av
WHERE (a.Name = N'Симба' AND av.Name = N'Хищники')
   OR (a.Name = N'Нала' AND av.Name = N'Хищники')
   OR (a.Name = N'Шерхан' AND av.Name = N'Хищники')
   OR (a.Name = N'Киара' AND av.Name = N'Хищники')
   OR (a.Name = N'Копа' AND av.Name = N'Хищники')
   OR (a.Name = N'Дамбо' AND av.Name = N'Саванна')
   OR (a.Name = N'Мардж' AND av.Name = N'Саванна')
   OR (a.Name = N'Мартин' AND av.Name = N'Саванна')
   OR (a.Name = N'Мелман' AND av.Name = N'Саванна')
   OR (a.Name = N'Марти' AND av.Name = N'Саванна')
   OR (a.Name = N'Зигги' AND av.Name = N'Саванна')
   OR (a.Name = N'Лили' AND av.Name = N'Саванна')
   OR (a.Name = N'Умба' AND av.Name = N'Бассейн')
   OR (a.Name = N'Снежок' AND av.Name = N'Полярный мир')
   OR (a.Name = N'Рыжик' AND av.Name = N'Обезьянник');
GO

INSERT INTO EdgeParentOf ($from_id, $to_id, RelationType)
SELECT parent.$node_id, child.$node_id, 'father'
FROM NodeAnimal parent, NodeAnimal child
WHERE (parent.Name = N'Симба' AND child.Name = N'Киара')
   OR (parent.Name = N'Симба' AND child.Name = N'Копа');
GO

INSERT INTO EdgeParentOf ($from_id, $to_id, RelationType)
SELECT parent.$node_id, child.$node_id, 'mother'
FROM NodeAnimal parent, NodeAnimal child
WHERE (parent.Name = N'Нала' AND child.Name = N'Киара')
   OR (parent.Name = N'Нала' AND child.Name = N'Копа');
GO

INSERT INTO EdgeConsumes ($from_id, $to_id, DailyQuantity, StartDate, EndDate)
SELECT a.$node_id, f.$node_id, 
    CASE WHEN a.Name IN (N'Симба', N'Нала', N'Киара', N'Копа') THEN 5.0
         WHEN a.Name = N'Шерхан' THEN 4.5
         WHEN a.Name IN (N'Дамбо', N'Мардж', N'Мартин') THEN 30.0
         WHEN a.Name IN (N'Мелман', N'Марти', N'Зигги', N'Лили') THEN 15.0
         ELSE 10.0 END,
    '2025-01-01', NULL
FROM NodeAnimal a, NodeFeed f
WHERE (a.Name IN (N'Симба', N'Нала', N'Киара', N'Копа') AND f.Name = N'Мясо говяжье')
   OR (a.Name = N'Шерхан' AND f.Name = N'Мясо говяжье')
   OR (a.Name IN (N'Дамбо', N'Мардж', N'Мартин') AND f.Name = N'Сено луговое')
   OR (a.Name IN (N'Мелман', N'Марти', N'Зигги', N'Лили') AND f.Name = N'Сено луговое');
GO


-- match
-- найти всех животных в вольере "Саванна" с их кличками и видом
SELECT 
    a.Name AS AnimalName,
    a.Gender,
    s.Name AS SpeciesName,
    av.Name AS AviaryName
FROM NodeAnimal a, NodeSpecies s, NodeAviary av, EdgeBelongsTo eb, EdgeLocatedIn el
WHERE MATCH( a-(eb)->s AND a-(el)->av )
  AND av.Name = N'Саванна';
GO

-- найти всех детёнышей льва Симбы (цепочка из 3 узлов)
SELECT 
    father.Name AS FatherName,
    child.Name AS ChildName,
    child.Gender,
    child.BirthDate,
    ep.RelationType
FROM NodeAnimal father, NodeAnimal child, EdgeParentOf ep
WHERE MATCH( father-(ep)->child )
  AND father.Name = N'Симба';
GO

-- найти всех животных, которые едят мясо (корм "Мясо говяжье")
SELECT 
    a.Name AS AnimalName,
    a.Gender,
    f.Name AS FeedName,
    ec.DailyQuantity AS QuantityPerDay
FROM NodeAnimal a, NodeFeed f, EdgeConsumes ec
WHERE MATCH( a-(ec)->f )
  AND f.Name = N'Мясо говяжье';
GO

-- найти всех животных в вольере "Хищники" и их корм (цепочка из 4 узлов)
SELECT 
    a.Name AS AnimalName,
    av.Name AS AviaryName,
    f.Name AS FeedName,
    ec.DailyQuantity
FROM NodeAnimal a, NodeAviary av, NodeFeed f, EdgeLocatedIn el, EdgeConsumes ec
WHERE MATCH( a-(el)->av AND a-(ec)->f )
  AND av.Name = N'Хищники';
GO

-- найти всех животных, у которых есть родители (и отец, и мать)
SELECT 
    child.Name AS ChildName,
    father.Name AS FatherName,
    mother.Name AS MotherName
FROM NodeAnimal child, NodeAnimal father, NodeAnimal mother, 
     EdgeParentOf ef, EdgeParentOf em
WHERE MATCH( child<-(ef)-father AND child<-(em)-mother )
  AND ef.RelationType = 'father'
  AND em.RelationType = 'mother';
GO



-- shortest_path
-- 1
SELECT a1.Name AS StartAnimal, STRING_AGG(a2.Name, '->') WITHIN GROUP (GRAPH PATH) AS FriendshipPath
FROM NodeAnimal AS a1,
     EdgeFriendsWith FOR PATH AS fo,
     NodeAnimal FOR PATH AS a2
WHERE MATCH(SHORTEST_PATH(a1(-(fo)->a2)+))
  AND a1.Name = N'Симба';
GO

-- 2
DECLARE @AnimalFrom AS NVARCHAR(50) = N'Симба';
DECLARE @AnimalTo AS NVARCHAR(50) = N'Нала';

WITH T1 AS
(
    SELECT 
        a1.Name AS AnimalName,
        STRING_AGG(a2.Name, '->') WITHIN GROUP (GRAPH PATH) AS FriendshipPath,
        LAST_VALUE(a2.Name) WITHIN GROUP (GRAPH PATH) AS LastNode
    FROM NodeAnimal AS a1,
         EdgeFriendsWith FOR PATH AS fo,
         NodeAnimal FOR PATH AS a2
    WHERE MATCH(SHORTEST_PATH(a1(-(fo)->a2)+))
      AND a1.Name = @AnimalFrom
)
SELECT AnimalName, FriendshipPath
FROM T1
WHERE LastNode = @AnimalTo;
GO