import { useMemo } from 'react'
import { useQuery } from '@tanstack/react-query'
import { pb } from '../lib/pb'
import type { Despacho, Evento, Lote, Pago, Producto, Productor, PuntoVenta } from '../lib/types'

export const COLECCIONES = ['productos', 'productores', 'puntos_venta', 'lotes', 'despachos', 'pagos', 'eventos'] as const

function useList<T>(name: (typeof COLECCIONES)[number]) {
  return useQuery({ queryKey: [name], queryFn: () => pb.collection(name).getFullList<T>({ batch: 500 }) })
}

const porId = <T extends { id: string }>(xs: T[]) => new Map(xs.map((x) => [x.id, x]))

// Todos los datos del centro (volumen pequeño). Se mantienen al día con realtime.
export function useAll() {
  const qs = {
    productos: useList<Producto>('productos'),
    productores: useList<Productor>('productores'),
    puntos: useList<PuntoVenta>('puntos_venta'),
    lotes: useList<Lote>('lotes'),
    despachos: useList<Despacho>('despachos'),
    pagos: useList<Pago>('pagos'),
    eventos: useList<Evento>('eventos'),
  }
  const productos = qs.productos.data ?? []
  const productores = qs.productores.data ?? []
  const puntos = qs.puntos.data ?? []
  const lotes = qs.lotes.data ?? []
  const despachos = qs.despachos.data ?? []
  const pagos = qs.pagos.data ?? []
  const eventos = qs.eventos.data ?? []
  const productoMap = useMemo(() => porId(productos), [productos])
  const productorMap = useMemo(() => porId(productores), [productores])
  const puntoMap = useMemo(() => porId(puntos), [puntos])
  const loteMap = useMemo(() => porId(lotes), [lotes])
  const all = Object.values(qs)
  return {
    productos, productores, puntos, lotes, despachos, pagos, eventos,
    productoMap, productorMap, puntoMap, loteMap,
    isLoading: all.some((q) => q.isLoading),
    error: all.map((q) => q.error).find(Boolean) ?? null,
  }
}
