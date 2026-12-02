import { FormEvent, useState } from 'react'
import { Button, Card, DataState, Empty, ErrorBox, Field, FormActions, Modal, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { Cuenta, cuentas } from '../../lib/calc'
import { money } from '../../lib/format'
import { pb } from '../../lib/pb'
import { numero } from '../../lib/validators'

function PagoModal({ cuenta, onClose }: { cuenta: Cuenta; onClose: () => void }) {
  const [monto, setMonto] = useState('')
  const [nota, setNota] = useState('')
  const [err, setErr] = useState<string | null>(null)
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e = numero(monto, 'El monto', { min: 0, exclusivo: true, max: cuenta.saldo })
    setErr(e)
    if (!e) run(() => pb.collection('pagos').create({ productor: cuenta.productor.id, monto: Number(monto), nota: nota.trim() }))
  }
  return (
    <Modal title={`Registrar pago — ${cuenta.productor.nombre}`} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <p className="text-sm text-slate-600 mb-3">Saldo pendiente: <b>{money(cuenta.saldo)}</b></p>
        <Field label="Monto" error={err}><input className="input" inputMode="decimal" value={monto} onChange={(e) => setMonto(e.target.value)} /></Field>
        <Field label="Nota (opcional)"><input className="input" value={nota} onChange={(e) => setNota(e.target.value)} /></Field>
        <FormActions busy={busy} onCancel={onClose} label="Registrar pago" />
      </form>
    </Modal>
  )
}

export default function Cuentas() {
  const d = useAll()
  const [pagar, setPagar] = useState<Cuenta | null>(null)
  const lista = cuentas(d.productores, d.lotes, d.pagos).sort((a, b) => a.productor.nombre.localeCompare(b.productor.nombre))
  return (
    <>
      <PageHeader title="Cuentas de productores" />
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card>
          {lista.length === 0 ? <Empty text="Todavía no hay productores registrados." /> : (
            <table className="tbl">
              <thead><tr><th>Productor</th><th>Acreditado</th><th>Pagado</th><th>Saldo</th><th></th></tr></thead>
              <tbody>
                {lista.map((c) => (
                  <tr key={c.productor.id}>
                    <td>{c.productor.nombre}</td><td>{money(c.acreditado)}</td><td>{money(c.pagado)}</td>
                    <td className={c.saldo > 0 ? 'font-semibold text-red-700' : ''}>{money(c.saldo)}</td>
                    <td><Button disabled={c.saldo <= 0} title={c.saldo <= 0 ? 'No tiene saldo pendiente' : ''} onClick={() => setPagar(c)}>Registrar pago</Button></td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
      {pagar && <PagoModal cuenta={pagar} onClose={() => setPagar(null)} />}
    </>
  )
}
