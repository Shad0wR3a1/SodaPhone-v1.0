<%@ page import="java.sql.*, java.security.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = request.getParameter("username");
    String password = request.getParameter("password");

    // Parametri di connessione al database
    String dbUrl = "jdbc:mysql://localhost:3306/sodaphone?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    String dbUser = "root";
    String dbPass = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        // Caricamento Driver
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

        // SQL: recuperiamo anche la colonna 'permessi'
        String sql = "SELECT nome, email, password_hash, credito, giga_usati, giga_totali, sms_usati, sms_totali, permessi " +
                     "FROM utenti WHERE (email = ? OR nome = ? OR telefono = ?)";

        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, username);
        pstmt.setString(2, username);
        pstmt.setString(3, username);

        rs = pstmt.executeQuery();

        if (rs.next()) {
            String passwordHashDb = rs.getString("password_hash");

            try {
                // Generazione Hash SHA-256 della password inserita
                MessageDigest md = MessageDigest.getInstance("SHA-256");
                byte[] hash = md.digest(password.getBytes());
                StringBuilder hexString = new StringBuilder();
                for (byte b : hash) {
                    hexString.append(String.format("%02x", b));
                }
                String hashedPassword = hexString.toString();

                // Confronto Password
                if (hashedPassword.equals(passwordHashDb)) {
                    // --- ✅ LOGIN RIUSCITO ---
                    
                    // Salvataggio dati principali in sessione
                    session.setAttribute("userEmail", rs.getString("email"));
                    session.setAttribute("utenteLoggato", rs.getString("nome"));
                    
                    // Gestione Permessi
                    int permessi = rs.getInt("permessi");
                    session.setAttribute("permessi", permessi);

                    // Salvataggio contatori e credito
                    session.setAttribute("credito", rs.getDouble("credito"));
                    session.setAttribute("giga_usati", rs.getInt("giga_usati"));
                    session.setAttribute("giga_totali", rs.getInt("giga_totali"));
                    session.setAttribute("sms_usati", rs.getInt("sms_usati"));
                    session.setAttribute("sms_totali", rs.getInt("sms_totali"));

                    // Registrazione Log Accesso
                    String ip = request.getRemoteAddr();
                    String device = request.getHeader("User-Agent");
                    PreparedStatement psAccesso = null;
                    try {
                        psAccesso = conn.prepareStatement(
                            "INSERT INTO cronologia_accessi (email, ip_address, user_agent) VALUES (?, ?, ?)"
                        );
                        psAccesso.setString(1, rs.getString("email"));
                        psAccesso.setString(2, ip);
                        psAccesso.setString(3, device);
                        psAccesso.executeUpdate();
                    } finally {
                        if (psAccesso != null) psAccesso.close();
                    }

                    // --- REINDIRIZZAMENTO IN BASE AI PERMESSI ---
                    if (permessi == 1) {
                        response.sendRedirect("operatore.jsp?login=success");
                    } else {
                        response.sendRedirect("home.jsp?login=success");
                    }
                    
                } else {
                    // Password errata
                    response.sendRedirect("index.jsp?errore=1&msg=Credenziali+non+valide");
                }
            } catch (NoSuchAlgorithmException e) {
                e.printStackTrace();
                response.sendRedirect("index.jsp?errore=db&msg=Errore+hashing+password");
            }
        } else {
            // Utente non trovato
            response.sendRedirect("index.jsp?errore=1&msg=Credenziali+non+valide");
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("index.jsp?errore=db&msg=" + java.net.URLEncoder.encode("Errore di connessione al database", "UTF-8"));
    } finally {
        // Chiusura pulita delle risorse
        try { if (rs != null) rs.close(); } catch (SQLException e) {}
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
        try { if (conn != null) conn.close(); } catch (SQLException e) {}
    }
%>