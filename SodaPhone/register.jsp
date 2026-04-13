<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.security.*" %>
<%
    String message = "";
    String status = ""; 

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String nome = request.getParameter("nome");
        String cognome = request.getParameter("cognome");
        String email = request.getParameter("email");
        String telefono = request.getParameter("telefono");
        String password = request.getParameter("password");

        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/sodaphone", "root", "");

            // Verifica se l'email è già registrata
            String checkEmailSql = "SELECT COUNT(*) FROM utenti WHERE email = ?";
            PreparedStatement psCheckEmail = conn.prepareStatement(checkEmailSql);
            psCheckEmail.setString(1, email);
            ResultSet rsEmail = psCheckEmail.executeQuery();
            if (rsEmail.next() && rsEmail.getInt(1) > 0) {
                message = "Errore: Email già registrata!";
                status = "error";
                rsEmail.close();
                psCheckEmail.close();
            } else {
                // Hash della password
                MessageDigest md = MessageDigest.getInstance("SHA-256");
                byte[] hashedPassword = md.digest(password.getBytes());
                StringBuilder sb = new StringBuilder();
                for (byte b : hashedPassword) {
                    sb.append(String.format("%02x", b));
                }
                String hashedPasswordString = sb.toString();

                // Query di inserimento con password salvata come hash
                String sql = "INSERT INTO utenti (nome, cognome, email, telefono, password_hash, credito, giga_usati, giga_totali, sms_usati, sms_totali, minuti_usati) " +
                             "VALUES (?, ?, ?, ?, ?, 0.0, 0, 50, 0, 100, 0)";
                
                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, nome);
                pstmt.setString(2, cognome);
                pstmt.setString(3, email);
                pstmt.setString(4, (telefono != null && !telefono.isEmpty()) ? telefono : null);
                pstmt.setString(5, hashedPasswordString); // Salvataggio password hashata

                pstmt.executeUpdate();
                status = "success";
                message = "Registrazione completata! Benvenuto in SodaPhone.";
                pstmt.close();
            }
        } catch (Exception e) {
            status = "error";
            message = "Errore: " + e.getMessage();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Registrazione</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --success: #2ecc71; --danger: #ff4757; --bg: #f8fafc; --text-dark: #1e293b; --text-light: #64748b; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        
        body { 
            background: var(--bg); 
            display: flex; 
            justify-content: center; 
            align-items: center; 
            min-height: 100vh; 
            color: var(--text-dark);
        }

        .register-card { 
            background: white; 
            padding: 40px; 
            border-radius: 24px; 
            border: 1px solid #eef2f7; 
            box-shadow: 0 10px 25px rgba(0,0,0,0.04); 
            width: 100%; 
            max-width: 480px; 
        }

        .logo { 
            font-size: 1.8rem; 
            font-weight: 800; 
            color: var(--secondary); 
            text-decoration: none; 
            display: flex; 
            justify-content: center; 
            align-items: center; 
            gap: 10px; 
            margin-bottom: 30px; 
        }

        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        .form-group { margin-bottom: 18px; }
        label { display: block; font-size: 0.85rem; font-weight: 600; margin-bottom: 8px; color: var(--text-dark); }
        
        input { 
            width: 100%; 
            padding: 12px 15px; 
            border: 1px solid #e2e8f0; 
            border-radius: 12px; 
            font-size: 0.95rem; 
            transition: 0.3s; 
        }
        
        input:focus { border-color: var(--secondary); outline: none; box-shadow: 0 0 0 3px rgba(58, 123, 213, 0.1); }

        .btn-register { 
            width: 100%; 
            padding: 14px; 
            background: linear-gradient(135deg, var(--secondary), var(--primary)); 
            color: white; 
            border: none; 
            border-radius: 12px; 
            font-weight: 700; 
            font-size: 1rem; 
            cursor: pointer; 
            margin-top: 10px; 
            transition: 0.3s;
        }

        .btn-register:hover { opacity: 0.9; transform: translateY(-1px); }

        .msg { 
            padding: 12px; 
            border-radius: 12px; 
            margin-bottom: 25px; 
            font-size: 0.9rem; 
            font-weight: 600; 
            text-align: center; 
        }
        .success-msg { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .error-msg { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }

        .footer-text { text-align: center; margin-top: 25px; font-size: 0.9rem; color: var(--text-light); }
        .footer-text a { color: var(--secondary); text-decoration: none; font-weight: 700; }
    </style>
</head>
<body>

    <div class="register-card">
        <a href="#" class="logo">🥤 <span>SodaPhone</span></a>
        
        <header style="text-align: center; margin-bottom: 30px;">
            <h2 style="font-size: 1.4rem;">Crea il tuo profilo</h2>
            <p style="color: var(--text-light); font-size: 0.9rem;">Entra nel mondo frizzante di SodaPhone</p>
        </header>

        <% if (!message.isEmpty()) { %>
            <div class="msg <%= status.equals("success") ? "success-msg" : "error-msg" %>">
                <i class="fas <%= status.equals("success") ? "fa-check-circle" : "fa-exclamation-circle" %>"></i> 
                <%= message %>
            </div>
        <% } %>

        <form method="POST">
            <div class="form-grid">
                <div class="form-group">
                    <label>Nome</label>
                    <input type="text" name="nome" placeholder="Es. Mario" required>
                </div>
                <div class="form-group">
                    <label>Cognome</label>
                    <input type="text" name="cognome" placeholder="Es. Rossi" required>
                </div>
            </div>

            <div class="form-group">
                <label>Indirizzo Email</label>
                <input type="email" name="email" placeholder="mario.rossi@esempio.it" required>
            </div>

            <div class="form-group">
                <label>Numero di Telefono (opzionale)</label>
                <input type="text" name="telefono" placeholder="333 1234567">
            </div>

            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="••••••••" required>
            </div>

            <button type="submit" class="btn-register">Registrati Ora</button>
        </form>

        <div class="footer-text">
            Hai già un account? <a href="index.jsp">Accedi</a>
        </div>
    </div>

</body>
</html>