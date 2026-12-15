import './styles/app.css'

import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import { LiquidGlassBridge } from './LiquidGlassBridge'

declare global {
  interface Window {
    __IOS_NATIVE_SHELL__?: boolean
  }
}

function mountLiquidGlass() {
  // When running inside the iOS native SwiftUI Liquid Glass shell, skip the WebGL2 overlay
  // so Apple's native iOS 26 Liquid Glass chrome floats over crisp, lightweight HTML content.
  if (window.__IOS_NATIVE_SHELL__) return
  const el = document.getElementById('liquidGlassRoot')
  if (!el) return
  const root = createRoot(el)
  root.render(
    <StrictMode>
      <LiquidGlassBridge />
    </StrictMode>,
  )
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', mountLiquidGlass, { once: true })
} else {
  mountLiquidGlass()
}
