import type { Estado } from '../lib/types'
import { ESTADOS } from '../lib/format'

const COLORES: Record<Estado, string> = {
  anunciado: 'bg-mint text-emerald-700',
  recibido: 'bg-surface-high text-slate-800',
  en_control: 'bg-amber-100 text-amber-700',
  aceptado: 'bg-emerald-600 text-white',
  rechazado: 'bg-red-100 text-red-600',
  cancelado: 'bg-slate-200 text-slate-700',
}

export function EstadoBadge({ estado }: { estado: Estado }) {
  return <span className={`px-2.5 py-1 rounded-full text-xs font-bold ${COLORES[estado]}`}>{ESTADOS[estado]}</span>
}
