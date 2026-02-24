import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-reports',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="reports-container">
      <h2>Lista de Reportes</h2>
      <p>Componente en desarrollo...</p>
    </div>
  `,
  styles: [`
    .reports-container {
      padding: 2rem;
    }
  `]
})
export class ReportsComponent {
}
