/** @type {import('tailwindcss').Config} */
// Paleta y tipografía del sistema de diseño "Field & Harvest" (docs/DESIGN.md).
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      fontFamily: { sans: ['"Plus Jakarta Sans"', 'ui-sans-serif', 'system-ui', 'sans-serif'] },
      colors: {
        emerald: {
          50: '#F0F9F4', 100: '#E6F4EA', 200: '#BFE6D0', 300: '#68DBA9', 400: '#2FB784',
          500: '#00855D', 600: '#006948', 700: '#005137', 800: '#00402C', 900: '#002114',
        },
        surface: { DEFAULT: '#F9F9FF', low: '#F0F3FF', container: '#E7EEFF', high: '#DEE8FF' },
        ink: '#111C2D',
        mint: '#6CF8BB',
      },
      boxShadow: {
        soft: '0 4px 16px -2px rgba(30,41,59,.05), 0 2px 4px -1px rgba(30,41,59,.03)',
        float: '0 12px 32px -4px rgba(5,150,105,.12), 0 4px 8px -2px rgba(30,41,59,.04)',
      },
    },
  },
  plugins: [],
}
