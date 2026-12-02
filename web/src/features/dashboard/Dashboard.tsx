import { Link } from 'react-router-dom'
import { Card, DataState, Empty, PageHeader } from '../../components/ui'
import { EstadoBadge } from '../../components/EstadoBadge'
import { useAll } from '../../hooks/useData'
import { cuentas, DIAS_POR_VENCER, inventario } from '../../lib/calc'
import { ESTADOS, fecha, kg, money } from '../../lib/format'
import type { Estado } from '../../lib/types'

export default function Dashboard() {
  const d = useAll()
  const inv = inventario(d.lotes, d.productoMap, d.despachos)
  const deuda = cuentas(d.productores, d.lotes, d.pagos).reduce((s, c) => s + c.saldo, 0)
  const porEtapa = (Object.keys(ESTADOS) as Estado[]).map((e) => [e, d.lotes.filter((l) => l.estado === e).length] as const)
  const porProducto = d.productos.map((p) => [p, inv.filter((i) => i.producto.id === p.id).reduce((s, i) => s + i.existencia, 0)] as const)
  const porVencer = inv.filter((i) => i.dias >= 0 && i.dias <= DIAS_POR_VENCER)

  return (
    <>
      <PageHeader title="Visión de conjunto" />
      <DataState isLoading={d.isLoading} error={d.error}>
        <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
          <div className="bg-white rounded-2xl shadow-soft p-5 col-span-2 md:col-span-4">
            <div className="text-sm text-slate-500">Deuda total con productores</div>
            <div className="text-3xl font-extrabold text-emerald-600">{money(deuda)}</div>
          </div>
        </div>
        <Card title="Lotes por etapa">
          <div className="grid grid-cols-2 md:grid-cols-6 gap-3 p-4">
            {porEtapa.map(([e, n]) => (
              <div key={e} className="text-center bg-surface-low rounded-2xl p-3">
                <EstadoBadge estado={e} />
                <div className="text-2xl font-bold mt-1">{n}</div>
              </div>
            ))}
          </div>
        </Card>
        <Card title="Kilos disponibles por producto">
          {porProducto.length === 0 ? <Empty text="No hay productos registrados." /> : (
            <table className="tbl">
              <thead><tr><th>Producto</th><th>Existencia</th></tr></thead>
              <tbody>{porProducto.map(([p, k]) => <tr key={p.id}><td>{p.nombre}</td><td>{kg(k)}</td></tr>)}</tbody>
            </table>
          )}
        </Card>
        <Card title={`Lotes por vencer (≤ ${DIAS_POR_VENCER} días)`}>
          {porVencer.length === 0 ? <Empty text="No hay lotes por vencer." /> : (
            <table className="tbl">
              <thead><tr><th>Lote</th><th>Producto</th><th>Existencia</th><th>Vence</th><th>Días</th></tr></thead>
              <tbody>
                {porVencer.map((i) => (
                  <tr key={i.lote.id} className="bg-amber-50">
                    <td><Link className="text-emerald-700 underline" to={`/historial?tipo=lote&id=${i.lote.id}`}>{i.lote.codigo}</Link></td>
                    <td>{i.producto.nombre}</td><td>{kg(i.existencia)}</td><td>{fecha(i.venc)}</td><td>{i.dias}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
    </>
  )
}
