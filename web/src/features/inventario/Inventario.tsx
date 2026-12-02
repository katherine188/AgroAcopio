import { Card, DataState, Empty, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { DIAS_POR_VENCER, inventario } from '../../lib/calc'
import { fecha, kg } from '../../lib/format'

export default function Inventario() {
  const d = useAll()
  const inv = inventario(d.lotes, d.productoMap, d.despachos)
  const productos = d.productos.filter((p) => inv.some((i) => i.producto.id === p.id)).sort((a, b) => a.nombre.localeCompare(b.nombre))
  return (
    <>
      <PageHeader title="Inventario" />
      <DataState isLoading={d.isLoading} error={d.error}>
        <p className="text-sm text-slate-600 mb-3">
          Lotes aceptados con existencias, ordenados por el que vence primero.{' '}
          <span className="bg-amber-100 px-1 rounded">Amarillo: vence en ≤ {DIAS_POR_VENCER} días</span>{' '}
          <span className="bg-red-100 px-1 rounded">Rojo: vencido</span>
        </p>
        {productos.length === 0 ? <Empty text="No hay existencias en el almacén." /> : productos.map((p) => {
          const items = inv.filter((i) => i.producto.id === p.id)
          return (
            <Card key={p.id} title={`${p.nombre} — total ${kg(items.reduce((s, i) => s + i.existencia, 0))}`}>
              <table className="tbl">
                <thead><tr><th>Lote</th><th>Existencia</th><th>Recibido</th><th>Vence</th><th>Estado</th></tr></thead>
                <tbody>
                  {items.map((i) => (
                    <tr key={i.lote.id} className={i.dias < 0 ? 'bg-red-100' : i.dias <= DIAS_POR_VENCER ? 'bg-amber-100' : ''}>
                      <td className="font-mono">{i.lote.codigo}</td><td>{kg(i.existencia)}</td>
                      <td>{fecha(i.lote.fecha_recepcion)}</td><td>{fecha(i.venc)}</td>
                      <td>{i.dias < 0 ? 'Vencido' : i.dias === 0 ? 'Vence hoy' : `Vence en ${i.dias} día${i.dias === 1 ? '' : 's'}`}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>
          )
        })}
      </DataState>
    </>
  )
}
