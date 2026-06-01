import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';

/** Resposta do stub de saúde do backend (via gateway), exposto em `/api/v1/ping`. */
export interface PingResponse {
  service: string;
  status: string;
  timestamp: string;
}

/**
 * Sonda a cadeia front → gateway → backend. Chama a rota relativa `/api/v1/ping`
 * (o proxy de dev / o gateway em produção resolvem o destino), mantendo o front
 * same-origin — nunca falando direto com o backend.
 */
@Injectable({ providedIn: 'root' })
export class ConnectivityService {
  private readonly http = inject(HttpClient);

  pingBackend(): Observable<PingResponse> {
    return this.http.get<PingResponse>('/api/v1/ping');
  }
}
