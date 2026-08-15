-- database: youtube_analytics.db
-- ====================================================================
-- Project: YouTube Comments & Video Popularity Multi-Table Analytics
-- Author: Deepika Bhadri
-- Database: SQLite
-- ====================================================================

-- --------------------------------------------------------------------
-- 1. Keyword & Topic Performance Analysis
-- --------------------------------------------------------------------
SELECT 
    CASE 
        WHEN LOWER(v.Title) LIKE '%tutorial%' OR LOWER(v.Title) LIKE '%how to%' THEN 'Educational / Tutorial'
        WHEN LOWER(v.Title) LIKE '%review%' OR LOWER(v.Title) LIKE '%unboxing%' THEN 'Product Review'
        WHEN LOWER(v.Title) LIKE '%music%' OR LOWER(v.Title) LIKE '%song%' THEN 'Music & Audio'
        WHEN LOWER(v.Title) LIKE '%vlog%' THEN 'Vlog / Lifestyle'
        ELSE 'General Entertainment'
    END AS content_category,
    COUNT(DISTINCT v."Video ID") AS total_videos,
    ROUND(AVG(v.Views), 0) AS avg_views,
    ROUND(AVG(v.Likes), 0) AS avg_likes,
    ROUND(AVG(v."Comments"), 0) AS avg_comments
FROM videos v
WHERE v.Views > 0
GROUP BY 1
ORDER BY avg_views DESC;


-- --------------------------------------------------------------------
-- 2. Multi-Table JOIN: Views vs. Comment Sentiment
-- --------------------------------------------------------------------
SELECT 
    v."Video ID" AS video_id,
    v.Title AS video_title,
    v.Views AS total_views,
    COUNT(c.Comment) AS total_analyzed_comments,
    ROUND(AVG(CAST(c.Sentiment AS FLOAT)), 2) AS avg_sentiment_score,
    ROUND((v.Likes * 100.0) / NULLIF(v.Views, 0), 2) AS like_to_view_ratio
FROM videos v
INNER JOIN comments c ON v."Video ID" = c."Video ID"
GROUP BY v."Video ID", v.Title, v.Views, v.Likes
HAVING COUNT(c.Comment) >= 5
ORDER BY v.Views DESC
LIMIT 15;


-- --------------------------------------------------------------------
-- 3. Top Liked Comments & Alignment with Video Views
-- --------------------------------------------------------------------
SELECT 
    v.Title AS video_title,
    c.Comment AS comment_text,
    c.Likes AS comment_likes,
    c.Sentiment AS comment_sentiment,
    v.Views AS video_views
FROM comments c
JOIN videos v ON c."Video ID" = v."Video ID"
ORDER BY c.Likes DESC
LIMIT 10;


-- --------------------------------------------------------------------
-- 4. Comment Volume vs. Sentiment Breakdown
-- --------------------------------------------------------------------
SELECT 
    CASE 
        WHEN v."Comments" >= 5000 THEN 'High Discussion (>5k)'
        WHEN v."Comments" BETWEEN 1000 AND 4999 THEN 'Moderate Discussion (1k-5k)'
        ELSE 'Low Discussion (<1k)'
    END AS discussion_tier,
    COUNT(DISTINCT v."Video ID") AS total_videos,
    ROUND(AVG(v.Views), 0) AS avg_views,
    ROUND(AVG(CAST(c.Sentiment AS FLOAT)), 2) AS avg_sentiment
FROM videos v
JOIN comments c ON v."Video ID" = c."Video ID"
GROUP BY 1
ORDER BY avg_views DESC;