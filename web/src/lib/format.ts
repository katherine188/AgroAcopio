import type { Estado } from './types'

const nf = new Intl.NumberFormat('es', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
export const kg = (n: number) => `${nf.format(n)} kg`
export const money = (n: number) => `$ ${nf.format(n)}`
export const fecha = (s?: string) => {
  if (!s) return '—'
  const [y, m, d] = s.substring(0, 10).split('-')
  return `${d}/${m}/${y}`
}
export const fechaHora = (s: string) =>
  new Date(s.replace(' ', 'T')).toLocaleString('es', { dateStyle: 'short', timeStyle: 'short' })

export const ESTADOS: Record<Estado, string> = {
  anunciado: 'Anunciado', recibido: 'Recibido', en_control: 'En control',
  aceptado: 'Aceptado', rechazado: 'Rechazado', cancelado: 'Cancelado',
}
