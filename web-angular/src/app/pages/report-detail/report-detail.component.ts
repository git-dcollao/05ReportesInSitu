import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-report-detail',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="report-detail-container">
      <h2>Detalle de Reporte</h2>
      <p>Componente en desarrollo...</p>
    </div>
  `,
  styles: [`
    .report-detail-container {
      padding: 2rem;
    }
  `]
})
export class ReportDetailComponent {
}
