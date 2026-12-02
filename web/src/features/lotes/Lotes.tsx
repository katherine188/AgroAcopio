import { FormEvent, useState } from 'react'
import { Link } from 'react-router-dom'
import { Button, Card, ConfirmModal, DataState, Empty, ErrorBox, Field, FormActions, Modal, PageHeader } from '../../components/ui'
import { EstadoBadge } from '../../components/EstadoBadge'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { FACTOR, hoy, neto } from '../../lib/calc'
import { ESTADOS, kg, money } from '../../lib/format'
import { pb } from '../../lib/pb'
import type { Calidad, Estado, Lote } from '../../lib/types'
import { numero, requerido, sinErrores } from '../../lib/validators'

// ── Recibir: peso bruto y peso del recipiente ──
function RecibirModal({ lote, onClose }: { lote: Lote; onClose: () => void }) {
  const [bruto, setBruto] = useState('')
  const [reci, setReci] = useState('')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e: Record<string, string | null> = {
      bruto: numero(bruto, 'El peso bruto', { min: 0, exclusivo: true }),
      reci: numero(reci, 'El peso del recipiente', { min: 0 }),
    }
    if (!e.bruto && !e.reci) {
      if (Number(reci) > Number(bruto)) e.reci = 'El peso del recipiente no puede ser mayor que el peso bruto.'
      else if (Number(bruto) - Number(reci) <= 0) e.reci = 'El peso neto debe ser mayor que cero.'
    }
    setErrs(e)
    if (sinErrores(e)) run(() => pb.collection('lotes').update(lote.id, { estado: 'recibido', peso_bruto_kg: Number(bruto), peso_recipiente_kg: Number(reci) }))
  }
  const netoPrevio = Number(bruto) - Number(reci)
  return (
    <Modal title={`Recibir lote ${lote.codigo}`} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Peso bruto (kg)" error={errs.bruto}><input className="input" inputMode="decimal" value={bruto} onChange={(e) => setBruto(e.target.value)} /></Field>
        <Field label="Peso del recipiente (kg)" error={errs.reci}><input className="input" inputMode="decimal" value={reci} onChange={(e) => setReci(e.target.value)} /></Field>
        {bruto && reci && netoPrevio > 0 && <p className="text-sm text-slate-600 mb-2">Peso neto: <b>{kg(netoPrevio)}</b></p>}
        <FormActions busy={busy} onCancel={onClose} label="Registrar recepción" />
      </form>
    </Modal>
  )
}

// ── Aceptar: calidad A/B/C ──
function AceptarModal({ lote, precio, onClose }: { lote: Lote; precio: number; onClose: () => void }) {
  const [cal, setCal] = useState<Calidad | ''>('')
  const [err, setErr] = useState<string | null>(null)
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    if (!cal) { setErr('Debe elegir la calidad.'); return }
    setErr(null)
    run(() => pb.collection('lotes').update(lote.id, { estado: 'aceptado', calidad: cal }))
  }
  return (
    <Modal title={`Aceptar lote ${lote.codigo}`} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Calidad" error={err}>
          <select className="input" value={cal} onChange={(e) => setCal(e.target.value as Calidad)}>
            <option value="">Seleccione…</option>
            {(Object.keys(FACTOR) as Calidad[]).map((c) => <option key={c} value={c}>{c} — paga el {FACTOR[c] * 100}%</option>)}
          </select>
        </Field>
        {cal && <p className="text-sm text-slate-600 mb-2">Valor estimado: <b>{money(neto(lote) * precio * FACTOR[cal])}</b> (precio vigente {money(precio)}/kg, queda fijo al aceptar)</p>}
        <FormActions busy={busy} onCancel={onClose} label="Aceptar lote" />
      </form>
    </Modal>
  )
}

// ── Rechazar: motivo ──
function RechazarModal({ lote, onClose }: { lote: Lote; onClose: () => void }) {
  const [motivo, setMotivo] = useState('')
  const [err, setErr] = useState<string | null>(null)
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e = requerido(motivo, 'El motivo')
    setErr(e)
    if (!e) run(() => pb.collection('lotes').update(lote.id, { estado: 'rechazado', motivo_rechazo: motivo.trim() }))
  }
  return (
    <Modal title={`Rechazar lote ${lote.codigo}`} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Motivo del rechazo" error={err}><textarea className="input" rows={3} value={motivo} onChange={(e) => setMotivo(e.target.value)} /></Field>
        <FormActions busy={busy} onCancel={onClose} label="Rechazar lote" />
      </form>
    </Modal>
  )
}

// ── Registrar lote sin aviso: crea el lote y lo recibe (anunciado → recibido) ──
function SinAvisoModal({ onClose }: { onClose: () => void }) {
  const d = useAll()
  const [productor, setProductor] = useState('')
  const [producto, setProducto] = useState('')
  const [cant, setCant] = useState('')
  const [bruto, setBruto] = useState('')
  const [reci, setReci] = useState('')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e: Record<string, string | null> = {
      productor: requerido(productor, 'El productor'), producto: requerido(producto, 'El producto'),
      cant: numero(cant, 'La cantidad estimada', { min: 0, exclusivo: true }),
      bruto: numero(bruto, 'El peso bruto', { min: 0, exclusivo: true }),
      reci: numero(reci, 'El peso del recipiente', { min: 0 }),
    }
    if (!e.bruto && !e.reci) {
      if (Number(reci) > Number(bruto)) e.reci = 'El peso del recipiente no puede ser mayor que el peso bruto.'
      else if (Number(bruto) - Number(reci) <= 0) e.reci = 'El peso neto debe ser mayor que cero.'
    }
    setErrs(e)
    if (!sinErrores(e)) return
    run(async () => {
      const lote = await pb.collection('lotes').create({ productor, producto, cantidad_estimada_kg: Number(cant), fecha_prevista_llegada: hoy() })
      await pb.collection('lotes').update(lote.id, { estado: 'recibido', peso_bruto_kg: Number(bruto), peso_recipiente_kg: Number(reci) })
    })
  }
  return (
    <Modal title="Registrar lote sin aviso" onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Productor" error={errs.productor}>
          <select className="input" value={productor} onChange={(e) => setProductor(e.target.value)}>
            <option value="">Seleccione…</option>
            {d.productores.map((p) => <option key={p.id} value={p.id}>{p.nombre} ({p.codigo})</option>)}
          </select>
        </Field>
        <Field label="Producto" error={errs.producto}>
          <select className="input" value={producto} onChange={(e) => setProducto(e.target.value)}>
            <option value="">Seleccione…</option>
            {d.productos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
          </select>
        </Field>
        <Field label="Cantidad estimada (kg)" error={errs.cant}><input className="input" inputMode="decimal" value={cant} onChange={(e) => setCant(e.target.value)} /></Field>
        <Field label="Peso bruto (kg)" error={errs.bruto}><input className="input" inputMode="decimal" value={bruto} onChange={(e) => setBruto(e.target.value)} /></Field>
        <Field label="Peso del recipiente (kg)" error={errs.reci}><input className="input" inputMode="decimal" value={reci} onChange={(e) => setReci(e.target.value)} /></Field>
        <FormActions busy={busy} onCancel={onClose} label="Registrar y recibir" />
      </form>
    </Modal>
  )
}

type Accion = { tipo: 'recibir' | 'control' | 'aceptar' | 'rechazar'; lote: Lote }

export default function Lotes() {
  const d = useAll()
  const [estado, setEstado] = useState('')
  const [producto, setProducto] = useState('')
  const [productor, setProductor] = useState('')
  const [q, setQ] = useState('')
  const [accion, setAccion] = useState<Accion | null>(null)
  const [sinAviso, setSinAviso] = useState(false)
  const cerrar = () => setAccion(null)
  const control = useSubmit(cerrar)

  const texto = q.trim().toLowerCase()
  const lista = d.lotes
    .filter((l) => (!estado || l.estado === estado) && (!producto || l.producto === producto) && (!productor || l.productor === productor))
    .filter((l) => !texto || l.codigo.toLowerCase().includes(texto) || (d.productorMap.get(l.productor)?.nombre ?? '').toLowerCase().includes(texto))
    .sort((a, b) => b.fecha_prevista_llegada.localeCompare(a.fecha_prevista_llegada) || a.codigo.localeCompare(b.codigo))

  return (
    <>
      <PageHeader title="Lotes" actions={<Button onClick={() => setSinAviso(true)}>Registrar lote sin aviso</Button>} />
      <div className="grid grid-cols-1 md:grid-cols-4 gap-2 mb-4">
        <input className="input" placeholder="Buscar por código o productor" value={q} onChange={(e) => setQ(e.target.value)} />
        <select className="input" value={estado} onChange={(e) => setEstado(e.target.value)}>
          <option value="">Todas las etapas</option>
          {(Object.keys(ESTADOS) as Estado[]).map((e) => <option key={e} value={e}>{ESTADOS[e]}</option>)}
        </select>
        <select className="input" value={producto} onChange={(e) => setProducto(e.target.value)}>
          <option value="">Todos los productos</option>
          {d.productos.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </select>
        <select className="input" value={productor} onChange={(e) => setProductor(e.target.value)}>
          <option value="">Todos los productores</option>
          {d.productores.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
        </select>
      </div>
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card>
          {lista.length === 0 ? <Empty text="No hay lotes que coincidan con los filtros." /> : (
            <table className="tbl">
              <thead><tr><th>Código</th><th>Productor</th><th>Producto</th><th>Etapa</th><th>Cantidad</th><th>Calidad</th><th>Acciones</th></tr></thead>
              <tbody>
                {lista.map((l) => (
                  <tr key={l.id}>
                    <td className="font-mono">{l.codigo}</td>
                    <td>{d.productorMap.get(l.productor)?.nombre}</td>
                    <td>{d.productoMap.get(l.producto)?.nombre}</td>
                    <td><EstadoBadge estado={l.estado} /></td>
                    <td>{l.fecha_recepcion ? `${kg(neto(l))} netos` : `${kg(l.cantidad_estimada_kg)} est.`}</td>
                    <td>{l.calidad || '—'}</td>
                    <td className="flex gap-2 items-center">
                      {l.estado === 'anunciado' && <Button onClick={() => setAccion({ tipo: 'recibir', lote: l })}>Recibir</Button>}
                      {l.estado === 'recibido' && <Button onClick={() => setAccion({ tipo: 'control', lote: l })}>Pasar a control</Button>}
                      {l.estado === 'en_control' && (
                        <>
                          <Button onClick={() => setAccion({ tipo: 'aceptar', lote: l })}>Aceptar</Button>
                          <Button variant="danger" onClick={() => setAccion({ tipo: 'rechazar', lote: l })}>Rechazar</Button>
                        </>
                      )}
                      <Link className="text-emerald-700 underline" to={`/historial?tipo=lote&id=${l.id}`}>Ver detalle</Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
      {accion?.tipo === 'recibir' && <RecibirModal lote={accion.lote} onClose={cerrar} />}
      {accion?.tipo === 'aceptar' && <AceptarModal lote={accion.lote} precio={d.productoMap.get(accion.lote.producto)?.precio_vigente_kg ?? 0} onClose={cerrar} />}
      {accion?.tipo === 'rechazar' && <RechazarModal lote={accion.lote} onClose={cerrar} />}
      {accion?.tipo === 'control' && (
        <ConfirmModal title="Pasar a control" message={`¿Iniciar la revisión de calidad del lote ${accion.lote.codigo}?`} confirmLabel="Pasar a control"
          busy={control.busy} error={control.error} onConfirm={() => control.run(() => pb.collection('lotes').update(accion.lote.id, { estado: 'en_control' }))} onClose={cerrar} />
      )}
      {sinAviso && <SinAvisoModal onClose={() => setSinAviso(false)} />}
    </>
  )
}
