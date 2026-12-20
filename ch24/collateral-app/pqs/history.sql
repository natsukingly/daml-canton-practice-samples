-- 4. Asset の作成（activations）と消滅（deactivations）の履歴。列名は 3.x のもの
select activated_at_offset, activated_at_ix, activation_type, payload->>'instrumentId' as instrument,
       payload->>'amount' as amount, left(contract_id, 12) as cid
from activations('collateral-app-main:Collateral.Asset:Asset') order by activated_at_offset;
select deactivated_at_offset, deactivation_type, left(contract_id, 12) as cid
from deactivations('collateral-app-main:Collateral.Asset:Asset') order by deactivated_at_offset;

-- 5. choice の行使の履歴（TransactionTreeStream で取り込んだときだけ入る）
select exercised_at_offset, choice, consuming, left(contract_id, 12) as cid, argument, result
from exercises('collateral-app-main:Collateral.Asset:Asset:Pledge') order by exercised_at_offset;

-- 6. テンプレートごとの件数
select * from summary_active();
