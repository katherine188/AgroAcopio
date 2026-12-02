import { FormEvent, useState } from 'react'
import { Link } from 'react-router-dom'
import { Button, Card, DataState, Empty, ErrorBox, Field, FormActions, Modal, PageHeader } from '../../components/ui'
import { useAll } from '../../hooks/useData'
import { useSubmit } from '../../hooks/useSubmit'
import { pb } from '../../lib/pb'
import { requerido, sinErrores, telefono } from '../../lib/validators'

function NuevoProductor({ onClose }: { onClose: () => void }) {
  const [nombre, setNombre] = useState('')
  const [tel, setTel] = useState('')
  const [errs, setErrs] = useState<Record<string, string | null>>({})
  const { busy, error, run } = useSubmit(onClose)
  const enviar = (ev: FormEvent) => {
    ev.preventDefault()
    const e = { nombre: requerido(nombre, 'El nombre'), tel: telefono(tel) }
    setErrs(e)
    if (sinErrores(e)) run(() => pb.collection('productores').create({ nombre: nombre.trim(), telefono: tel }))
  }
  return (
    <Modal title="Nuevo productor" onClose={onClose}>
      <form onSubmit={enviar} noValidate>
        {error && <ErrorBox message={error} />}
        <Field label="Nombre" error={errs.nombre}><input className="input" value={nombre} onChange={(e) => setNombre(e.target.value)} /></Field>
        <Field label="Teléfono (8 dígitos)" error={errs.tel}><input className="input" inputMode="numeric" maxLength={8} value={tel} onChange={(e) => setTel(e.target.value)} /></Field>
        <p className="text-xs text-slate-500 mb-2">El código de productor lo asigna el sistema automáticamente.</p>
        <FormActions busy={busy} onCancel={onClose} label="Crear productor" />
      </form>
    </Modal>
  )
}

export default function Productores() {
  const d = useAll()
  const [nuevo, setNuevo] = useState(false)
  const lista = [...d.productores].sort((a, b) => a.nombre.localeCompare(b.nombre))
  return (
    <>
      <PageHeader title="Productores" actions={<Button onClick={() => setNuevo(true)}>Nuevo productor</Button>} />
      <DataState isLoading={d.isLoading} error={d.error}>
        <Card>
          {lista.length === 0 ? <Empty text="Todavía no hay productores registrados." /> : (
            <table className="tbl">
              <thead><tr><th>Código</th><th>Nombre</th><th>Teléfono</th><th>Lotes</th><th></th></tr></thead>
              <tbody>
                {lista.map((p) => (
                  <tr key={p.id}>
                    <td className="font-mono">{p.codigo}</td><td>{p.nombre}</td><td>{p.telefono}</td>
                    <td>{d.lotes.filter((l) => l.productor === p.id).length}</td>
                    <td><Link className="text-emerald-700 underline" to={`/productores/${p.id}`}>Ver detalle</Link></td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </DataState>
      {nuevo && <NuevoProductor onClose={() => setNuevo(false)} />}
    </>
  )
}
