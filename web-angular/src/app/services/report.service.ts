import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';

export interface Report {
  id: number;
  user_id: number;
  title: string;
  description?: string;
  latitude?: string;
  longitude?: string;
  location_name?: string;
  status: string;
  created_at: string;
  updated_at: string;
  synced_at?: string;
  client_id?: string;
  images: ReportImage[];
  audios: ReportAudio[];
}

export interface ReportImage {
  id: number;
  report_id: number;
  filename: string;
  file_path: string;
  file_size?: number;
  description?: string;
  created_at: string;
}

export interface ReportAudio {
  id: number;
  report_id: number;
  filename: string;
  file_path: string;
  file_size?: number;
  duration?: number;
  created_at: string;
}

@Injectable({
  providedIn: 'root'
})
export class ReportService {
  private apiUrl = `${environment.apiUrl}/reports`;

  constructor(private http: HttpClient) {}

  getReports(status?: string): Observable<Report[]> {
    let params = new HttpParams();
    if (status) {
      params = params.set('status', status);
    }
    return this.http.get<Report[]>(this.apiUrl, { params });
  }

  getReport(id: number): Observable<Report> {
    return this.http.get<Report>(`${this.apiUrl}/${id}`);
  }

  createReport(report: Partial<Report>): Observable<Report> {
    return this.http.post<Report>(this.apiUrl, report);
  }

  updateReport(id: number, report: Partial<Report>): Observable<Report> {
    return this.http.put<Report>(`${this.apiUrl}/${id}`, report);
  }

  deleteReport(id: number): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/${id}`);
  }

  exportToPDF(reportId: number): void {
    // TODO: Implementar exportación a PDF
    console.log('Exportar a PDF:', reportId);
  }

  exportToExcel(reports: Report[]): void {
    // TODO: Implementar exportación a Excel
    console.log('Exportar a Excel:', reports);
  }
}
