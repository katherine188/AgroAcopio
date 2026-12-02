import { NavLink, Outlet } from 'react-router-dom'
import { useRealtime } from '../lib/realtime'

const MENU = [
  ['/', 'Dashboard'], ['/productores', 'Productores'], ['/productos', 'Productos'],
  ['/puntos-venta', 'Puntos de venta'], ['/lotes', 'Lotes'], ['/inventario', 'Inventario'],
  ['/despachos', 'Despachos'], ['/cuentas', 'Cuentas'], ['/historial', 'Historial'],
] as const

export default function Layout() {
  useRealtime()
  return (
    <div className="min-h-screen flex flex-col md:flex-row bg-surface text-ink">
      <aside className="md:w-60 bg-white shadow-soft shrink-0">
        <div className="px-5 py-5 flex items-center gap-3">
          <span className="w-10 h-10 rounded-full bg-mint flex items-center justify-center text-lg">🌾</span>
          <span className="text-lg font-extrabold text-emerald-600">AgroAcopio</span>
        </div>
        <nav className="flex md:flex-col gap-1 overflow-x-auto px-3 pb-3">
          {MENU.map(([to, label]) => (
            <NavLink
              key={to} to={to} end={to === '/'}
              className={({ isActive }) => `px-4 py-2.5 rounded-full text-sm whitespace-nowrap ${isActive ? 'bg-emerald-100 text-emerald-600 font-bold' : 'text-slate-600 font-medium hover:bg-surface-low'}`}
            >
              {label}
            </NavLink>
          ))}
        </nav>
      </aside>
      <div className="flex-1 min-w-0 flex flex-col">
        <header className="bg-white shadow-soft px-6 py-4 text-sm font-semibold text-slate-600">
          Panel de administración del centro de acopio
        </header>
        <main className="p-4 md:p-6 flex-1"><Outlet /></main>
      </div>
    </div>
  )
}
