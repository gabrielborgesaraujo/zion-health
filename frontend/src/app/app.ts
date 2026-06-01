import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { ThemeService } from './core/theme.service';

/**
 * Shell de layout da aplicação: sidebar de navegação + topbar (com alternância de
 * tema) + área de conteúdo. Acessível por padrão (landmarks, skip link, foco
 * visível) — base WCAG 2.2 AA da Fase 0.
 */
@Component({
  selector: 'app-root',
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './app.html',
})
export class App {
  protected readonly theme = inject(ThemeService);

  /** Seções planejadas para as próximas fases — exibidas como indisponíveis. */
  protected readonly upcoming = [
    { label: 'Agenda', icon: 'calendar_month' },
    { label: 'Carteira de Saúde', icon: 'clinical_notes' },
    { label: 'Consultas', icon: 'stethoscope' },
  ];
}
