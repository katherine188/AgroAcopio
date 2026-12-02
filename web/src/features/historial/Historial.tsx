import { useSearchParams } from 'react-router-dom'
import { Card, DataState, Empty, PageHeader } from '../../components/ui'
import { EstadoBadge } from '../../components/EstadoBadge'
import { Timeline } from '../../components/Timeline'
import { useAll } from '../../hooks/useData'
import { neto, valor } from '../../lib/calc'
import { fecha, fechaHora, kg, money } from '../../lib/format'

const TIPOS = [['lote', 'Lote'], ['productor', 'Productor'], ['punto', 'Punto de venta']] as const
type Tipo = (typeof TIPOS)[number][0]

export default function Historial() {
  const d = useAll()
  const [params, setParams] = useSearchParams()
  const tipo = (params.get('tipo') as Tipo) || 'lote'
  const id = params.get('id') || ''
  const elegir = (t: Tipo, i: string) => setParams(i ? { tipo: t, id: i } : { tipo: t })

  const opciones: [string, string][] =
    tipo === 'lote' ? d.lotes.map((l) => [l.id, `${l.codigo} · ${d.productoMap.get(l.producto)?.nombre}`])
    : tipo === 'productor' ? d.productores.map((p) => [p.id, `${p.nombre} (${p.codigo})`])
    : d.puntos.map((p) => [p.id, p.nombre])

  const lote = d.loteMap.get(id)
  const productor = d.productorMap.get(id)
  const punto = d.puntoMap.get(id)

  return (
    <>
      <PageHeader title="Historial" />
      <div className="grid grid-cols-1 md:grid-cols-2 gap-2 mb-4 max-w-2xl">
        <select className="input" value={tipo} onChange={(e) => elegir(e.target.value as Tipo, '')}>
          {TIPOS.map(([v, l]) => <option key={v} value={v}>{l}</option>)}
        </select>
        <select className="input" value={id} onChange={(e) => elegir(tipo, e.target.value)}>
          <option value="">Seleccione…</option>
          {opciones.map(([v, l]) => <option key={v} value={v}>{l}</option>)}
        </select>
      </div>
      <DataState isLoading={d.isLoading} error={d.error}>
        {!id && <Empty text="Elija un elemento para ver su historial." />}

        {id && tipo === 'lote' && (lote ? (
          <>
            <Card>
              <div className="p-4 text-sm grid grid-cols-2 md:grid-cols-4 gap-2">
                <div><span className="text-slate-500">Código: </span><b className="font-mono">{lote.codigo}</b></div>
                <div><span className="text-slate-500">Productor: </span>{d.productorMap.get(lote.productor)?.nombre}</div>
                <div><span className="text-slate-500">Producto: </span>{d.productoMap.get(lote.producto)?.nombre}</div>
                <div><EstadoBadge estado={lote.estado} /></div>
                {lote.fecha_recepcion && <div><span className="text-slate-500">Peso neto: </span>{kg(neto(lote))}</div>}
                {lote.calidad && <div><span className="text-slate-500">Calidad: </span>{lote.calidad}</div>}
                {lote.estado === 'aceptado' && <div><span className="text-slate-500">Valor: </span>{money(valor(lote))}</div>}
                {lote.motivo_rechazo && <div className="col-span-2"><span className="text-slate-500">Motivo: </span>{lote.motivo_rechazo}</div>}
              </div>
            </Card>
            <Card title="Línea de tiempo"><div className="p-4"><Timeline eventos={d.eventos.filter((e) => e.lote === lote.id)} /></div></Card>
          </>
        ) : <Empty text="El lote no existe." />)}

        {id && tipo === 'productor' && (productor ? (
          <>
            <Card title={`Lotes de ${productor.nombre}`}>
              {d.lotes.filter((l) => l.productor === id).length === 0 ? <Empty text="Sin lotes." /> : (
                <table className="tbl">
                  <thead><tr><th>Código</th><th>Producto</th><th>Etapa</th><th>Prevista</th><th>Valor</th></tr></thead>
                  <tbody>
                    {d.lotes.filter((l) => l.productor === id).map((l) => (
                      <tr key={l.id}><td className="font-mono">{l.codigo}</td><td>{d.productoMap.get(l.producto)?.nombre}</td><td><EstadoBadge estado={l.estado} /></td><td>{fecha(l.fecha_prevista_llegada)}</td><td>{l.estado === 'aceptado' ? money(valor(l)) : '—'}</td></tr>
                    ))}
                  </tbody>
                </table>
              )}
            </Card>
            <Card title="Pagos">
              {d.pagos.filter((p) => p.productor === id).length === 0 ? <Empty text="Sin pagos." /> : (
                <table className="tbl">
                  <thead><tr><th>Fecha</th><th>Monto</th><th>Nota</th></tr></thead>
                  <tbody>{d.pagos.filter((p) => p.productor === id).sort((a, b) => b.fecha.localeCompare(a.fecha)).map((p) => <tr key={p.id}><td>{fechaHora(p.fecha)}</td><td>{money(p.monto)}</td><td>{p.nota || '—'}</td></tr>)}</tbody>
                </table>
              )}
            </Card>
          </>
        ) : <Empty text="El productor no existe." />)}

        {id && tipo === 'punto' && (punto ? (
          <Card title={`Despachos a ${punto.nombre}`}>
            {d.despachos.filter((x) => x.punto_venta === id).length === 0 ? <Empty text="Sin despachos." /> : (
              <table className="tbl">
                <thead><tr><th>Fecha</th><th>Lote</th><th>Producto</th><th>Cantidad</th></tr></thead>
                <tbody>
                  {d.despachos.filter((x) => x.punto_venta === id).sort((a, b) => b.fecha.localeCompare(a.fecha)).map((x) => {
                    const l = d.loteMap.get(x.lote)
                    return <tr key={x.id}><td>{fechaHora(x.fecha)}</td><td className="font-mono">{l?.codigo}</td><td>{l && d.productoMap.get(l.producto)?.nombre}</td><td>{kg(x.cantidad_kg)}</td></tr>
                  })}
                </tbody>
              </table>
            )}
          </Card>
        ) : <Empty text="El punto de venta no existe." />)}
      </DataState>
    </>
  )
}
