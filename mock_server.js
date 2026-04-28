const http = require('http');

let emergencies = [
  {
    id: 'REQ-001',
    patientName: 'John Doe',
    emergencyType: 'Cardiac Arrest',
    location: '123 Main St, New York, NY',
    age: 65,
    gender: 'Male',
    bloodGroup: 'O+',
    severity: 'CRITICAL',
    condition: 'Cardiac Distress - High BP',
    previousReportUrl: 'https://example.com/report1.pdf',
    etaMinutes: 5,
    status: 'pending',
    timestamp: new Date().toISOString(),
    aiPriorityScore: 92.5,
    aiSummary: 'History of Hypertension. High risk of arrest.',
  },
  {
    id: 'REQ-002',
    patientName: 'Jane Smith',
    emergencyType: 'Road Accident',
    location: '456 Elm St, Brooklyn, NY',
    age: 24,
    gender: 'Female',
    bloodGroup: 'A-',
    severity: 'HIGH',
    condition: 'Multiple Trauma - Road Accident',
    previousReportUrl: 'https://example.com/report2.pdf',
    etaMinutes: 12,
    status: 'pending',
    timestamp: new Date().toISOString(),
    aiPriorityScore: 88.0,
  }
];

let reports = [];

const server = http.createServer((req, res) => {
  // CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  if (req.url === '/emergencies' && req.method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(emergencies));
  } else if (req.url === '/emergencies' && req.method === 'POST') {
    let body = '';
    req.on('data', chunk => { body += chunk.toString(); });
    req.on('end', () => {
      const emergency = JSON.parse(body);
      emergency.id = 'REQ-' + Date.now();
      emergencies.push(emergency);
      res.writeHead(201, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(emergency));
    });
  } else if (req.url.startsWith('/emergencies/') && req.method === 'PUT') {
    const id = req.url.split('/')[2];
    let body = '';
    req.on('data', chunk => { body += chunk.toString(); });
    req.on('end', () => {
      const update = JSON.parse(body);
      const index = emergencies.findIndex(e => e.id === id);
      if (index !== -1) {
        emergencies[index] = { ...emergencies[index], ...update };
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(emergencies[index]));
      } else {
        res.writeHead(404);
        res.end();
      }
    });
  } else if (req.url === '/reports' && req.method === 'POST') {
    let body = '';
    req.on('data', chunk => { body += chunk.toString(); });
    req.on('end', () => {
      const report = JSON.parse(body);
      report.id = 'REP-' + Date.now();
      reports.push(report);
      res.writeHead(201, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(report));
    });
  } else if (req.url === '/reports' && req.method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(reports));
  } else {
    res.writeHead(404);
    res.end();
  }
});

server.listen(3000, () => {
  console.log('Mock API Server running on http://localhost:3000');
});
