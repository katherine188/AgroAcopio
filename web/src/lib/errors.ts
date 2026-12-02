import { ClientResponseError } from 'pocketbase'

// Convierte cualquier error del servidor en un mensaje legible en español.
export function errMsg(e: unknown): string {
  if (e instanceof ClientResponseError) {
    if (e.status === 0) return 'No se pudo conectar con el servidor.'
    const data = e.response?.data as Record<string, { message?: string }> | undefined
    const detalle = data ? Object.values(data).map((v) => v?.message).filter(Boolean) : []
    if (detalle.length) return detalle.join(' ')
    if (e.response?.message) return e.response.message
  }
  return e instanceof Error ? e.message : 'Ocurrió un error inesperado.'
}
