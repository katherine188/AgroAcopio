import { useEffect } from 'react'
import { useQueryClient } from '@tanstack/react-query'
import { pb } from './pb'
import { COLECCIONES } from '../hooks/useData'

// Cualquier cambio en el servidor (otro navegador, app del productor) refresca los datos sin recargar.
export function useRealtime() {
  const qc = useQueryClient()
  useEffect(() => {
    const subs = COLECCIONES.map((c) =>
      pb.collection(c).subscribe('*', () => qc.invalidateQueries({ queryKey: [c] })).catch(() => () => Promise.resolve()),
    )
    return () => { subs.forEach((s) => { s.then((unsub) => unsub()).catch(() => {}) }) }
  }, [qc])
}
