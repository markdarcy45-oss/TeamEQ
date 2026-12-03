/* ============================================
   Teams.db — Maintenance Package
   - Rebuild RankView (Excel-style ranking)
   - Create RankAudit view
   - Create index on RESULTS(Date)
   - Run sanity check
   --------------------------------------------
   ASSUMPTIONS: RESULTS table has these columns:
     ID, Date,
     Alan, Bermo, Brian, DArcy, Ez, Gav, Greg, Hanno, Lars, Mick, Niall, Paddy, Quinner,
     LastChangeTMS,
     Barry, Declan, Jonny
   (16 player columns total; adjust if you add/remove players)
   ============================================ */

-- 1) Helpful index for date filtering/sorting
CREATE INDEX IF NOT EXISTS idx_results_date ON RESULTS(Date);

-- 2) Recreate RankView to match Excel-style RANK.EQ over total Points
--    (Lowest points = Rank 1, ties share the same rank)
DROP VIEW IF EXISTS RankView;

CREATE VIEW RankView AS
SELECT Player, MP, Wins, Draws, Losses, Points,
       RANK() OVER (ORDER BY Points) AS Rank
FROM (
    SELECT 'Alan'    AS Player,
           COUNT(CASE WHEN Alan    IS NOT NULL THEN 1 END) AS MP,
           COUNT(CASE WHEN Alan    = 3 THEN 1 END)         AS Wins,
           COUNT(CASE WHEN Alan    = 1 THEN 1 END)         AS Draws,
           COUNT(CASE WHEN Alan    = 0 THEN 1 END)         AS Losses,
           SUM(COALESCE(Alan,    0))                       AS Points
    FROM RESULTS
    UNION ALL
    SELECT 'Bermo',
           COUNT(CASE WHEN Bermo   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Bermo   = 3 THEN 1 END),
           COUNT(CASE WHEN Bermo   = 1 THEN 1 END),
           COUNT(CASE WHEN Bermo   = 0 THEN 1 END),
           SUM(COALESCE(Bermo,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Brian',
           COUNT(CASE WHEN Brian   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Brian   = 3 THEN 1 END),
           COUNT(CASE WHEN Brian   = 1 THEN 1 END),
           COUNT(CASE WHEN Brian   = 0 THEN 1 END),
           SUM(COALESCE(Brian,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'DArcy',
           COUNT(CASE WHEN DArcy   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN DArcy   = 3 THEN 1 END),
           COUNT(CASE WHEN DArcy   = 1 THEN 1 END),
           COUNT(CASE WHEN DArcy   = 0 THEN 1 END),
           SUM(COALESCE(DArcy,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Ez',
           COUNT(CASE WHEN Ez      IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Ez      = 3 THEN 1 END),
           COUNT(CASE WHEN Ez      = 1 THEN 1 END),
           COUNT(CASE WHEN Ez      = 0 THEN 1 END),
           SUM(COALESCE(Ez,      0))
    FROM RESULTS
    UNION ALL
    SELECT 'Gav',
           COUNT(CASE WHEN Gav     IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Gav     = 3 THEN 1 END),
           COUNT(CASE WHEN Gav     = 1 THEN 1 END),
           COUNT(CASE WHEN Gav     = 0 THEN 1 END),
           SUM(COALESCE(Gav,     0))
    FROM RESULTS
    UNION ALL
    SELECT 'Greg',
           COUNT(CASE WHEN Greg    IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Greg    = 3 THEN 1 END),
           COUNT(CASE WHEN Greg    = 1 THEN 1 END),
           COUNT(CASE WHEN Greg    = 0 THEN 1 END),
           SUM(COALESCE(Greg,    0))
    FROM RESULTS
    UNION ALL
    SELECT 'Hanno',
           COUNT(CASE WHEN Hanno   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Hanno   = 3 THEN 1 END),
           COUNT(CASE WHEN Hanno   = 1 THEN 1 END),
           COUNT(CASE WHEN Hanno   = 0 THEN 1 END),
           SUM(COALESCE(Hanno,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Lars',
           COUNT(CASE WHEN Lars    IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Lars    = 3 THEN 1 END),
           COUNT(CASE WHEN Lars    = 1 THEN 1 END),
           COUNT(CASE WHEN Lars    = 0 THEN 1 END),
           SUM(COALESCE(Lars,    0))
    FROM RESULTS
    UNION ALL
    SELECT 'Mick',
           COUNT(CASE WHEN Mick    IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Mick    = 3 THEN 1 END),
           COUNT(CASE WHEN Mick    = 1 THEN 1 END),
           COUNT(CASE WHEN Mick    = 0 THEN 1 END),
           SUM(COALESCE(Mick,    0))
    FROM RESULTS
    UNION ALL
    SELECT 'Niall',
           COUNT(CASE WHEN Niall   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Niall   = 3 THEN 1 END),
           COUNT(CASE WHEN Niall   = 1 THEN 1 END),
           COUNT(CASE WHEN Niall   = 0 THEN 1 END),
           SUM(COALESCE(Niall,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Paddy',
           COUNT(CASE WHEN Paddy   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Paddy   = 3 THEN 1 END),
           COUNT(CASE WHEN Paddy   = 1 THEN 1 END),
           COUNT(CASE WHEN Paddy   = 0 THEN 1 END),
           SUM(COALESCE(Paddy,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Quinner',
           COUNT(CASE WHEN Quinner IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Quinner = 3 THEN 1 END),
           COUNT(CASE WHEN Quinner = 1 THEN 1 END),
           COUNT(CASE WHEN Quinner = 0 THEN 1 END),
           SUM(COALESCE(Quinner, 0))
    FROM RESULTS
    UNION ALL
    SELECT 'Barry',
           COUNT(CASE WHEN Barry   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Barry   = 3 THEN 1 END),
           COUNT(CASE WHEN Barry   = 1 THEN 1 END),
           COUNT(CASE WHEN Barry   = 0 THEN 1 END),
           SUM(COALESCE(Barry,   0))
    FROM RESULTS
    UNION ALL
    SELECT 'Declan',
            COUNT(CASE WHEN Declan  IS NOT NULL THEN 1 END),
            COUNT(CASE WHEN Declan  = 3 THEN 1 END),
            COUNT(CASE WHEN Declan  = 1 THEN 1 END),
            COUNT(CASE WHEN Declan  = 0 THEN 1 END),
            SUM(COALESCE(Declan,  0))
    FROM RESULTS
    UNION ALL
    SELECT 'Jonny',
           COUNT(CASE WHEN Jonny   IS NOT NULL THEN 1 END),
           COUNT(CASE WHEN Jonny   = 3 THEN 1 END),
           COUNT(CASE WHEN Jonny   = 1 THEN 1 END),
           COUNT(CASE WHEN Jonny   = 0 THEN 1 END),
           SUM(COALESCE(Jonny,   0))
    FROM RESULTS
);

-- 3) Create an audit view that flags any points mismatches (should be empty)
DROP VIEW IF EXISTS RankAudit;

CREATE VIEW RankAudit AS
SELECT rv.Player,
       rv.MP, rv.Wins, rv.Draws, rv.Losses, rv.Points,
       chk.calc_points,
       (rv.Points - chk.calc_points) AS delta
FROM RankView rv
JOIN (
    SELECT 'Alan'    AS Player, SUM(COALESCE(Alan,    0)) AS calc_points FROM RESULTS
    UNION ALL SELECT 'Bermo',   SUM(COALESCE(Bermo,   0)) FROM RESULTS
    UNION ALL SELECT 'Brian',   SUM(COALESCE(Brian,   0)) FROM RESULTS
    UNION ALL SELECT 'DArcy',   SUM(COALESCE(DArcy,   0)) FROM RESULTS
    UNION ALL SELECT 'Ez',      SUM(COALESCE(Ez,      0)) FROM RESULTS
    UNION ALL SELECT 'Gav',     SUM(COALESCE(Gav,     0)) FROM RESULTS
    UNION ALL SELECT 'Greg',    SUM(COALESCE(Greg,    0)) FROM RESULTS
    UNION ALL SELECT 'Hanno',   SUM(COALESCE(Hanno,   0)) FROM RESULTS
    UNION ALL SELECT 'Lars',    SUM(COALESCE(Lars,    0)) FROM RESULTS
    UNION ALL SELECT 'Mick',    SUM(COALESCE(Mick,    0)) FROM RESULTS
    UNION ALL SELECT 'Niall',   SUM(COALESCE(Niall,   0)) FROM RESULTS
    UNION ALL SELECT 'Paddy',   SUM(COALESCE(Paddy,   0)) FROM RESULTS
    UNION ALL SELECT 'Quinner', SUM(COALESCE(Quinner, 0)) FROM RESULTS
    UNION ALL SELECT 'Barry',   SUM(COALESCE(Barry,   0)) FROM RESULTS
    UNION ALL SELECT 'Declan',  SUM(COALESCE(Declan,  0)) FROM RESULTS
    UNION ALL SELECT 'Jonny',   SUM(COALESCE(Jonny,   0)) FROM RESULTS
) AS chk
  ON chk.Player = rv.Player
WHERE rv.Points <> chk.calc_points;

-- 4) Sanity check — if this returns rows, something is off
SELECT * FROM RankAudit;
