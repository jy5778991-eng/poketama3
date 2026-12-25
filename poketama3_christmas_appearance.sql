-- Poketama3: Preserve each player's Christmas Edition appearance in public team snapshots.
-- Run once in Supabase SQL Editor. Safe to run again.
-- Does not change growth, levels, experience, coins, RP, or battle stats.
BEGIN;

CREATE OR REPLACE FUNCTION public.pota3_project_christmas_appearance()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $$
DECLARE
  claimed boolean := COALESCE(NEW.growth_state->'eventClaims'->'christmasEdition2026' = 'true'::jsonb, false);
  selected jsonb := NEW.growth_state->'christmasLooks';
BEGIN
  IF jsonb_typeof(NEW.team) IS DISTINCT FROM 'array' THEN
    RETURN NEW;
  END IF;
  IF jsonb_typeof(selected) IS DISTINCT FROM 'array' THEN
    selected := '[]'::jsonb;
  END IF;

  SELECT COALESCE(jsonb_agg(
    CASE
      WHEN jsonb_typeof(pet) IS DISTINCT FROM 'object' THEN pet
      WHEN claimed AND group_key IS NOT NULL AND selected @> jsonb_build_array(group_key)
        THEN (pet - 'appearance') || jsonb_build_object('appearance', 'christmas2026'::text)
      ELSE pet - 'appearance'
    END ORDER BY ord), '[]'::jsonb)
  INTO NEW.team
  FROM (
    SELECT pet, ord, CASE
      WHEN pet->>'id' IN ('172', '25', '26') THEN 172
      WHEN pet->>'id' IN ('446', '143') THEN 446
      WHEN pet->>'id' IN ('133') THEN 133
      WHEN pet->>'id' IN ('50', '51') THEN 50
      WHEN pet->>'id' IN ('175', '176', '468') THEN 175
      WHEN pet->>'id' IN ('173', '35', '36') THEN 173
      WHEN pet->>'id' IN ('174', '39', '40') THEN 174
      WHEN pet->>'id' IN ('131') THEN 131
      WHEN pet->>'id' IN ('58', '59') THEN 58
      WHEN pet->>'id' IN ('179', '180', '181') THEN 179
      ELSE NULL
    END AS group_key
    FROM jsonb_array_elements(NEW.team) WITH ORDINALITY AS t(pet, ord)
  ) AS mapped;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS zz_pota3_project_christmas_appearance ON public.players;
CREATE TRIGGER zz_pota3_project_christmas_appearance
BEFORE INSERT OR UPDATE OF team, growth_state ON public.players
FOR EACH ROW EXECUTE FUNCTION public.pota3_project_christmas_appearance();

COMMIT;
