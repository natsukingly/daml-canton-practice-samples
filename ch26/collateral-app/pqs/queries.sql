-- 1. いま有効な資産（担保中かどうか）
select instrument, amount, pledge_id
from (select payload->>'instrumentId' as instrument, (payload->>'amount')::numeric as amount,
             payload->'lock'->>'pledgeId' as pledge_id
      from active('collateral-app-main:Collateral.Asset:Asset')) a
order by instrument, amount;

-- 2. 保有者ごとの担保中の数量（lock が null でない Asset の合計）
select split_part(payload->>'owner', '::', 1) as owner,
       sum((payload->>'amount')::numeric) as pledged_amount, count(*) as assets
from active('collateral-app-main:Collateral.Asset:Asset')
where jsonb_typeof(payload->'lock') = 'object'
group by 1;

-- 3. 担保権者ごとの未処理の依頼（差し入れの依頼と引き出しの依頼）
select split_part(payload->>'pledgee', '::', 1) as pledgee, 'PledgeRequest' as kind, count(*)
from active('collateral-app-main:Collateral.Pledge:PledgeRequest') group by 1
union all
select split_part(payload->>'pledgee', '::', 1), 'WithdrawalRequest', count(*)
from active('collateral-app-main:Collateral.Pledge:WithdrawalRequest') group by 1;
