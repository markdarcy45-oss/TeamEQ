-- ================================================================
-- STATISTICS PAGE VALIDATION QUERIES
-- ================================================================
-- Run these queries in your PostgreSQL database
-- Export each result to Excel for validation
-- ================================================================

-- ================================================================
-- 1. TOTAL MATCHES
-- Expected: Count of unique match dates with non-NULL points
-- ================================================================
SELECT 
    'Total Matches' as metric,
    COUNT(DISTINCT match_date) as value
FROM results 
WHERE game_id = 1 AND points IS NOT NULL;


-- ================================================================
-- 2. ACTIVE PLAYERS
-- Expected: Count of unique players who have played at least once
-- ================================================================
SELECT 
    'Active Players' as metric,
    COUNT(DISTINCT player_id) as value
FROM results 
WHERE game_id = 1 AND points IS NOT NULL;


-- ================================================================
-- 3. MOST ACTIVE PLAYER (WITH TIES)
-- Expected: Player(s) with most games played
-- ================================================================
SELECT 
    p.name as player,
    COUNT(DISTINCT r.match_date) as games_played,
    CASE 
        WHEN COUNT(DISTINCT r.match_date) = (
            SELECT MAX(game_count) 
            FROM (
                SELECT COUNT(DISTINCT match_date) as game_count
                FROM results 
                WHERE game_id = 1 AND points IS NOT NULL
                GROUP BY player_id
            ) x
        ) THEN 'MOST ACTIVE'
        ELSE ''
    END as is_most_active
FROM results r 
JOIN players p ON r.player_id = p.id 
WHERE r.game_id = 1 AND r.points IS NOT NULL
GROUP BY p.id, p.name 
ORDER BY games_played DESC, p.name;


-- ================================================================
-- 4. WIN RATES - DETAILED
-- Expected: All players with their win statistics
-- ================================================================
SELECT 
    p.name as player,
    COUNT(DISTINCT r.match_date) as games_played,
    SUM(CASE WHEN r.points = 3 THEN 1 ELSE 0 END) as wins,
    SUM(CASE WHEN r.points = 1 THEN 1 ELSE 0 END) as draws,
    SUM(CASE WHEN r.points = 0 THEN 1 ELSE 0 END) as losses,
    ROUND(
        100.0 * SUM(CASE WHEN r.points = 3 THEN 1 ELSE 0 END) / 
        NULLIF(COUNT(DISTINCT r.match_date), 0), 
        1
    ) as win_rate_percent
FROM players p
JOIN results r ON p.id = r.player_id
WHERE p.game_id = 1 
    AND p.active = 1 
    AND r.points IS NOT NULL
GROUP BY p.id, p.name
HAVING COUNT(DISTINCT r.match_date) > 0
ORDER BY win_rate_percent DESC, wins DESC, p.name;


-- ================================================================
-- 5. RECENT MATCHES
-- Expected: Last 5 match dates with total points
-- ================================================================
SELECT 
    match_date,
    SUM(points) as total_points,
    COUNT(*) as num_players,
    STRING_AGG(
        p.name || ':' || r.points::text, 
        ', ' 
        ORDER BY r.points DESC, p.name
    ) as results_detail
FROM results r
JOIN players p ON r.player_id = p.id
WHERE r.game_id = 1 AND r.points IS NOT NULL
GROUP BY match_date 
ORDER BY match_date DESC 
LIMIT 5;


-- ================================================================
-- 6. LONGEST GAME STREAK (PARTICIPATION)
-- Expected: Player with most consecutive games played
-- ================================================================
SELECT 
    p.name as player,
    COUNT(DISTINCT r.match_date) as total_games_played
FROM players p
JOIN results r ON p.id = r.player_id
WHERE p.game_id = 1 AND r.points IS NOT NULL
GROUP BY p.id, p.name
ORDER BY total_games_played DESC
LIMIT 5;


-- ================================================================
-- 7. LONGEST WIN STREAK - DETAILED
-- Expected: All win streaks for all players
-- ================================================================
WITH player_games AS (
    SELECT 
        p.id,
        p.name,
        r.match_date,
        CASE WHEN r.points = 3 THEN 1 ELSE 0 END as is_win,
        ROW_NUMBER() OVER (PARTITION BY p.id ORDER BY r.match_date) as rn
    FROM players p
    JOIN results r ON p.id = r.player_id
    WHERE p.game_id = 1 AND r.points IS NOT NULL
),
streaks AS (
    SELECT 
        name,
        SUM(is_win) as streak_length,
        MIN(rn) as streak_start_rn
    FROM (
        SELECT 
            name,
            is_win,
            rn,
            SUM(CASE WHEN is_win = 0 THEN 1 ELSE 0 END) 
                OVER (PARTITION BY id ORDER BY rn) as grp
        FROM player_games
    ) x
    WHERE is_win = 1
    GROUP BY name, grp
)
SELECT 
    name as player,
    MAX(streak_length) as longest_win_streak,
    COUNT(*) as num_win_streaks,
    STRING_AGG(streak_length::text, ', ' ORDER BY streak_length DESC) as all_streaks
FROM streaks
GROUP BY name
ORDER BY longest_win_streak DESC, name;


-- ================================================================
-- 8. LONGEST LOSING STREAK - DETAILED
-- Expected: All losing streaks for all players
-- ================================================================
WITH player_games AS (
    SELECT 
        p.id,
        p.name,
        r.match_date,
        CASE WHEN r.points = 0 THEN 1 ELSE 0 END as is_loss,
        ROW_NUMBER() OVER (PARTITION BY p.id ORDER BY r.match_date) as rn
    FROM players p
    JOIN results r ON p.id = r.player_id
    WHERE p.game_id = 1 AND r.points IS NOT NULL
),
streaks AS (
    SELECT 
        name,
        SUM(is_loss) as streak_length
    FROM (
        SELECT 
            name,
            is_loss,
            SUM(CASE WHEN is_loss = 0 THEN 1 ELSE 0 END) 
                OVER (PARTITION BY id ORDER BY rn) as grp
        FROM player_games
    ) x
    WHERE is_loss = 1
    GROUP BY name, grp
)
SELECT 
    name as player,
    MAX(streak_length) as longest_losing_streak,
    COUNT(*) as num_losing_streaks,
    STRING_AGG(streak_length::text, ', ' ORDER BY streak_length DESC) as all_streaks
FROM streaks
GROUP BY name
ORDER BY longest_losing_streak DESC, name;


-- ================================================================
-- 9. BEST TEAM PAIRINGS - MATCHES APP (TOP 10, MIN 3 GAMES)
-- Expected: Top 10 player pairs with 3+ games together
-- ================================================================
WITH team_games AS (
    SELECT 
        lt.date,
        lt.team_name,
        p.id as player_id,
        p.name as player_name
    FROM locked_teams lt
    JOIN players p ON lt.player_id = p.id
    WHERE p.game_id = 1
),
team_results AS (
    SELECT 
        tg.date,
        tg.team_name,
        SUM(r.points) as team_points
    FROM team_games tg
    JOIN results r ON r.player_id = tg.player_id AND r.match_date = tg.date
    WHERE r.points IS NOT NULL
    GROUP BY tg.date, tg.team_name
),
winning_teams AS (
    SELECT 
        tw1.date,
        tw1.team_name
    FROM team_results tw1
    LEFT JOIN team_results tw2 ON tw1.date = tw2.date AND tw1.team_name != tw2.team_name
    WHERE tw1.team_points > COALESCE(tw2.team_points, 0)
),
pairings AS (
    SELECT 
        LEAST(tg1.player_name, tg2.player_name) as player1,
        GREATEST(tg1.player_name, tg2.player_name) as player2,
        tg1.date,
        CASE WHEN wt.date IS NOT NULL THEN 1 ELSE 0 END as won
    FROM team_games tg1
    JOIN team_games tg2 ON tg1.date = tg2.date 
        AND tg1.team_name = tg2.team_name 
        AND tg1.player_id < tg2.player_id
    LEFT JOIN winning_teams wt ON tg1.date = wt.date AND tg1.team_name = wt.team_name
)
SELECT 
    player1,
    player2,
    COUNT(*) as games_together,
    SUM(won) as wins_together,
    COUNT(*) - SUM(won) as losses_together,
    ROUND(100.0 * SUM(won) / COUNT(*), 1) as win_rate_percent,
    STRING_AGG(
        date::text || ':' || CASE WHEN won = 1 THEN 'W' ELSE 'L' END,
        ', '
        ORDER BY date DESC
    ) as match_history
FROM pairings
GROUP BY player1, player2
HAVING COUNT(*) >= 3  -- ✅ CHANGED FROM 2 TO 3
ORDER BY win_rate_percent DESC, wins_together DESC, player1, player2
LIMIT 10;  -- ✅ ADDED LIMIT 10


-- ================================================================
-- 10. RAW RESULTS DATA - FOR MANUAL VERIFICATION
-- Expected: All match results with player names
-- ================================================================
SELECT 
    r.match_date,
    p.name as player,
    r.points,
    lt.team_name,
    r.submitted_by as submitted_by_user_id
FROM results r
JOIN players p ON r.player_id = p.id
LEFT JOIN locked_teams lt ON r.player_id = lt.player_id AND r.match_date = lt.date
WHERE r.game_id = 1
ORDER BY r.match_date DESC, lt.team_name, p.name;


-- ================================================================
-- 11. DATA QUALITY CHECKS
-- Expected: Should return 0 rows (no issues found)
-- ================================================================

-- Check for NULL points that shouldn't be there
SELECT 
    'NULL_POINTS_CHECK' as check_name,
    COUNT(*) as issue_count,
    STRING_AGG(player_id::text || ':' || match_date::text, ', ') as affected_records
FROM results
WHERE game_id = 1 AND points IS NULL
GROUP BY check_name
HAVING COUNT(*) > 0;

-- Check for invalid point values
SELECT 
    'INVALID_POINTS_CHECK' as check_name,
    COUNT(*) as issue_count,
    STRING_AGG(player_id::text || ':' || match_date::text || ':' || points::text, ', ') as affected_records
FROM results
WHERE game_id = 1 AND points NOT IN (0, 1, 3)
GROUP BY check_name
HAVING COUNT(*) > 0;

-- Check for duplicate results
SELECT 
    'DUPLICATE_RESULTS_CHECK' as check_name,
    COUNT(*) as issue_count,
    STRING_AGG(player_id::text || ':' || match_date::text, ', ') as affected_records
FROM (
    SELECT player_id, match_date, COUNT(*) as cnt
    FROM results
    WHERE game_id = 1
    GROUP BY player_id, match_date
    HAVING COUNT(*) > 1
) dupes
GROUP BY check_name;


-- ================================================================
-- 12. SUMMARY STATISTICS - QUICK OVERVIEW
-- ================================================================
SELECT 
    'TOTAL_MATCHES' as metric,
    COUNT(DISTINCT match_date) as value
FROM results WHERE game_id = 1 AND points IS NOT NULL
UNION ALL
SELECT 
    'TOTAL_PLAYERS',
    COUNT(DISTINCT player_id)
FROM results WHERE game_id = 1 AND points IS NOT NULL
UNION ALL
SELECT 
    'TOTAL_RESULTS_RECORDS',
    COUNT(*)
FROM results WHERE game_id = 1 AND points IS NOT NULL
UNION ALL
SELECT 
    'TOTAL_POINTS_AWARDED',
    SUM(points)::int
FROM results WHERE game_id = 1 AND points IS NOT NULL
UNION ALL
SELECT 
    'AVG_POINTS_PER_MATCH',
    ROUND(AVG(match_total), 1)::int
FROM (
    SELECT match_date, SUM(points) as match_total
    FROM results 
    WHERE game_id = 1 AND points IS NOT NULL
    GROUP BY match_date
) x;
