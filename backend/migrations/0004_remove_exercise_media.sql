-- Media will be designed later; the single image and video URL would not have lasted.
ALTER TABLE exercises
    DROP COLUMN image_url,
    DROP COLUMN video_url;
