import { Route, Routes } from 'react-router-dom'
import Layout from './components/Layout'
import Dashboard from './features/dashboard/Dashboard'
import Productores from './features/productores/Productores'
import ProductorDetalle from './features/productores/ProductorDetalle'
import Productos from './features/productos/Productos'
import PuntosVenta from './features/puntos/PuntosVenta'
import Lotes from './features/lotes/Lotes'
import Inventario from './features/inventario/Inventario'
import Despachos from './features/despachos/Despachos'
import Cuentas from './features/cuentas/Cuentas'
import Historial from './features/historial/Historial'

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Dashboard />} />
        <Route path="productores" element={<Productores />} />
        <Route path="productores/:id" element={<ProductorDetalle />} />
        <Route path="productos" element={<Productos />} />
        <Route path="puntos-venta" element={<PuntosVenta />} />
        <Route path="lotes" element={<Lotes />} />
        <Route path="inventario" element={<Inventario />} />
        <Route path="despachos" element={<Despachos />} />
        <Route path="cuentas" element={<Cuentas />} />
        <Route path="historial" element={<Historial />} />
        <Route path="*" element={<div className="p-8 text-slate-500">Página no encontrada.</div>} />
      </Route>
    </Routes>
  )
}
