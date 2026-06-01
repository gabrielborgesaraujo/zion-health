import { Injectable, PLATFORM_ID, effect, inject, signal } from '@angular/core';
import { isPlatformBrowser } from '@angular/common';

const STORAGE_KEY = 'zion-theme';

/**
 * Tema claro/escuro via Signal. Dark mode é obrigatório no design system.
 *
 * SSR-safe: `localStorage`/`document` só são tocados no browser. No servidor o
 * tema inicia em "light" (padrão) e a preferência real é reaplicada na hidratação.
 */
@Injectable({ providedIn: 'root' })
export class ThemeService {
  private readonly platformId = inject(PLATFORM_ID);
  private readonly browser = isPlatformBrowser(this.platformId);

  readonly isDark = signal<boolean>(this.readInitialPreference());

  constructor() {
    effect(() => {
      const dark = this.isDark();
      if (!this.browser) {
        return;
      }
      document.documentElement.classList.toggle('dark', dark);
      localStorage.setItem(STORAGE_KEY, dark ? 'dark' : 'light');
    });
  }

  toggle(): void {
    this.isDark.update((v) => !v);
  }

  private readInitialPreference(): boolean {
    if (!this.browser) {
      return false;
    }
    const stored = localStorage.getItem(STORAGE_KEY);
    if (stored) {
      return stored === 'dark';
    }
    return window.matchMedia?.('(prefers-color-scheme: dark)').matches ?? false;
  }
}
