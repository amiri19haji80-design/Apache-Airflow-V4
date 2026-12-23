SELECT toTypeName(interaction_date) AS core_type FROM gamma.crm_interactions_gold LIMIT 1



DESCRIBE TABLE s3(factory, url='https://ecs-s3-uk-direct.uk.net.intra/uk-prd-s3-v2-dfactory-p/production/gold/crm_interactions/**', format='Parquet')