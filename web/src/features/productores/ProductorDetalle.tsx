import { Link, useParams } from 'react-router-dom'
import { Card, DataState, Empty, PageHeader } from '../../components/ui'
import { EstadoBadge } from '../../components/EstadoBadge'
import { useAll } from '../../hooks/useData'
import { neto, valor } from '../../lib/calc'
import { fechaHora, kg, money } from '../../lib/format'

export default function ProductorDetalle() {
  const { id } = useParams()
  const d = useAll()
  const p = id ? d.productorMap.get(id) : undefined
  const lotes = d.lotes.filter((l) => l.productor === id)
  const pagos = d.pagos.filter((x) => x.productor === id).sort((a, b) => b.fecha.localeCompare(a.fecha))
  return (
    <>
      <PageHeader title={p ? `Productor: ${p.nombre}` : 'Productor'} actions={<Link className="text-emerald-700 underline text-sm" to="/productores">← Volver</Link>} />
      <DataState isLoading={d.isLoading} error={d.error}>
        {!p ? <Empty text="El productor no existe." /> : (
          <>
            <Card>
              <div className="p-4 text-sm grid grid-cols-2 gap-2">
                <div><span className="text-slate-500">Código: </span><span className="font-mono">{p.codigo}</span></div>
                <div><span className="text-slate-500">Teléfono: </span>{p.telefono}</div>
              </div>
            </Card>
            <Card title="Lotes">
              {lotes.length === 0 ? <Empty text="Este productor todavía no tiene lotes." /> : (
                <table className="tbl">
                  <thead><tr><th>Código</th><th>Producto</th><th>Etapa</th><th>Peso neto</th><th>Calidad</th><th>Valor</th><th></th></tr></thead>
                  <tbody>
                    {lotes.map((l) => (
                      <tr key={l.id}>
                        <td className="font-mono">{l.codigo}</td><td>{d.productoMap.get(l.producto)?.nombre}</td>
                        <td><EstadoBadge estado={l.estado} /></td>
                        <td>{l.fecha_recepcion ? kg(neto(l)) : '—'}</td><td>{l.calidad || '—'}</td>
                        <td>{l.estado === 'aceptado' ? money(valor(l)) : '—'}</td>
                        <td><Link className="text-emerald-700 underline" to={`/historial?tipo=lote&id=${l.id}`}>Historial</Link></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )}
            </Card>
            <Card title="Pagos">
              {pagos.length === 0 ? <Empty text="Este productor todavía no tiene pagos." /> : (
                <table className="tbl">
                  <thead><tr><th>Fecha</th><th>Monto</th><th>Nota</th></tr></thead>
                  <tbody>{pagos.map((x) => <tr key={x.id}><td>{fechaHora(x.fecha)}</td><td>{money(x.monto)}</td><td>{x.nota || '—'}</td></tr>)}</tbody>
                </table>
              )}
            </Card>
          </>
        )}
      </DataState>
    </>
  )
}
