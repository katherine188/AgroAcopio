export type Estado = 'anunciado' | 'recibido' | 'en_control' | 'aceptado' | 'rechazado' | 'cancelado'
export type Calidad = 'A' | 'B' | 'C'

export interface Producto { id: string; nombre: string; precio_vigente_kg: number; vida_util_dias: number }
export interface Productor { id: string; nombre: string; telefono: string; codigo: string }
export interface PuntoVenta { id: string; nombre: string; descripcion: string }
export interface Lote {
  id: string; producto: string; productor: string; codigo: string; estado: Estado
  cantidad_estimada_kg: number; fecha_prevista_llegada: string; fecha_recepcion: string
  peso_bruto_kg: number; peso_recipiente_kg: number; calidad: Calidad | ''
  precio_kg_congelado: number; motivo_rechazo: string
}
export interface Despacho { id: string; lote: string; punto_venta: string; cantidad_kg: number; fecha: string }
export interface Pago { id: string; productor: string; monto: number; fecha: string; nota: string }
export interface Evento { id: string; lote: string; estado_anterior: string; estado_nuevo: string; fecha: string }
