<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.security.*" %>
<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Reset Password</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* ... (Manteniamo gli stessi stili CSS del messaggio precedente) ... */
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --bg: #f0f4f8; --card-bg: #ffffff; --text-dark: #2d3436; --text-light: #636e72; --success: #00b894; --error: #d63031; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: linear-gradient(135deg, #f0f4f8 0%, #e2ebf0 100%); height: 100vh; display: flex; align-items: center; justify-content: center; position: relative; overflow: hidden; }
        .reset-container { background: var(--card-bg); width: 90%; max-width: 420px; padding: 40px; border-radius: 30px; box-shadow: 0 20px 40px rgba(0,0,0,0.05); position: relative; z-index: 1; text-align: center; }
        .logo { font-size: 2rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: block; margin-bottom: 10px; }
        .logo span { color: var(--primary); }
        h2 { font-size: 1.5rem; margin-bottom: 10px; color: var(--text-dark); }
        .subtitle { color: var(--text-light); font-size: 0.9rem; margin-bottom: 30px; line-height: 1.5; }
        .form-group { text-align: left; margin-bottom: 20px; }
        .form-group label { display: block; font-size: 0.85rem; font-weight: 600; margin-bottom: 8px; color: var(--text-dark); }
        .input-wrapper { position: relative; }
        .input-wrapper i { position: absolute; left: 15px; top: 50%; transform: translateY(-50%); color: var(--primary); }
        input { width: 100%; padding: 14px 15px 14px 45px; border: 2px solid #edf2f7; border-radius: 15px; font-size: 1rem; outline: none; transition: 0.3s; }
        .btn-reset { width: 100%; background: linear-gradient(135deg, var(--secondary), var(--primary)); color: white; border: none; padding: 16px; border-radius: 15px; font-size: 1rem; font-weight: 700; cursor: pointer; transition: 0.3s; margin-top: 10px; }
        .message { padding: 10px; border-radius: 10px; margin-bottom: 20px; font-size: 0.9rem; }
        .message-success { background: #e6fffb; color: var(--success); border: 1px solid var(--success); }
        .message-error { background: #fff5f5; color: var(--error); border: 1px solid var(--error); }
        .back-to-login { margin-top: 25px; display: block; font-size: 0.9rem; color: var(--secondary); text-decoration: none; font-weight: 600; }
    </style>
</head>
<body>

    <div class="reset-container">
        <a href="index.jsp" class="logo">🥤 Soda<span>Phone</span></a>

        <%
            String email = request.getParameter("email");
            String newPassRaw = request.getParameter("password");
            String status = ""; 

            if (email != null && newPassRaw != null) {
                try {
                    // 1. GENERAZIONE HASH SHA-256 (Stessa logica del login)
                    MessageDigest md = MessageDigest.getInstance("SHA-256");
                    byte[] hash = md.digest(newPassRaw.getBytes("UTF-8"));
                    StringBuilder hexString = new StringBuilder();
                    for (byte b : hash) {
                        hexString.append(String.format("%02x", b));
                    }
                    String hashedPassword = hexString.toString();

                    // 2. AGGIORNAMENTO DATABASE
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    String dbUrl = "jdbc:mysql://localhost:3306/sodaphone?useSSL=false&serverTimezone=UTC";
                    
                    try (Connection conn = DriverManager.getConnection(dbUrl, "root", "");
                         PreparedStatement pstmt = conn.prepareStatement("UPDATE utenti SET password_hash = ? WHERE email = ?")) {
                        
                        pstmt.setString(1, hashedPassword);
                        pstmt.setString(2, email);
                        
                        int rows = pstmt.executeUpdate();
                        status = (rows > 0) ? "success" : "not_found";
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    status = "error";
                }
            }
        %>

        <% if ("success".equals(status)) { %>
            <div class="message message-success">Password aggiornata!</div>
            <h2>Ottimo!</h2>
            <p class="subtitle">La tua nuova password è attiva. Ora puoi berci su e fare il login.</p>
        <% } else { %>
            <h2>Reimposta Password</h2>
            <p class="subtitle">Inserisci la tua email e la nuova password.</p>

            <% if ("not_found".equals(status)) { %><div class="message message-error">Email non trovata.</div><% } %>
            <% if ("error".equals(status)) { %><div class="message message-error">Errore nel database.</div><% } %>

            <form method="POST">
                <div class="form-group">
                    <label>Email account</label>
                    <div class="input-wrapper">
                        <i class="fas fa-envelope"></i>
                        <input type="email" name="email" placeholder="email@esempio.it" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Nuova Password</label>
                    <div class="input-wrapper">
                        <i class="fas fa-lock"></i>
                        <input type="password" name="password" placeholder="Minimo 8 caratteri" required>
                    </div>
                </div>
                <button type="submit" class="btn-reset">Aggiorna Password</button>
            </form>
        <% } %>

        <a href="index.jsp" class="back-to-login">Torna al login</a>
    </div>

</body>
</html>