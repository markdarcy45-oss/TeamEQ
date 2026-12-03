-- 1. USERS Table
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    active INTEGER DEFAULT 1
);

-- 2. GAME_NAMES Table (Renamed from "GAME NAME")
CREATE TABLE game_names (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    owner_user_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE (name, owner_user_id),
    FOREIGN KEY (owner_user_id) REFERENCES users (id) ON DELETE CASCADE
);

-- 3. PLAYERS Table
CREATE TABLE players (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    active INTEGER DEFAULT 1,
    UNIQUE (name, game_id)
);

-- 4. RESULTS Table (Columns renamed: "Date" -> match_date, "Points" -> points)
CREATE TABLE results (
    id SERIAL PRIMARY KEY,
    match_date TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    points INTEGER,
    submitted_by INTEGER NOT NULL,
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(), -- Renamed from "Submitted_At"
    UNIQUE (match_date, game_id, player_id),
    FOREIGN KEY (game_id) REFERENCES game_names (id),
    FOREIGN KEY (player_id) REFERENCES players (id),
    FOREIGN KEY (submitted_by) REFERENCES users (id)
);

-- 5. LOCKED_TEAMS Table (Columns renamed to snake_case)
CREATE TABLE locked_teams (
    id SERIAL PRIMARY KEY,
    date TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    team_name TEXT NOT NULL,
    slot INTEGER NOT NULL,
    locked_by INTEGER NOT NULL,
    locked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE (date, game_id, player_id),
    FOREIGN KEY (game_id) REFERENCES game_names (id) ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES players (id) ON DELETE CASCADE,
    FOREIGN KEY (locked_by) REFERENCES users (id)
);

-- 6. Additional Indices
CREATE INDEX idx_lockedteams_date_game ON locked_teams (date, game_id);
CREATE INDEX idx_lockedteams_lockedby ON locked_teams (locked_by);
CREATE INDEX idx_lockedteams_player ON locked_teams (player_id);
CREATE INDEX idx_players_game ON players (game_id);
CREATE INDEX idx_players_name ON players (name);

-- 7. RANKVIEW View (Corrected for PostgreSQL)
CREATE OR REPLACE VIEW rankview AS
SELECT
    agg.player,
    agg.mp,
    agg.wins,
    agg.draws,
    agg.losses,
    agg.points,
    RANK() OVER (ORDER BY agg.points ASC) AS rank
FROM (
    SELECT
        p.id,
        p.name AS player,
        -- MP: Matches Played (0, 1, or 3 points means a match occurred)
        COALESCE(SUM(CASE WHEN r.points IN (0, 1, 3) THEN 1 ELSE 0 END), 0) AS mp,
        -- Wins: 3 points
        COALESCE(SUM(CASE WHEN r.points = 3 THEN 1 ELSE 0 END), 0) AS wins,
        -- Draws: 1 point (COALESCE value corrected from '10' to '0')
        COALESCE(SUM(CASE WHEN r.points = 1 THEN 1 ELSE 0 END), 0) AS draws,
        -- Losses: 0 points
        COALESCE(SUM(CASE WHEN r.points = 0 THEN 1 ELSE 0 END), 0) AS losses,
        -- Points: Sum of all valid points
        COALESCE(SUM(CASE WHEN r.points IN (0, 1, 3) THEN r.points ELSE 0 END), 0) AS points
    FROM players p
    LEFT JOIN results r ON r.player_id = p.id
    GROUP BY p.id, p.name
) AS agg
ORDER BY
    agg.points ASC,
    agg.player;