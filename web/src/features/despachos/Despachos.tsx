import { FormEvent, useState } from 'react'
import { Card, DataState, Empty, ErrorBox, Field, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { inventario } from '../../lib/calc'
import { fecha, fechaHora, kg } from '../../lib/format'
import { pb } from '../../lib/pb'
import { numero, requerido, sinErrores } from '../../lib/validators'

export default function Despachos() {
  const d = useAll()
  const [lote, setLote] = useState('')
  const [punto, setPunto] = useState('')
  const [cant, setCant] = useState('')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(() => { setLote(''); setCant(''); setErrs({}) })

  const inv = inventario(d.lotes, d.productoMap, d.despachos)
  const sel = inv.find((i) => i.lote.id === lote)
  const recientes = [...d.despachos].sort((a, b) => b.fecha.localeCompare(a.fecha)).slice(0, 15)

  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e: Record<string, string | null> = {
      lote: requerido(lote, 'El lote'), punto: requerido(punto, 'El punto de venta'),
      cant: numero(cant, 'La cantidad', { min: 0, exclusivo: true, max: sel?.existencia }),
    }
    if (sel?.razonNoElegible) e.lote = `Este lote no se puede despachar: ${sel.razonNoElegible.toLowerCase()}.`
    setErrs(e)
    if (sinErrores(e)) run(() => pb.collection('despachos').create({ lote, punto_venta: punto, cantidad_kg: Number(cant) }))
  }

  return (
    <>
      <PageHeader title="Despachos" />
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card title="Nuevo despacho">
          <form onSubmit={enviar} noValidate className="p-4 max-w-xl">
            {error && <ErrorBox message={error} />}
            <Field label="Lote (primero vence, primero sale)" error={errs.lote}>
              <select className="input" value={lote} onChange={(e) => setLote(e.target.value)}>
                <option value="">Seleccione…</option>
                {inv.map((i) => (
                  <option key={i.lote.id} value={i.lote.id} disabled={!!i.razonNoElegible}>
                    {i.lote.codigo} · {i.producto.nombre} · {kg(i.existencia)} · vence {fecha(i.venc)} — {i.razonNoElegible ? `NO elegible (${i.razonNoElegible})` : 'elegible'}
                  </option>
                ))}
              </select>
            </Field>
            {sel && <p className="text-sm text-slate-600 mb-3">Existencia disponible: <b>{kg(sel.existencia)}</b></p>}
            <Field label="Punto de venta" error={errs.punto}>
              <select className="input" value={punto} onChange={(e) => setPunto(e.target.value)}>
                <option value="">Seleccione…</option>
                {d.puntos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
              </select>
            </Field>
            <Field label="Cantidad a despachar (kg)" error={errs.cant}><input className="input" inputMode="decimal" value={cant} onChange={(e) => setCant(e.target.value)} /></Field>
            <button type="submit" disabled={busy} className="rounded px-3 py-1.5 text-sm font-medium bg-emerald-600 text-white hover:bg-emerald-700 disabled:opacity-50">
              {busy ? 'Despachando…' : 'Registrar despacho'}
            </button>
          </form>
        </Card>
        <Card title="Últimos despachos">
          {recientes.length === 0 ? <Empty text="Todavía no hay despachos." /> : (
            <table className="tbl">
              <thead><tr><th>Fecha</th><th>Lote</th><th>Punto de venta</th><th>Cantidad</th></tr></thead>
              <tbody>
                {recientes.map((x) => (
                  <tr key={x.id}><td>{fechaHora(x.fecha)}</td><td className="font-mono">{d.loteMap.get(x.lote)?.codigo}</td><td>{d.puntoMap.get(x.punto_venta)?.nombre}</td><td>{kg(x.cantidad_kg)}</td></tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
    </>
  )
}
