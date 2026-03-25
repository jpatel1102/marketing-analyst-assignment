-- 1) Example raw staging tables
CREATE TABLE IF NOT EXISTS facebook_ads_raw (
    date DATE,
    campaign_id TEXT,
    campaign_name TEXT,
    ad_set_id TEXT,
    ad_set_name TEXT,
    impressions BIGINT,
    clicks BIGINT,
    spend NUMERIC(12,2),
    conversions BIGINT,
    video_views BIGINT,
    engagement_rate NUMERIC(10,4),
    reach BIGINT,
    frequency NUMERIC(10,2)
);

CREATE TABLE IF NOT EXISTS google_ads_raw (
    date DATE,
    campaign_id TEXT,
    campaign_name TEXT,
    ad_group_id TEXT,
    ad_group_name TEXT,
    impressions BIGINT,
    clicks BIGINT,
    cost NUMERIC(12,2),
    conversions BIGINT,
    conversion_value NUMERIC(12,2),
    ctr NUMERIC(10,4),
    avg_cpc NUMERIC(10,2),
    quality_score NUMERIC(10,2),
    search_impression_share NUMERIC(10,4)
);

CREATE TABLE IF NOT EXISTS tiktok_ads_raw (
    date DATE,
    campaign_id TEXT,
    campaign_name TEXT,
    adgroup_id TEXT,
    adgroup_name TEXT,
    impressions BIGINT,
    clicks BIGINT,
    cost NUMERIC(12,2),
    conversions BIGINT,
    video_views BIGINT,
    video_watch_25 BIGINT,
    video_watch_50 BIGINT,
    video_watch_75 BIGINT,
    video_watch_100 BIGINT,
    likes BIGINT,
    shares BIGINT,
    comments BIGINT
);

-- 2) Unified fact table
DROP TABLE IF EXISTS ads_unified;

CREATE TABLE ads_unified AS
WITH facebook AS (
    SELECT
        date,
        'Facebook' AS channel,
        campaign_id,
        campaign_name,
        ad_set_id AS ad_entity_id,
        ad_set_name AS ad_entity_name,
        impressions,
        clicks,
        spend,
        conversions,
        CAST(NULL AS NUMERIC(12,2)) AS conversion_value,
        video_views,
        reach,
        frequency,
        engagement_rate,
        CAST(NULL AS NUMERIC(10,4)) AS ctr,
        CAST(NULL AS NUMERIC(10,2)) AS avg_cpc,
        CAST(NULL AS NUMERIC(10,2)) AS quality_score,
        CAST(NULL AS NUMERIC(10,4)) AS search_impression_share,
        CAST(NULL AS BIGINT) AS video_watch_25,
        CAST(NULL AS BIGINT) AS video_watch_50,
        CAST(NULL AS BIGINT) AS video_watch_75,
        CAST(NULL AS BIGINT) AS video_watch_100,
        CAST(NULL AS BIGINT) AS likes,
        CAST(NULL AS BIGINT) AS shares,
        CAST(NULL AS BIGINT) AS comments,
        CAST(NULL AS BIGINT) AS engagements
    FROM facebook_ads_raw
),
google AS (
    SELECT
        date,
        'Google' AS channel,
        campaign_id,
        campaign_name,
        ad_group_id AS ad_entity_id,
        ad_group_name AS ad_entity_name,
        impressions,
        clicks,
        cost AS spend,
        conversions,
        conversion_value,
        CAST(NULL AS BIGINT) AS video_views,
        CAST(NULL AS BIGINT) AS reach,
        CAST(NULL AS NUMERIC(10,2)) AS frequency,
        CAST(NULL AS NUMERIC(10,4)) AS engagement_rate,
        ctr,
        avg_cpc,
        quality_score,
        search_impression_share,
        CAST(NULL AS BIGINT) AS video_watch_25,
        CAST(NULL AS BIGINT) AS video_watch_50,
        CAST(NULL AS BIGINT) AS video_watch_75,
        CAST(NULL AS BIGINT) AS video_watch_100,
        CAST(NULL AS BIGINT) AS likes,
        CAST(NULL AS BIGINT) AS shares,
        CAST(NULL AS BIGINT) AS comments,
        CAST(NULL AS BIGINT) AS engagements
    FROM google_ads_raw
),
tiktok AS (
    SELECT
        date,
        'TikTok' AS channel,
        campaign_id,
        campaign_name,
        adgroup_id AS ad_entity_id,
        adgroup_name AS ad_entity_name,
        impressions,
        clicks,
        cost AS spend,
        conversions,
        CAST(NULL AS NUMERIC(12,2)) AS conversion_value,
        video_views,
        CAST(NULL AS BIGINT) AS reach,
        CAST(NULL AS NUMERIC(10,2)) AS frequency,
        CAST(NULL AS NUMERIC(10,4)) AS engagement_rate,
        CAST(NULL AS NUMERIC(10,4)) AS ctr,
        CAST(NULL AS NUMERIC(10,2)) AS avg_cpc,
        CAST(NULL AS NUMERIC(10,2)) AS quality_score,
        CAST(NULL AS NUMERIC(10,4)) AS search_impression_share,
        video_watch_25,
        video_watch_50,
        video_watch_75,
        video_watch_100,
        likes,
        shares,
        comments,
        (COALESCE(likes,0) + COALESCE(shares,0) + COALESCE(comments,0)) AS engagements
    FROM tiktok_ads_raw
),
all_channels AS (
    SELECT * FROM facebook
    UNION ALL
    SELECT * FROM google
    UNION ALL
    SELECT * FROM tiktok
)
SELECT
    *,
    CASE WHEN impressions > 0 THEN clicks::NUMERIC / impressions ELSE NULL END AS calc_ctr,
    CASE WHEN clicks > 0 THEN spend / clicks ELSE NULL END AS calc_cpc,
    CASE WHEN impressions > 0 THEN spend * 1000.0 / impressions ELSE NULL END AS calc_cpm,
    CASE WHEN clicks > 0 THEN conversions::NUMERIC / clicks ELSE NULL END AS calc_cvr,
    CASE WHEN spend > 0 AND conversion_value IS NOT NULL THEN conversion_value / spend ELSE NULL END AS calc_roas,
    CASE WHEN impressions > 0 AND video_views IS NOT NULL THEN video_views::NUMERIC / impressions ELSE NULL END AS calc_view_rate,
    CASE WHEN impressions > 0 AND engagements IS NOT NULL THEN engagements::NUMERIC / impressions ELSE NULL END AS calc_engagement_rate,
    CASE WHEN video_views > 0 AND video_watch_100 IS NOT NULL THEN video_watch_100::NUMERIC / video_views ELSE NULL END AS calc_video_completion_rate
FROM all_channels;

-- 3) Dashboard-ready daily summary
DROP VIEW IF EXISTS ads_daily_summary;
CREATE VIEW ads_daily_summary AS
SELECT
    date,
    channel,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(spend) AS spend,
    SUM(conversions) AS conversions,
    SUM(conversion_value) AS conversion_value,
    SUM(video_views) AS video_views,
    SUM(engagements) AS engagements,
    CASE WHEN SUM(impressions) > 0 THEN SUM(clicks)::NUMERIC / SUM(impressions) END AS ctr,
    CASE WHEN SUM(clicks) > 0 THEN SUM(spend) / SUM(clicks) END AS cpc,
    CASE WHEN SUM(impressions) > 0 THEN SUM(spend) * 1000.0 / SUM(impressions) END AS cpm,
    CASE WHEN SUM(clicks) > 0 THEN SUM(conversions)::NUMERIC / SUM(clicks) END AS cvr,
    CASE WHEN SUM(spend) > 0 THEN SUM(conversion_value) / SUM(spend) END AS roas,
    CASE WHEN SUM(impressions) > 0 THEN SUM(video_views)::NUMERIC / SUM(impressions) END AS view_rate,
    CASE WHEN SUM(impressions) > 0 THEN SUM(engagements)::NUMERIC / SUM(impressions) END AS engagement_rate
FROM ads_unified
GROUP BY 1, 2;

-- 4) Dashboard-ready campaign summary
DROP VIEW IF EXISTS ads_campaign_summary;
CREATE VIEW ads_campaign_summary AS
SELECT
    channel,
    campaign_name,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(spend) AS spend,
    SUM(conversions) AS conversions,
    SUM(conversion_value) AS conversion_value,
    SUM(video_views) AS video_views,
    SUM(engagements) AS engagements,
    CASE WHEN SUM(impressions) > 0 THEN SUM(clicks)::NUMERIC / SUM(impressions) END AS ctr,
    CASE WHEN SUM(clicks) > 0 THEN SUM(spend) / SUM(clicks) END AS cpc,
    CASE WHEN SUM(impressions) > 0 THEN SUM(spend) * 1000.0 / SUM(impressions) END AS cpm,
    CASE WHEN SUM(clicks) > 0 THEN SUM(conversions)::NUMERIC / SUM(clicks) END AS cvr,
    CASE WHEN SUM(spend) > 0 THEN SUM(conversion_value) / SUM(spend) END AS roas,
    CASE WHEN SUM(impressions) > 0 THEN SUM(video_views)::NUMERIC / SUM(impressions) END AS view_rate,
    CASE WHEN SUM(impressions) > 0 THEN SUM(engagements)::NUMERIC / SUM(impressions) END AS engagement_rate,
    CASE WHEN SUM(video_views) > 0 THEN SUM(video_watch_100)::NUMERIC / SUM(video_views) END AS video_completion_rate
FROM ads_unified
GROUP BY 1, 2;

-- 5) Example analysis queries
-- Overall channel performance
SELECT
    channel,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(spend) AS spend,
    SUM(conversions) AS conversions,
    SUM(conversion_value) AS conversion_value,
    ROUND(CASE WHEN SUM(impressions) > 0 THEN SUM(clicks)::NUMERIC / SUM(impressions) END, 4) AS ctr,
    ROUND(CASE WHEN SUM(clicks) > 0 THEN SUM(spend) / SUM(clicks) END, 2) AS cpc,
    ROUND(CASE WHEN SUM(clicks) > 0 THEN SUM(conversions)::NUMERIC / SUM(clicks) END, 4) AS cvr,
    ROUND(CASE WHEN SUM(spend) > 0 THEN SUM(conversion_value) / SUM(spend) END, 2) AS roas
FROM ads_unified
GROUP BY 1
ORDER BY spend DESC;

-- Top campaigns by conversions
SELECT
    channel,
    campaign_name,
    SUM(spend) AS spend,
    SUM(conversions) AS conversions,
    SUM(conversion_value) AS conversion_value,
    ROUND(CASE WHEN SUM(spend) > 0 THEN SUM(conversion_value) / SUM(spend) END, 2) AS roas
FROM ads_unified
GROUP BY 1, 2
ORDER BY conversions DESC, spend DESC;

