-- Profile pictures of users (decision 0055): the URL of the user's Google profile picture, sent
-- by the app. Empty until the app has sent one.
ALTER TABLE users ADD COLUMN picture_url TEXT CHECK (picture_url ~ '^https://' AND length(picture_url) <= 2048);
