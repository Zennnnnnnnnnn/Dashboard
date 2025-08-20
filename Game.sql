SELECT * FROM information_schema.tables WHERE table_name = 'high_diamond_ranked_10min';

ALTER TABLE high_diamond_ranked_10min ALTER COLUMN gameId BIGINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueWins BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueWardsPlaced SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueWardsDestroyed SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueFirstBlood BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueKills SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueDeaths SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueAssists SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueEliteMonsters SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueDragons BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueHeralds BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueTowersDestroyed BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueTotalGold INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueAvgLevel FLOAT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueTotalExperience INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueTotalMinionsKilled INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueTotalJungleMinionsKilled SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueGoldDiff INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueExperienceDiff INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueCSPerMin FLOAT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN blueGoldPerMin FLOAT;

ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redWardsPlaced INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redWardsDestroyed SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redFirstBlood BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redKills SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redDeaths SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redAssists SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redEliteMonsters SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redDragons BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redHeralds BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redTowersDestroyed BIT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redTotalGold INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redAvgLevel FLOAT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redTotalExperience INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redTotalMinionsKilled INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redTotalJungleMinionsKilled SMALLINT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redGoldDiff INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redExperienceDiff INT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redCSPerMin FLOAT;
ALTER TABLE high_diamond_ranked_10min ALTER COLUMN redGoldPerMin FLOAT;




--- Duplicate
DELETE FROM high_diamond_ranked_10min
WHERE gameId IN (
    SELECT gameId
    FROM (
        SELECT gameId, COUNT(*) AS duplicate_count
        FROM high_diamond_ranked_10min
        GROUP BY gameId
        HAVING COUNT(*) > 1
    ) AS duplicates
);

--- Null
UPDATE high_diamond_ranked_10min
SET blueKills = COALESCE(blueKills, 0),
    blueDeaths = COALESCE(blueDeaths, 0),
    blueAssists = COALESCE(blueAssists, 0),
    redKills = COALESCE(redKills, 0),
    redDeaths = COALESCE(redDeaths, 0),
    redAssists = COALESCE(redAssists, 0)
WHERE blueKills IS NULL OR blueDeaths IS NULL OR blueAssists IS NULL
   OR redKills IS NULL OR redDeaths IS NULL OR redAssists IS NULL;

--- Kill
DELETE FROM high_diamond_ranked_10min
WHERE blueKills < 0 OR redKills < 0;


--- Table
CREATE TABLE game_info (
    gameId BIGINT PRIMARY KEY,
    blueWins BIT
);

CREATE TABLE team_stats (
    gameId BIGINT,
    team VARCHAR(10) CHECK (team IN ('blue','red')),
    totalGold INT,
    totalExperience INT,
    avgLevel FLOAT,
    PRIMARY KEY (gameId, team),
    FOREIGN KEY (gameId) REFERENCES game_info(gameId)
);


CREATE TABLE player_performance (
    gameId BIGINT,
    team VARCHAR(10) CHECK (team IN ('blue','red')),
    kills SMALLINT,
    deaths SMALLINT,
    assists SMALLINT,
    firstBlood BIT,
    towersDestroyed BIT,
    PRIMARY KEY (gameId, team),
    FOREIGN KEY (gameId) REFERENCES game_info(gameId)
);



CREATE TABLE minion_and_monster_stats (
    gameId BIGINT,
    team VARCHAR(10) CHECK (team IN ('blue','red')),
    totalMinionsKilled INT,
    totalJungleMinionsKilled SMALLINT,
    eliteMonsters SMALLINT,
    dragons BIT,
    heralds BIT,
    PRIMARY KEY (gameId, team),
    FOREIGN KEY (gameId) REFERENCES game_info(gameId)
);



CREATE TABLE economy (
    gameId BIGINT,
    team VARCHAR(10) CHECK (team IN ('blue','red')),
    goldPerMin FLOAT,
    goldDiff INT,
    csPerMin FLOAT,
    experienceDiff INT,
    PRIMARY KEY (gameId, team),
    FOREIGN KEY (gameId) REFERENCES game_info(gameId)
);

CREATE TABLE vision_stats (
    gameId BIGINT,
    team VARCHAR(10) CHECK (team IN ('blue','red')),
    wardsPlaced SMALLINT,
    wardsDestroyed SMALLINT,
    PRIMARY KEY (gameId, team),
    FOREIGN KEY (gameId) REFERENCES game_info(gameId)
);


--- Data
INSERT INTO game_info (gameId, blueWins)
SELECT gameId, blueWins
FROM high_diamond_ranked_10min;

INSERT INTO team_stats (gameId, team, totalGold, totalExperience, avgLevel)
SELECT gameId, 'blue', blueTotalGold, blueTotalExperience, blueAvgLevel
FROM high_diamond_ranked_10min
UNION ALL
SELECT gameId, 'red', redTotalGold, redTotalExperience, redAvgLevel
FROM high_diamond_ranked_10min;

INSERT INTO player_performance (gameId, team, kills, deaths, assists, firstBlood, towersDestroyed)
SELECT gameId, 'blue', blueKills, blueDeaths, blueAssists, blueFirstBlood, blueTowersDestroyed
FROM high_diamond_ranked_10min
UNION ALL
SELECT gameId, 'red', redKills, redDeaths, redAssists, redFirstBlood, redTowersDestroyed
FROM high_diamond_ranked_10min;

INSERT INTO minion_and_monster_stats (gameId, team, totalMinionsKilled, totalJungleMinionsKilled, eliteMonsters, dragons, heralds)
SELECT gameId, 'blue', blueTotalMinionsKilled, blueTotalJungleMinionsKilled, blueEliteMonsters, blueDragons, blueHeralds
FROM high_diamond_ranked_10min
UNION ALL
SELECT gameId, 'red', redTotalMinionsKilled, redTotalJungleMinionsKilled, redEliteMonsters, redDragons, redHeralds
FROM high_diamond_ranked_10min;

INSERT INTO economy (gameId, team, goldPerMin, goldDiff, csPerMin, experienceDiff)
SELECT gameId, 'blue', blueGoldPerMin, blueGoldDiff, blueCSPerMin, blueExperienceDiff
FROM high_diamond_ranked_10min
UNION ALL
SELECT gameId, 'red', redGoldPerMin, redGoldDiff, redCSPerMin, redExperienceDiff
FROM high_diamond_ranked_10min;

INSERT INTO vision_stats (gameId, team, wardsPlaced, wardsDestroyed)
SELECT gameId, 'blue', blueWardsPlaced, blueWardsDestroyed
FROM high_diamond_ranked_10min
UNION ALL
SELECT gameId, 'red', redWardsPlaced, redWardsDestroyed
FROM high_diamond_ranked_10min;



SELECT * FROM game_info;

SELECT * FROM team_stats;

SELECT * FROM player_performance;

SELECT * FROM minion_and_monster_stats;

SELECT * FROM economy;

SELECT * FROM vision_stats;







