import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterModule } from '@angular/router';
import { AuthService, User } from '../../services/auth.service';
import { ReportService, Report } from '../../services/report.service';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, RouterModule],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.scss']
})
export class DashboardComponent implements OnInit {
  currentUser: User | null = null;
  recentReports: Report[] = [];
  stats = {
    total: 0,
    pending: 0,
    approved: 0,
    rejected: 0
  };
  isLoading = true;

  constructor(
    private authService: AuthService,
    private reportService: ReportService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.authService.currentUser$.subscribe(user => {
      this.currentUser = user;
    });
    this.loadDashboardData();
  }

  loadDashboardData(): void {
    this.reportService.getReports().subscribe({
      next: (reports) => {
        this.recentReports = reports.slice(0, 5);
        this.calculateStats(reports);
        this.isLoading = false;
      },
      error: () => {
        this.isLoading = false;
      }
    });
  }

  calculateStats(reports: Report[]): void {
    this.stats.total = reports.length;
    this.stats.pending = reports.filter(r => r.status === 'draft' || r.status === 'submitted').length;
    this.stats.approved = reports.filter(r => r.status === 'approved').length;
    this.stats.rejected = reports.filter(r => r.status === 'rejected').length;
  }

  logout(): void {
    this.authService.logout();
    this.router.navigate(['/login']);
  }
}
