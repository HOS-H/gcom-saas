import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    host: true,       // Important pour Docker
    port: 30,       // Port INTERNE du container
    strictPort: true, // Force l'utilisation de ce port
  }
})
