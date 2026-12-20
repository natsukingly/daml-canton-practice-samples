-- 7. 関数の列名（旧版の domain_id・created_at_ix は無く、synchronizer_id・activated_at_ix になっている）
select string_agg(attname, ', ' order by attnum) as activation_columns from pg_attribute where attrelid = 'activation'::regclass and attnum > 0;
select string_agg(attname, ', ' order by attnum) as deactivation_columns from pg_attribute where attrelid = 'deactivation'::regclass and attnum > 0;
-- 8. 旧版の列名で書くと失敗する
select created_at_ix, domain_id from activations('collateral-app-main:Collateral.Asset:Asset') limit 1;
-- 9. creates() / archives() も残っている
select count(*) as creates from creates('collateral-app-main:Collateral.Asset:Asset');
select count(*) as archives from archives('collateral-app-main:Collateral.Asset:Asset');
-- 10. パッケージ名に # を付けると見つからない
select count(*) from active('#collateral-app-main:Collateral.Asset:Asset');
