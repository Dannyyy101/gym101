-- The template a template was copied from (decision 0064). No foreign key: that template belongs
-- to another user and may be deleted at any time.
ALTER TABLE workout_templates ADD COLUMN origin_id UUID;
