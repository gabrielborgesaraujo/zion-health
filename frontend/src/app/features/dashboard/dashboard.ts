import { ChangeDetectionStrategy, Component, afterNextRender, inject, signal } from '@angular/core';
import { ConnectivityService, PingResponse } from '../../core/connectivity.service';

type ProbeState = 'loading' | 'ok' | 'error';

/**
 * Tela inicial da Fase 0. Além das boas-vindas, embute o widget de conectividade
 * que sonda a fatia vertical front → gateway → backend (`/api/v1/ping`).
 *
 * A sonda roda só no browser (`afterNextRender`) para não disparar durante o
 * prerender SSR, quando o gateway pode não estar de pé.
 */
@Component({
  selector: 'app-dashboard',
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './dashboard.html',
})
export class Dashboard {
  private readonly connectivity = inject(ConnectivityService);

  protected readonly state = signal<ProbeState>('loading');
  protected readonly result = signal<PingResponse | null>(null);

  constructor() {
    afterNextRender(() => this.probe());
  }

  protected probe(): void {
    this.state.set('loading');
    this.connectivity.pingBackend().subscribe({
      next: (res) => {
        this.result.set(res);
        this.state.set('ok');
      },
      error: () => {
        this.result.set(null);
        this.state.set('error');
      },
    });
  }
}
