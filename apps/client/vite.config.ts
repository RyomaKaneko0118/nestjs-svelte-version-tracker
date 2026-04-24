import path from 'node:path'
import { sveltekit } from '@sveltejs/kit/vite'
import autoprefixer from 'autoprefixer'
import { defineConfig, loadEnv } from 'vite'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  return {
    css: {
      preprocessorOptions: {
        scss: {
          api: 'modern-compiler',
          additionalData: `
          @use 'grabcss/scss/mediaquery' as mediaquery;
          @use '${path.resolve(__dirname, 'src/styles/overrides/variables')}' as variables;
        `
        }
      },
      postcss: {
        plugins: [autoprefixer()]
      }
    },
    plugins: [sveltekit()],
    server: {
      host: '0.0.0.0',
      port: Number(env.HTTP_SERVER_PORT)
    }
  }
})
