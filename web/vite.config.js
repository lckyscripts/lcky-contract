import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';

// FiveM NUI notes:
// - base must stay relative, otherwise the built assets are not resolved inside the resource.
// - es2019 keeps the bundle compatible with the Chromium build shipped with the game client.
export default defineConfig({
    base: './',
    plugins: [vue()],
    build: {
        outDir: 'dist',
        emptyOutDir: true,
        target: 'es2019',
        chunkSizeWarningLimit: 800,
    },
});
