export const environment = {
  production: true,
  // IMPORTANTE: Cambiar por tu dominio en producción
  // Con Docker en mismo servidor: 'http://backend:8000/api'
  // Con dominio público: 'https://api.tudominio.com/api'
  apiUrl: '/api'  // Proxy a través de Nginx
};
