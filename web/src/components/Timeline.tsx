import type { Estado, Evento } from '../lib/types'
import { ESTADOS, fechaHora } from '../lib/format'
import { EstadoBadge } from './EstadoBadge'
import { Empty } from './ui'

export function Timeline({ eventos }: { eventos: Evento[] }) {
  if (!eventos.length) return <Empty text="Este lote todavía no tiene eventos." />
  const ordenados = [...eventos].sort((a, b) => a.fecha.localeCompare(b.fecha))
  return (
    <ol className="border-l-2 border-emerald-300 ml-3 my-2">
      {ordenados.map((e) => (
        <li key={e.id} className="ml-4 mb-4 relative">
          <span className="absolute -left-[1.4rem] top-1 w-3 h-3 rounded-full bg-emerald-500" />
          <EstadoBadge estado={e.estado_nuevo as Estado} />
          <div className="text-xs text-slate-500 mt-1">
            {e.estado_anterior ? `${ESTADOS[e.estado_anterior as Estado]} → ${ESTADOS[e.estado_nuevo as Estado]}` : 'Lote registrado'} · {fechaHora(e.fecha)}
          </div>
        </li>
      ))}
    </ol>
  )
}
