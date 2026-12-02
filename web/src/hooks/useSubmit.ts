import { useState } from 'react'
import { useQueryClient } from '@tanstack/react-query'
import { errMsg } from '../lib/errors'

// Ejecuta una operación contra el servidor mostrando carga y el error legible.
export function useSubmit(onDone?: () => void) {
  const qc = useQueryClient()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const run = async (fn: () => Promise<unknown>) => {
    setBusy(true)
    setError(null)
    try {
      await fn()
      await qc.invalidateQueries()
      onDone?.()
    } catch (e) {
      setError(errMsg(e))
    } finally {
      setBusy(false)
    }
  }
  return { busy, error, run }
}
