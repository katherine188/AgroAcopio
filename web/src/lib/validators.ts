// Validaciones de cliente: devuelven un mensaje en español o null si es válido.
export const requerido = (v: string, campo: string) => (v.trim() ? null : `${campo} es obligatorio.`)
export const telefono = (v: string) => (/^[0-9]{8}$/.test(v) ? null : 'El teléfono debe tener exactamente 8 dígitos.')
export function numero(v: string, campo: string, opts: { min?: number; max?: number; entero?: boolean; exclusivo?: boolean } = {}) {
  if (!v.trim()) return `${campo} es obligatorio.`
  const n = Number(v)
  if (Number.isNaN(n)) return `${campo} debe ser un número.`
  if (opts.entero && !Number.isInteger(n)) return `${campo} debe ser un número entero.`
  if (opts.min !== undefined && (opts.exclusivo ? n <= opts.min : n < opts.min))
    return opts.exclusivo ? `${campo} debe ser mayor que ${opts.min}.` : `${campo} no puede ser menor que ${opts.min}.`
  if (opts.max !== undefined && n > opts.max) return `${campo} no puede ser mayor que ${opts.max}.`
  return null
}
export const sinErrores = (e: Record<string, string | null>) => Object.values(e).every((v) => !v)
