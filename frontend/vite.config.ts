import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const allowedHosts: string[] = ['localhost', '127.0.0.1']
  if (env.TUNNEL_HOST) {
    allowedHosts.push(env.TUNNEL_HOST)
  }
  return {
    plugins: [react()],
    server: {
      host: '0.0.0.0',
      proxy: { '/api': 'http://backend:8000' },
      hmr: false,
      allowedHosts
    }
  }
})
