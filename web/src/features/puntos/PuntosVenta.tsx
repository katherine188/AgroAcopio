import { FormEvent, useState } from 'react'
import { Button, Card, ConfirmModal, DataState, Empty, ErrorBox, Field, FormActions, Modal, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { pb } from '../../lib/pb'
import type { PuntoVenta } from '../../lib/types'
import { requerido, sinErrores } from '../../lib/validators'

function FormPunto({ punto, onClose }: { punto: PuntoVenta | null; onClose: () => void }) {
  const [nombre, setNombre] = useState(punto?.nombre ?? '')
  const [desc, setDesc] = useState(punto?.descripcion ?? '')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e = { nombre: requerido(nombre, 'El nombre') }
    setErrs(e)
    if (!sinErrores(e)) return
    const data = { nombre: nombre.trim(), descripcion: desc.trim() }
    run(() => (punto ? pb.collection('puntos_venta').update(punto.id, data) : pb.collection('puntos_venta').create(data)))
  }
  return (
    <Modal title={punto ? 'Editar punto de venta' : 'Nuevo punto de venta'} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Nombre" error={errs.nombre}><input className="input" value={nombre} onChange={(e) => setNombre(e.target.value)} /></Field>
        <Field label="Dirección / descripción"><input className="input" value={desc} onChange={(e) => setDesc(e.target.value)} /></Field>
        <FormActions busy={busy} onCancel={onClose} label="Guardar" />
      </form>
    </Modal>
  )
}

export default function PuntosVenta() {
  const d = useAll()
  const [editar, setEditar] = useState<PuntoVenta | 'nuevo' | null>(null)
  const [borrar, setBorrar] = useState<PuntoVenta | null>(null)
  const del = useSubmit(() => setBorrar(null))
  const lista = [...d.puntos].sort((a, b) => a.nombre.localeCompare(b.nombre))
  return (
    <>
      <PageHeader title="Puntos de venta" actions={<Button onClick={() => setEditar('nuevo')}>Nuevo punto de venta</Button>} />
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card>
          {lista.length === 0 ? <Empty text="Todavía no hay puntos de venta registrados." /> : (
            <table className="tbl">
              <thead><tr><th>Nombre</th><th>Dirección / descripción</th><th></th></tr></thead>
              <tbody>
                {lista.map((p) => {
                  const enUso = d.despachos.some((x) => x.punto_venta === p.id)
                  return (
                    <tr key={p.id}>
                      <td>{p.nombre}</td><td>{p.descripcion || '—'}</td>
                      <td className="flex gap-2">
                        <Button variant="secondary" onClick={() => setEditar(p)}>Editar</Button>
                        <Button variant="danger" disabled={enUso} title={enUso ? 'Tiene despachos asociados' : ''} onClick={() => setBorrar(p)}>Borrar</Button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
      {editar && <FormPunto punto={editar === 'nuevo' ? null : editar} onClose={() => setEditar(null)} />}
      {borrar && (
        <ConfirmModal title="Borrar punto de venta" message={`¿Borrar "${borrar.nombre}"?`} confirmLabel="Borrar"
          busy={del.busy} error={del.error} onConfirm={() => del.run(() => pb.collection('puntos_venta').delete(borrar.id))} onClose={() => setBorrar(null)} />
      )}
    </>
  )
}
