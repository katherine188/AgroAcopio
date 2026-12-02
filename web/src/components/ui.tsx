import type { ButtonHTMLAttributes, ReactNode } from 'react'
import { errMsg } from '../lib/errors'

const VARIANTS = {
  primary: 'bg-emerald-600 text-white hover:bg-emerald-700 shadow-soft',
  secondary: 'bg-emerald-100 text-emerald-600 hover:bg-emerald-200',
  danger: 'bg-red-100 text-red-700 hover:bg-red-200',
}

export function Button({ variant = 'primary', className = '', ...p }: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: keyof typeof VARIANTS }) {
  return (
    <button
      type="button"
      {...p}
      className={`rounded-full px-4 py-2 text-sm font-semibold disabled:opacity-50 disabled:cursor-not-allowed ${VARIANTS[variant]} ${className}`}
    />
  )
}

export function Field({ label, error, children }: { label: string; error?: string | null; children: ReactNode }) {
  return (
    <label className="block mb-3">
      <span className="block text-xs font-semibold text-slate-600 mb-1">{label}</span>
      {children}
      {error && <span className="block text-xs text-red-600 mt-1">{error}</span>}
    </label>
  )
}

export function ErrorBox({ message }: { message: string }) {
  return <div className="rounded-xl bg-red-100 text-red-700 text-sm font-medium px-4 py-3 mb-3">{message}</div>
}

export function Spinner() {
  return <div className="p-8 text-center text-slate-500">Cargando…</div>
}

export function Empty({ text }: { text: string }) {
  return <div className="p-8 text-center text-slate-500">{text}</div>
}

// Estados de carga y error de una vista.
export function DataState({ isLoading, error, children }: { isLoading: boolean; error: unknown; children: ReactNode }) {
  if (isLoading) return <Spinner />
  if (error) return <ErrorBox message={errMsg(error)} />
  return <>{children}</>
}

export function PageHeader({ title, actions }: { title: string; actions?: ReactNode }) {
  return (
    <div className="flex items-center justify-between mb-4 gap-2 flex-wrap">
      <h1 className="text-2xl font-extrabold text-ink">{title}</h1>
      <div className="flex gap-2">{actions}</div>
    </div>
  )
}

export function Card({ title, children }: { title?: string; children: ReactNode }) {
  return (
    <section className="bg-white rounded-2xl shadow-soft mb-4 overflow-hidden">
      {title && <h2 className="px-5 py-3 font-bold text-ink border-b border-surface-container">{title}</h2>}
      <div className="overflow-x-auto">{children}</div>
    </section>
  )
}

export function Modal({ title, onClose, children }: { title: string; onClose: () => void; children: ReactNode }) {
  return (
    <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 p-4" onClick={onClose}>
      <div className="bg-white rounded-2xl shadow-float w-full max-w-md max-h-full overflow-auto" onClick={(e) => e.stopPropagation()}>
        <div className="flex items-center justify-between px-4 py-3 border-b border-surface-container">
          <h2 className="font-bold">{title}</h2>
          <button aria-label="Cerrar" onClick={onClose} className="text-slate-500 hover:text-slate-800">✕</button>
        </div>
        <div className="p-4">{children}</div>
      </div>
    </div>
  )
}

export function ConfirmModal({ title, message, confirmLabel, busy, error, onConfirm, onClose }: {
  title: string; message: string; confirmLabel: string; busy: boolean; error: string | null
  onConfirm: () => void; onClose: () => void
}) {
  return (
    <Modal title={title} onClose={onClose}>
      {error && <ErrorBox message={error} />}
      <p className="text-sm text-slate-700 mb-4">{message}</p>
      <div className="flex justify-end gap-2">
        <Button variant="secondary" onClick={onClose}>Cancelar</Button>
        <Button onClick={onConfirm} disabled={busy}>{busy ? 'Procesando…' : confirmLabel}</Button>
      </div>
    </Modal>
  )
}

// Pie estándar de los formularios en modal.
export function FormActions({ busy, onCancel, label }: { busy: boolean; onCancel: () => void; label: string }) {
  return (
    <div className="flex justify-end gap-2 mt-2">
      <Button variant="secondary" onClick={onCancel}>Cancelar</Button>
      <button type="submit" disabled={busy} className="rounded-full px-4 py-2 text-sm font-semibold bg-emerald-600 text-white hover:bg-emerald-700 shadow-soft disabled:opacity-50">
        {busy ? 'Guardando…' : label}
      </button>
    </div>
  )
}
