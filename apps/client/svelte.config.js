import path from 'node:path'
import { fileURLToPath } from 'node:url'

import adapter from '@sveltejs/adapter-node'
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const grabcssScssPath = path.dirname(
  fileURLToPath(import.meta.resolve('grabcss/scss/mediaquery'))
)

/** @type {import('@sveltejs/kit').Config} */
const config = {
  // NOTE: Svelte Language Server（VSCode拡張）用設定
  preprocess: vitePreprocess({
    style: {
      css: {
        preprocessorOptions: {
          scss: {
            api: 'modern-compiler',
            additionalData: `
              @use '${path.join(grabcssScssPath, 'mediaquery')}' as mediaquery;
              @use '${path.resolve(__dirname, 'src/styles/overrides/variables')}' as variables;
            `
          }
        }
      }
    }
  }),
  kit: {
    adapter: adapter(),
    alias: {
      '$styles/*': './src/styles/*'
    }
  }
}

export default config
