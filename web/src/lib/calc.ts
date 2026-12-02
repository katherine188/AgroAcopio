import type { Calidad, Despacho, Lote, Pago, Producto, Productor } from './types'

export const FACTOR: Record<Calidad, number> = { A: 1, B: 0.7, C: 0.4 }
export const DIAS_POR_VENCER = 3
const EPS = 0.0001

export const round2 = (n: number) => Math.round(n * 100) / 100
const p2 = (n: number) => String(n).padStart(2, '0')
export const hoy = () => {
  const d = new Date()
  return `${d.getFullYear()}-${p2(d.getMonth() + 1)}-${p2(d.getDate())}`
}
export const ymd = (s: string) => s.substring(0, 10)
export const addDays = (s: string, n: number) => {
  const d = new Date(s + 'T00:00:00Z')
  d.setUTCDate(d.getUTCDate() + n)
  return d.toISOString().substring(0, 10)
}
export const diffDays = (a: string, b: string) =>
  Math.round((Date.parse(b + 'T00:00:00Z') - Date.parse(a + 'T00:00:00Z')) / 86400000)

// Todo lo siguiente se calcula, nunca se guarda.
export const neto = (l: Lote) => round2(l.peso_bruto_kg - l.peso_recipiente_kg)
export const valor = (l: Lote) =>
  l.estado === 'aceptado' && l.calidad ? round2(neto(l) * l.precio_kg_congelado * FACTOR[l.calidad]) : 0
export const vencimiento = (l: Lote, p: Producto) => addDays(ymd(l.fecha_recepcion), p.vida_util_dias)
export const existencia = (l: Lote, despachos: Despacho[]) =>
  round2(neto(l) - despachos.filter((d) => d.lote === l.id).reduce((s, d) => s + d.cantidad_kg, 0))

export interface ItemInventario {
  lote: Lote
  producto: Producto
  existencia: number
  venc: string
  dias: number // días que faltan para vencer (negativo = vencido)
  razonNoElegible: string | null // motivo por el que no se puede despachar (FIFO / vencido)
}

// Lotes aceptados con existencias, ordenados por el que vence primero, con su elegibilidad FIFO
// (misma regla que aplica el servidor).
export function inventario(lotes: Lote[], productos: Map<string, Producto>, despachos: Despacho[]): ItemInventario[] {
  const h = hoy()
  const base = lotes
    .filter((l) => l.estado === 'aceptado' && productos.has(l.producto))
    .map((l) => {
      const producto = productos.get(l.producto)!
      const venc = vencimiento(l, producto)
      return { lote: l, producto, existencia: existencia(l, despachos), venc, dias: diffDays(h, venc), razonNoElegible: null as string | null }
    })
    .filter((i) => i.existencia > EPS)
    .sort((a, b) => a.venc.localeCompare(b.venc) || a.lote.codigo.localeCompare(b.lote.codigo))
  base.forEach((i) => {
    if (i.dias < 0) { i.razonNoElegible = 'Lote vencido'; return }
    const antes = base.find((o) => o.producto.id === i.producto.id && o.dias >= 0 && o.venc < i.venc)
    if (antes) i.razonNoElegible = `Antes debe salir ${antes.lote.codigo}`
  })
  return base
}

export interface Cuenta { productor: Productor; acreditado: number; pagado: number; saldo: number }
export function cuentas(productores: Productor[], lotes: Lote[], pagos: Pago[]): Cuenta[] {
  return productores.map((productor) => {
    const acreditado = round2(lotes.filter((l) => l.productor === productor.id).reduce((s, l) => s + valor(l), 0))
    const pagado = round2(pagos.filter((p) => p.productor === productor.id).reduce((s, p) => s + p.monto, 0))
    return { productor, acreditado, pagado, saldo: round2(acreditado - pagado) }
  })
}
