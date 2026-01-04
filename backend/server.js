const express = require('express');
const cors = require('cors');
const mysql = require('mysql2');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

// ================== MYSQL CONNECTION ==================
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',          // phpMyAdmin user
  password: '',          // phpMyAdmin password
  database: 'attendance'
});

db.connect(err => {
  if (err) throw err;
  console.log('MySQL Connected');
});

// ================== AUTH ==================
app.post('/api/auth/login', (req, res) => {
  const { username, password } = req.body;

  db.query(
    'SELECT id, username, role FROM users WHERE username=? AND password=?',
    [username, password],
    (err, result) => {
      if (err) return res.status(500).json(err);
      if (result.length === 0)
        return res.status(401).json({ error: 'Invalid credentials' });

      res.json({ user: result[0] });
    }
  );
});

// ================== STUDENTS ==================
app.get('/api/students', (req, res) => {
  db.query('SELECT * FROM students ORDER BY name', (err, rows) => {
    if (err) return res.status(500).json(err);
    res.json(rows);
  });
});

app.post('/api/students', (req, res) => {
  const { student_id, name, email, course } = req.body;

  db.query(
    'INSERT INTO students (student_id, name, email, course) VALUES (?,?,?,?)',
    [student_id, name, email, course],
    err => {
      if (err) return res.status(500).json(err);
      res.status(201).json({ message: 'Student added' });
    }
  );
});

app.put('/api/students/:id', (req, res) => {
  const { name, email, course } = req.body;

  db.query(
    'UPDATE students SET name=?, email=?, course=? WHERE student_id=?',
    [name, email, course, req.params.id],
    err => {
      if (err) return res.status(500).json(err);
      res.json({ message: 'Student updated' });
    }
  );
});

app.delete('/api/students/:id', (req, res) => {
  db.query(
    'DELETE FROM students WHERE student_id=?',
    [req.params.id],
    err => {
      if (err) return res.status(500).json(err);
      res.json({ message: 'Student deleted' });
    }
  );
});

// ================== ATTENDANCE ==================
app.post('/api/attendance', (req, res) => {
  const { student_id, date, status, notes } = req.body;

  db.query(
    'REPLACE INTO attendance (student_id, date, status, notes) VALUES (?,?,?,?)',
    [student_id, date, status, notes],
    err => {
      if (err) return res.status(500).json(err);
      res.status(201).json({ message: 'Attendance saved' });
    }
  );
});

app.get('/api/attendance', (req, res) => {
  db.query(
    `SELECT a.*, s.name 
     FROM attendance a
     JOIN students s ON a.student_id = s.student_id`,
    (err, rows) => {
      if (err) return res.status(500).json(err);
      res.json(rows);
    }
  );
});

// ================== HEALTH ==================
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK' });
});

// ================== START ==================
app.listen(PORT, () =>
  console.log(`Server running on http://localhost:${PORT}`)
);
