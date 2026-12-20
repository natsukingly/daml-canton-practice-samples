-- 2'. 保有者・保管機関・銘柄ごとの担保中の数量。束ねるのは完全な party ID で、短い名前は表示だけに使う
select split_part(payload->>'owner', '::', 1) as owner_name,
       split_part(payload->>'custodian', '::', 1) as custodian_name,
       payload->>'instrumentId' as instrument,
       sum((payload->>'amount')::numeric) as pledged_amount, count(*) as assets,
       payload->>'owner' as owner
from active('collateral-app-main:Collateral.Asset:Asset')
where jsonb_typeof(payload->'lock') = 'object'
group by payload->>'owner', payload->>'custodian', payload->>'instrumentId'
order by owner_name, instrument;

-- 3'. 担保権者ごとの未処理の依頼。束ねるのは完全な party ID
select split_part(pledgee, '::', 1) as pledgee_name, kind, count(*), pledgee
from (select payload->>'pledgee' as pledgee, 'PledgeRequest' as kind
      from active('collateral-app-main:Collateral.Pledge:PledgeRequest')
      union all
      select payload->>'pledgee', 'WithdrawalRequest'
      from active('collateral-app-main:Collateral.Pledge:WithdrawalRequest')) r
group by pledgee, kind
order by pledgee_name, kind;
