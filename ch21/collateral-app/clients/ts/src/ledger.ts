// JSON Ledger API v2 を fetch で呼ぶ部分。生成された型（@daml.js）で、送る値と受け取る値を型付きにする
import pkg from '@daml.js/collateral-app-main-0.0.1';
const { Collateral } = pkg;
export type Asset = ReturnType<typeof Collateral.Asset.Asset.decoder.runWithException>;

const LEDGER = process.env.LEDGER_URL ?? 'http://localhost:5013'; // participant1 の JSON Ledger API

async function post(path: string, body: unknown) {
  const r = await fetch(LEDGER + path, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
  if (!r.ok) throw new Error(`${path} ${r.status} ${await r.text()}`);
  return r.json();
}

// party に見える Asset を、生成されたデコーダで型付きの値に戻して返す
export async function listAssets(party: string): Promise<{ contractId: string; asset: Asset }[]> {
  const { offset } = await (await fetch(LEDGER + '/v2/state/ledger-end')).json();
  const acs = await post('/v2/state/active-contracts', {
    activeAtOffset: offset,
    eventFormat: {
      filtersByParty: { [party]: { cumulative: [{ identifierFilter: { TemplateFilter: { value: {
        templateId: Collateral.Asset.Asset.templateId, includeCreatedEventBlob: false } } } }] } },
      verbose: true,
    },
  });
  return acs.map((e: any) => {
    const ev = e.contractEntry.JsActiveContract.createdEvent;
    return { contractId: ev.contractId, asset: Collateral.Asset.Asset.decoder.runWithException(ev.createArgument) };
  });
}

export const templateId = Collateral.Asset.Asset.templateId;
