INSERT INTO gamma.user_clients (GlobalUID, UserKey, MarketingClientCode, VisibilityType)
VALUES ('h96783', NULL, '1-T6PO5Q', 'P');



SELECT count()
FROM gamma.crm_interactions_gold
WHERE marketing_client_id IN (SELECT MarketingClientCode FROM gamma.user_clients WHERE GlobalUID = 'h96783')
SETTINGS uid_setting = 'h95527';