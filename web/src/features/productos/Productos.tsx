import { FormEvent, useState } from 'react'
import { Button, Card, ConfirmModal, DataState, Empty, ErrorBox, Field, FormActions, Modal, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { money } from '../../lib/format'
import { pb } from '../../lib/pb'
import type { Producto } from '../../lib/types'
import { numero, requerido, sinErrores } from '../../lib/validators'

function FormProducto({ producto, onClose }: { producto: Producto | null; onClose: () => void }) {
  const [nombre, setNombre] = useState(producto?.nombre ?? '')
  const [precio, setPrecio] = useState(producto ? String(producto.precio_vigente_kg) : '')
  const [vida, setVida] = useState(producto ? String(producto.vida_util_dias) : '')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e = {
      nombre: requerido(nombre, 'El nombre'),
      precio: numero(precio, 'El precio por kilo', { min: 0, exclusivo: true }),
      vida: numero(vida, 'La vida útil', { min: 1, entero: true }),
    }
    setErrs(e)
    if (!sinErrores(e)) return
    const data = { nombre: nombre.trim(), precio_vigente_kg: Number(precio), vida_util_dias: Number(vida) }
    run(() => (producto ? pb.collection('productos').update(producto.id, data) : pb.collection('productos').create(data)))
  }
  return (
    <Modal title={producto ? 'Editar producto' : 'Nuevo producto'} onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Nombre" error={errs.nombre}><input className="input" value={nombre} onChange={(e) => setNombre(e.target.value)} /></Field>
        <Field label="Precio vigente por kg" error={errs.precio}><input className="input" inputMode="decimal" value={precio} onChange={(e) => setPrecio(e.target.value)} /></Field>
        <Field label="Vida útil (días)" error={errs.vida}><input className="input" inputMode="numeric" value={vida} onChange={(e) => setVida(e.target.value)} /></Field>
        {producto && <p className="text-xs text-slate-500 mb-2">Cambiar el precio no afecta a los lotes ya aceptados.</p>}
        <FormActions busy={busy} onCancel={onClose} label="Guardar" />
      </form>
    </Modal>
  )
}

export default function Productos() {
  const d = useAll()
  const [editar, setEditar] = useState<Producto | 'nuevo' | null>(null)
  const [borrar, setBorrar] = useState<Producto | null>(null)
  const del = useSubmit(() => setBorrar(null))
  const lista = [...d.productos].sort((a, b) => a.nombre.localeCompare(b.nombre))
  return (
    <>
      <PageHeader title="Productos" actions={<Button onClick={() => setEditar('nuevo')}>Nuevo producto</Button>} />
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card>
          {lista.length === 0 ? <Empty text="Todavía no hay productos registrados." /> : (
            <table className="tbl">
              <thead><tr><th>Producto</th><th>Precio vigente / kg</th><th>Vida útil</th><th></th></tr></thead>
              <tbody>
                {lista.map((p) => {
                  const enUso = d.lotes.some((l) => l.producto === p.id)
                  return (
                    <tr key={p.id}>
                      <td>{p.nombre}</td><td>{money(p.precio_vigente_kg)}</td><td>{p.vida_util_dias} días</td>
                      <td className="flex gap-2">
                        <Button variant="secondary" onClick={() => setEditar(p)}>Editar</Button>
                        <Button variant="danger" disabled={enUso} title={enUso ? 'Tiene lotes asociados' : ''} onClick={() => setBorrar(p)}>Borrar</Button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
      {editar && <FormProducto producto={editar === 'nuevo' ? null : editar} onClose={() => setEditar(null)} />}
      {borrar && (
        <ConfirmModal title="Borrar producto" message={`¿Borrar el producto "${borrar.nombre}"?`} confirmLabel="Borrar"
          busy={del.busy} error={del.error} onConfirm={() => del.run(() => pb.collection('productos').delete(borrar.id))} onClose={() => setBorrar(null)} />
      )}
    </>
  )
}
