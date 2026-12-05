import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import path from 'path';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/re/api': 'http://localhost:8082',
      '/login.do': 'http://localhost:8082',
      '/logout.do': 'http://localhost:8082',
      '/system': 'http://localhost:8082',
      '/ready': 'http://localhost:8082',
      '/report': 'http://localhost:8082',
    }
  },
  build: {
    outDir: path.resolve(__dirname, '../src/main/webapp/re_assets'),
    emptyOutDir: true,
    rollupOptions: {
      output: {
        entryFileNames: 'index.js',
        assetFileNames: (assetInfo) => {
          if (assetInfo.name && assetInfo.name.endsWith('.css')) {
            return 'index.css';
          }
          return 'assets/[name]-[hash][extname]';
        }
      }
    }
  }
});
