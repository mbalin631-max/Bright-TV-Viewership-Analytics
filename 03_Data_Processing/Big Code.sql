--big code
-- brighttv viewership analytics
-- big code: final analytical dataset
-- one row represents one viewing session.

with bigcode_session_base as (
   -- step 1: prepare viewing session information
   select
       v.userid0,
       v.channel2 as tv_channel,
       -- convert utc timestamp to south african time
       from_utc_timestamp(
           v.recorddate2,
           'Africa/Johannesburg'
       ) as watch_timestamp,
       -- convert elapsed viewing duration into seconds
       (
           hour(v.`Duration 2`) * 3600
           + minute(v.`Duration 2`) * 60
           + second(v.`Duration 2`)
       ) as watch_seconds
   from brightmedia.tv.viewership_clean v
),
bigcode_profile_classification as (
   -- step 2: prepare user profile and demographic information
   select
       userid,
       -- classify users into age groups
       case
           when age is null then 'unknown'
           when age < 18 then 'under 18'
           when age between 18 and 24 then '18-24'
           when age between 25 and 34 then '25-34'
           when age between 35 and 44 then '35-44'
           when age between 45 and 54 then '45-54'
           when age between 55 and 64 then '55-64'
           when age between 65 and 100 then '65+'
           when age > 100 then 'outlier - review'
       end as age_group,
       -- replace missing demographic values with unknown
       coalesce(province, 'unknown') as region,
       coalesce(race, 'unknown') as race,
       coalesce(gender, 'unknown') as gender
   from brightmedia.tv.user_profiles_clean
),
bigcode_joined_sessions as (
   -- step 3: join viewing sessions to user profiles
   -- userid is the single joining key
   select
       s.userid0,
       p.age_group,
       p.region,
       p.race,
       p.gender,
       s.watch_timestamp,
       s.tv_channel,
       s.watch_seconds
   from bigcode_session_base s
   inner join bigcode_profile_classification p
       on s.userid0 = p.userid
)
-- step 4: create the final analytical output
select
   userid0,
   age_group,
   region,
   race,
   gender,
   -- extract the south african viewing date
   cast(watch_timestamp as date) as watch_date,
   -- extract day and month names
   date_format(watch_timestamp, 'EEEE') as day_name,
   date_format(watch_timestamp, 'MMMM') as month_name,
   -- classify weekday versus weekend
   case
       when dayofweek(watch_timestamp) in (1, 7)
           then 'weekend'
       else 'weekday'
   end as day_classification,
   -- classify viewing time into agreed time buckets
   case
       when hour(watch_timestamp) between 6 and 11
           then 'morning'
       when hour(watch_timestamp) between 12 and 16
           then 'afternoon'
       when hour(watch_timestamp) between 17 and 21
           then 'evening'
       else 'night'
   end as time_bucket,
   tv_channel,
   -- calculate watch hours and minutes
   round(watch_seconds / 3600.0, 2) as watch_hours,
   round(watch_seconds / 60.0, 2) as watch_minutes,
   -- classify viewing sessions using exact seconds
   case
       when watch_seconds = 0
           then 'zero duration'
       when watch_seconds > 0 and watch_seconds < 300
           then 'short'
       when watch_seconds >= 300 and watch_seconds < 900
           then 'medium'
       when watch_seconds >= 900 and watch_seconds < 1800
           then 'long'
       when watch_seconds >= 1800
           then 'extended'
   end as viewing_span
from bigcode_joined_sessions;



--unique users and viewing sessions validation
select count(*) as total_sessions,
       count(distinct userid0) as unique_users
from ( 
with bigcode_session_base as (
   -- step 1: prepare viewing session information
   select
       v.userid0,
       v.channel2 as tv_channel,
       -- convert utc timestamp to south african time
       from_utc_timestamp(
           v.recorddate2,
           'Africa/Johannesburg'
       ) as watch_timestamp,
       -- convert elapsed viewing duration into seconds
       (
           hour(v.`Duration 2`) * 3600
           + minute(v.`Duration 2`) * 60
           + second(v.`Duration 2`)
       ) as watch_seconds
   from brightmedia.tv.viewership_clean v
),
bigcode_profile_classification as (
   -- step 2: prepare user profile and demographic information
   select
       userid,
       -- classify users into age groups
       case
           when age is null then 'unknown'
           when age < 18 then 'under 18'
           when age between 18 and 24 then '18-24'
           when age between 25 and 34 then '25-34'
           when age between 35 and 44 then '35-44'
           when age between 45 and 54 then '45-54'
           when age between 55 and 64 then '55-64'
           when age between 65 and 100 then '65+'
           when age > 100 then 'outlier - review'
       end as age_group,
       -- replace missing demographic values with unknown
       coalesce(province, 'unknown') as region,
       coalesce(race, 'unknown') as race,
       coalesce(gender, 'unknown') as gender
   from brightmedia.tv.user_profiles_clean
),
bigcode_joined_sessions as (
   -- step 3: join viewing sessions to user profiles
   -- userid is the single joining key
   select
       s.userid0,
       p.age_group,
       p.region,
       p.race,
       p.gender,
       s.watch_timestamp,
       s.tv_channel,
       s.watch_seconds
   from bigcode_session_base s
   inner join bigcode_profile_classification p
       on s.userid0 = p.userid
)
-- step 4: create the final analytical output
select
   userid0,
   age_group,
   region,
   race,
   gender,
   -- extract the south african viewing date
   cast(watch_timestamp as date) as watch_date,
   -- extract day and month names
   date_format(watch_timestamp, 'EEEE') as day_name,
   date_format(watch_timestamp, 'MMMM') as month_name,
   -- classify weekday versus weekend
   case
       when dayofweek(watch_timestamp) in (1, 7)
           then 'weekend'
       else 'weekday'
   end as day_classification,
   -- classify viewing time into agreed time buckets
   case
       when hour(watch_timestamp) between 6 and 11
           then 'morning'
       when hour(watch_timestamp) between 12 and 16
           then 'afternoon'
       when hour(watch_timestamp) between 17 and 21
           then 'evening'
       else 'night'
   end as time_bucket,
   tv_channel,
   -- calculate watch hours and minutes
   round(watch_seconds / 3600.0, 2) as watch_hours,
   round(watch_seconds / 60.0, 2) as watch_minutes,
   -- classify viewing sessions using exact seconds
   case
       when watch_seconds = 0
           then 'zero duration'
       when watch_seconds > 0 and watch_seconds < 300
           then 'short'
       when watch_seconds >= 300 and watch_seconds < 900
           then 'medium'
       when watch_seconds >= 900 and watch_seconds < 1800
           then 'long'
       when watch_seconds >= 1800
           then 'extended'
   end as viewing_span
from bigcode_joined_sessions) as final_dataset;



--viewing duration validation
select
    viewing_span,
    count(*) as total_sessions,
    round(sum(watch_minutes), 2) as total_watch_minutes
from (
    with bigcode_session_base as (
   -- step 1: prepare viewing session information
   select
       v.userid0,
       v.channel2 as tv_channel,
       -- convert utc timestamp to south african time
       from_utc_timestamp(
           v.recorddate2,
           'Africa/Johannesburg'
       ) as watch_timestamp,
       -- convert elapsed viewing duration into seconds
       (
           hour(v.`Duration 2`) * 3600
           + minute(v.`Duration 2`) * 60
           + second(v.`Duration 2`)
       ) as watch_seconds
   from brightmedia.tv.viewership_clean v
),
bigcode_profile_classification as (
   -- step 2: prepare user profile and demographic information
   select
       userid,
       -- classify users into age groups
       case
           when age is null then 'unknown'
           when age < 18 then 'under 18'
           when age between 18 and 24 then '18-24'
           when age between 25 and 34 then '25-34'
           when age between 35 and 44 then '35-44'
           when age between 45 and 54 then '45-54'
           when age between 55 and 64 then '55-64'
           when age between 65 and 100 then '65+'
           when age > 100 then 'outlier - review'
       end as age_group,
       -- replace missing demographic values with unknown
       coalesce(province, 'unknown') as region,
       coalesce(race, 'unknown') as race,
       coalesce(gender, 'unknown') as gender
   from brightmedia.tv.user_profiles_clean
),
bigcode_joined_sessions as (
   -- step 3: join viewing sessions to user profiles
   -- userid is the single joining key
   select
       s.userid0,
       p.age_group,
       p.region,
       p.race,
       p.gender,
       s.watch_timestamp,
       s.tv_channel,
       s.watch_seconds
   from bigcode_session_base s
   inner join bigcode_profile_classification p
       on s.userid0 = p.userid
)
-- step 4: create the final analytical output
select
   userid0,
   age_group,
   region,
   race,
   gender,
   -- extract the south african viewing date
   cast(watch_timestamp as date) as watch_date,
   -- extract day and month names
   date_format(watch_timestamp, 'EEEE') as day_name,
   date_format(watch_timestamp, 'MMMM') as month_name,
   -- classify weekday versus weekend
   case
       when dayofweek(watch_timestamp) in (1, 7)
           then 'weekend'
       else 'weekday'
   end as day_classification,
   -- classify viewing time into agreed time buckets
   case
       when hour(watch_timestamp) between 6 and 11
           then 'morning'
       when hour(watch_timestamp) between 12 and 16
           then 'afternoon'
       when hour(watch_timestamp) between 17 and 21
           then 'evening'
       else 'night'
   end as time_bucket,
   tv_channel,
   -- calculate watch hours and minutes
   round(watch_seconds / 3600.0, 2) as watch_hours,
   round(watch_seconds / 60.0, 2) as watch_minutes,
   -- classify viewing sessions using exact seconds
   case
       when watch_seconds = 0
           then 'zero duration'
       when watch_seconds > 0 and watch_seconds < 300
           then 'short'
       when watch_seconds >= 300 and watch_seconds < 900
           then 'medium'
       when watch_seconds >= 900 and watch_seconds < 1800
           then 'long'
       when watch_seconds >= 1800
           then 'extended'
   end as viewing_span
from bigcode_joined_sessions
) as final_dataset
group by viewing_span
order by
    case viewing_span
        when 'zero duration' then 1
        when 'short' then 2
        when 'medium' then 3
        when 'long' then 4
        when 'extended' then 5
    end;


-- missing values validation
select
    sum(case when userid0 is null then 1 else 0 end) as missing_userid,
    sum(case when age_group is null then 1 else 0 end) as missing_age_group,
    sum(case when region is null then 1 else 0 end) as missing_region,
    sum(case when race is null then 1 else 0 end) as missing_race,
    sum(case when gender is null then 1 else 0 end) as missing_gender,
    sum(case when watch_date is null then 1 else 0 end) as missing_watch_date,
    sum(case when day_name is null then 1 else 0 end) as missing_day_name,
    sum(case when month_name is null then 1 else 0 end) as missing_month_name,
    sum(case when tv_channel is null then 1 else 0 end) as missing_channel,
    sum(case when viewing_span is null then 1 else 0 end) as missing_viewing_span

 from (
with bigcode_session_base as (
   -- step 1: prepare viewing session information
   select
       v.userid0,
       v.channel2 as tv_channel,
       -- convert utc timestamp to south african time
       from_utc_timestamp(
           v.recorddate2,
           'Africa/Johannesburg'
       ) as watch_timestamp,
       -- convert elapsed viewing duration into seconds
       (
           hour(v.`Duration 2`) * 3600
           + minute(v.`Duration 2`) * 60
           + second(v.`Duration 2`)
       ) as watch_seconds
   from brightmedia.tv.viewership_clean v
),
bigcode_profile_classification as (
   -- step 2: prepare user profile and demographic information
   select
       userid,
       -- classify users into age groups
       case
           when age is null then 'unknown'
           when age < 18 then 'under 18'
           when age between 18 and 24 then '18-24'
           when age between 25 and 34 then '25-34'
           when age between 35 and 44 then '35-44'
           when age between 45 and 54 then '45-54'
           when age between 55 and 64 then '55-64'
           when age between 65 and 100 then '65+'
           when age > 100 then 'outlier - review'
       end as age_group,
       -- replace missing demographic values with unknown
       coalesce(province, 'unknown') as region,
       coalesce(race, 'unknown') as race,
       coalesce(gender, 'unknown') as gender
   from brightmedia.tv.user_profiles_clean
),
bigcode_joined_sessions as (
   -- step 3: join viewing sessions to user profiles
   -- userid is the single joining key
   select
       s.userid0,
       p.age_group,
       p.region,
       p.race,
       p.gender,
       s.watch_timestamp,
       s.tv_channel,
       s.watch_seconds
   from bigcode_session_base s
   inner join bigcode_profile_classification p
       on s.userid0 = p.userid
)
-- step 4: create the final analytical output
select
   userid0,
   age_group,
   region,
   race,
   gender,
   -- extract the south african viewing date
   cast(watch_timestamp as date) as watch_date,
   -- extract day and month names
   date_format(watch_timestamp, 'EEEE') as day_name,
   date_format(watch_timestamp, 'MMMM') as month_name,
   -- classify weekday versus weekend
   case
       when dayofweek(watch_timestamp) in (1, 7)
           then 'weekend'
       else 'weekday'
   end as day_classification,
   -- classify viewing time into agreed time buckets
   case
       when hour(watch_timestamp) between 6 and 11
           then 'morning'
       when hour(watch_timestamp) between 12 and 16
           then 'afternoon'
       when hour(watch_timestamp) between 17 and 21
           then 'evening'
       else 'night'
   end as time_bucket,
   tv_channel,
   -- calculate watch hours and minutes
   round(watch_seconds / 3600.0, 2) as watch_hours,
   round(watch_seconds / 60.0, 2) as watch_minutes,
   -- classify viewing sessions using exact seconds
   case
       when watch_seconds = 0
           then 'zero duration'
       when watch_seconds > 0 and watch_seconds < 300
           then 'short'
       when watch_seconds >= 300 and watch_seconds < 900
           then 'medium'
       when watch_seconds >= 900 and watch_seconds < 1800
           then 'long'
       when watch_seconds >= 1800
           then 'extended'
   end as viewing_span
from bigcode_joined_sessions
) as final_dataset;
